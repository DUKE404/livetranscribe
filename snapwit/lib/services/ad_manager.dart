import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/env.dart';
import 'ad_policy.dart';
import 'telemetry.dart';

enum RewardResult { earned, dismissed, unavailable }

/// The only class that talks to the Mobile Ads SDK.
///
/// Order matters: consent first ([gatherConsent]), then SDK start, then
/// preloading. No ad request leaves the device before `canRequestAds` is true.
class AdManager extends ChangeNotifier {
  AdManager({required this.policy, required this.telemetry, required this.isAdFree});

  final AdPolicy policy;
  final Telemetry telemetry;
  final bool Function() isAdFree;

  bool _started = false;
  bool privacyOptionsRequired = false;

  /// True once Google's consent service has said that a choice was made or
  /// that none is needed here. Stays false while that is unknown (offline).
  bool consentResolved = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  DateTime? _interstitialAt, _rewardedAt;
  bool _loadingI = false, _loadingR = false, _showing = false;
  int _failI = 0, _failR = 0;

  /// Google expires loaded ads after an hour.
  static const _maxAge = Duration(minutes: 55);

  bool get rewardedReady => _started && _rewarded != null && _fresh(_rewardedAt);
  bool get bannersAllowed =>
      _started &&
      !isAdFree() &&
      Env.bannerId.isNotEmpty &&
      policy.params.flag('ads_enabled') &&
      policy.params.flag('banner_enabled');

  static bool _fresh(DateTime? t) => t != null && DateTime.now().difference(t) < _maxAge;

  /// Runs Google's UMP flow. Shows a form only where one is required.
  Future<void> gatherConsent() async {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          } catch (e) {
            debugPrint('consent form: $e');
          }
          finish();
        },
        // Offline or misconfigured: fall through to the stored consent state.
        (e) => finish(),
      );
    } catch (_) {
      finish();
    }
    await done.future;
    await _refreshPrivacyState();
    await _startIfAllowed();
  }

  Future<void> _refreshPrivacyState() async {
    try {
      privacyOptionsRequired =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      final status = await ConsentInformation.instance.getConsentStatus();
      consentResolved = status == ConsentStatus.obtained || status == ConsentStatus.notRequired;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((e) {
        if (e != null) debugPrint('privacy options: ${e.message}');
      });
    } catch (e) {
      debugPrint('privacy options: $e');
    }
    await _refreshPrivacyState();
  }

  Future<void> _startIfAllowed() async {
    if (_started || !policy.params.flag('ads_enabled')) return;
    if (Env.bannerId.isEmpty && Env.interstitialId.isEmpty && Env.rewardedId.isEmpty) return;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
      );
      await MobileAds.instance.initialize();
      _started = true;
      notifyListeners();
      preload();
    } catch (e) {
      debugPrint('ads init: $e');
    }
  }

  void preload() {
    if (!_started) return;
    _loadRewarded();
    if (!isAdFree()) _loadInterstitial();
  }

  /// 15 s, 30 s, 60 s ... capped at about 8 minutes.
  void _retry(int failures, VoidCallback f) =>
      Timer(Duration(seconds: 15 * (1 << (failures - 1).clamp(0, 5))), f);

  void _loadInterstitial() {
    if (_loadingI || Env.interstitialId.isEmpty || (_interstitial != null && _fresh(_interstitialAt))) return;
    _loadingI = true;
    unawaited(_interstitial?.dispose());
    _interstitial = null;
    unawaited(
      InterstitialAd.load(
        adUnitId: Env.interstitialId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _loadingI = false;
            _failI = 0;
            _interstitial = ad..onPaidEvent = _paid('interstitial');
            _interstitialAt = DateTime.now();
          },
          onAdFailedToLoad: (e) {
            _loadingI = false;
            _noFill('interstitial', e);
            _retry(++_failI, _loadInterstitial);
          },
        ),
      ),
    );
  }

  void _loadRewarded() {
    if (_loadingR || Env.rewardedId.isEmpty || (_rewarded != null && _fresh(_rewardedAt))) return;
    _loadingR = true;
    unawaited(_rewarded?.dispose());
    _rewarded = null;
    unawaited(
      RewardedAd.load(
        adUnitId: Env.rewardedId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _loadingR = false;
            _failR = 0;
            _rewarded = ad..onPaidEvent = _paid('rewarded');
            _rewardedAt = DateTime.now();
            notifyListeners();
          },
          onAdFailedToLoad: (e) {
            _loadingR = false;
            _noFill('rewarded', e);
            _retry(++_failR, _loadRewarded);
          },
        ),
      ),
    );
  }

  /// Call only between finished games. Completes when the ad is closed, or
  /// at once if none is due. Never throws and never blocks navigation.
  Future<void> maybeShowInterstitial() async {
    final ad = _interstitial;
    if (_showing || !_started || !policy.canShowInterstitial(DateTime.now(), adFree: isAdFree())) return;
    if (ad == null || !_fresh(_interstitialAt)) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _showing = true;
    final done = Completer<void>();
    void close(InterstitialAd a) {
      unawaited(a.dispose());
      _showing = false;
      if (!done.isCompleted) done.complete();
      _loadInterstitial();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => policy.fullScreenAdShown(DateTime.now()),
      onAdDismissedFullScreenContent: close,
      onAdFailedToShowFullScreenContent: (a, _) => close(a),
    );
    try {
      await ad.show();
    } catch (_) {
      close(ad);
    }
    await done.future;
  }

  /// Shows a rewarded ad. [RewardResult.earned] only if the SDK reported it.
  Future<RewardResult> showRewarded(String placement) async {
    final ad = _rewarded;
    if (_showing || ad == null || !_fresh(_rewardedAt)) {
      _loadRewarded();
      return RewardResult.unavailable;
    }
    _rewarded = null;
    _showing = true;
    notifyListeners();
    var earned = false;
    final done = Completer<RewardResult>();
    void close(RewardedAd a, RewardResult r) {
      unawaited(a.dispose());
      _showing = false;
      if (!done.isCompleted) done.complete(r);
      _loadRewarded();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => policy.fullScreenAdShown(DateTime.now()),
      onAdDismissedFullScreenContent: (a) => close(a, earned ? RewardResult.earned : RewardResult.dismissed),
      onAdFailedToShowFullScreenContent: (a, _) => close(a, RewardResult.unavailable),
    );
    try {
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
    } catch (_) {
      close(ad, RewardResult.unavailable);
    }
    final r = await done.future;
    telemetry.log('reward_result', {'placement': placement, 'result': r.name});
    return r;
  }

  /// Creates a banner that fits [width]; the caller owns and disposes it.
  BannerAd createBanner(int width, {required VoidCallback onLoaded, required VoidCallback onFailed}) =>
      BannerAd(
        adUnitId: Env.bannerId,
        size: AdSize.getInlineAdaptiveBannerAdSize(width, 100),
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => onLoaded(),
          onAdFailedToLoad: (ad, e) {
            unawaited(ad.dispose());
            _noFill('banner', e);
            onFailed();
          },
          onPaidEvent: _paid('banner'),
        ),
      );

  OnPaidEventCallback _paid(String format) =>
      (ad, micros, precision, currency) => telemetry.log('ad_paid', {
        'format': format,
        'value': micros / 1e6,
        'currency': currency,
        'precision': precision.name,
      });

  void _noFill(String format, LoadAdError e) =>
      telemetry.log('ad_no_fill', {'format': format, 'code': e.code});
}
