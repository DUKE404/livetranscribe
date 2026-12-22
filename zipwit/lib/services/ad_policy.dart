import 'remote_params.dart';

/// Decides when a full-screen ad may be shown. Pure logic; the SDK calls live
/// in `AdManager`.
class AdPolicy {
  AdPolicy({required this.params, required this.session});

  RemoteParams params;

  /// 1 on the first launch ever.
  int session;
  int gamesSinceAd = 0;
  DateTime? lastAd;

  void gameFinished() => gamesSinceAd++;

  bool canShowInterstitial(DateTime now, {required bool adFree}) {
    if (adFree || !params.flag('ads_enabled') || !params.flag('interstitial_enabled')) return false;
    if (session <= 1 && !params.flag('interstitial_first_session')) return false;
    if (gamesSinceAd < params.interstitialMinGames) return false;
    final last = lastAd;
    return last == null || now.difference(last).inSeconds >= params.interstitialMinSeconds;
  }

  /// Rewarded ads count too: nobody should see two full-screen ads in a row.
  void fullScreenAdShown(DateTime now) {
    lastAd = now;
    gamesSinceAd = 0;
  }
}
