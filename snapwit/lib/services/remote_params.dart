/// Tunable parameters. These defaults ship in the app; Firebase Remote Config
/// overrides them when it is configured and reachable.
class RemoteParams {
  const RemoteParams([this._v = const {}]);
  final Map<String, Object> _v;

  static const defaults = <String, Object>{
    'ads_enabled': true,
    'banner_enabled': true,
    'interstitial_enabled': true,
    'interstitial_min_games': 4,
    'interstitial_min_seconds': 180,
    'interstitial_first_session': false,
    'reward_premium_minutes': 60,
    'impossible_free_attempts': 3,
    'review_prompt_min_games': 12,
    'min_supported_build': 0,
  };

  bool flag(String k) => (_v[k] ?? defaults[k])! as bool;

  /// Out-of-range remote values fall back to safe limits, so a typo in the
  /// console cannot turn the app into an ad wall.
  int number(String k, {int min = 0, int max = 1 << 30}) =>
      ((_v[k] ?? defaults[k])! as num).toInt().clamp(min, max);

  int get interstitialMinGames => number('interstitial_min_games', min: 2, max: 50);
  int get interstitialMinSeconds => number('interstitial_min_seconds', min: 60, max: 3600);
  int get rewardPremiumMinutes => number('reward_premium_minutes', min: 5, max: 1440);
  int get impossibleFreeAttempts => number('impossible_free_attempts', min: 1, max: 100);
}
