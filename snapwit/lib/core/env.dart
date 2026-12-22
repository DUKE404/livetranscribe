/// Build-time configuration, passed with `--dart-define-from-file=config/*.json`.
/// None of these values are secrets; signing keys never go through here.
abstract final class Env {
  static const production = bool.fromEnvironment('PRODUCTION');

  /// Host of the companion site (App Links, privacy policy, app-ads.txt).
  static const siteHost = String.fromEnvironment('SITE_HOST', defaultValue: 'snapwit.onrender.com');
  static const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');

  /// Base64 RSA key from Play Console > Monetise > Licensing.
  static const playLicenseKey = String.fromEnvironment('PLAY_LICENSE_KEY');

  static const _banner = String.fromEnvironment('ADMOB_BANNER_ID');
  static const _interstitial = String.fromEnvironment('ADMOB_INTERSTITIAL_ID');
  static const _rewarded = String.fromEnvironment('ADMOB_REWARDED_ID');

  // Google's public demo units. A production build never falls back to them:
  // with an id missing, that format is simply off.
  static const bannerId = production ? _banner : 'ca-app-pub-3940256099942544/9214589741';
  static const interstitialId = production ? _interstitial : 'ca-app-pub-3940256099942544/1033173712';
  static const rewardedId = production ? _rewarded : 'ca-app-pub-3940256099942544/5224354917';

  static const applicationId = 'app.snapwit.game';
  static const premiumSku = 'premium_lifetime';
  static const removeAdsSku = 'remove_ads';

  static Uri page(String path) => Uri.https(siteHost, path);
  static Uri challengeLink(String code) => Uri.https(siteHost, '/c/$code');
}
