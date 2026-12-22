import 'dart:async';
import 'dart:ui';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/env.dart';
import 'data/progress.dart';
import 'data/store.dart';
import 'games/catalog.dart';
import 'games/engine.dart';
import 'services/ad_manager.dart';
import 'services/ad_policy.dart';
import 'services/billing.dart';
import 'services/fx.dart';
import 'services/native.dart';
import 'services/remote_params.dart';
import 'services/telemetry.dart';
import 'ui/theme.dart';

/// Long-lived objects created once in `main` and faked in tests.
class Services {
  Services({required this.store, required this.fx, required this.telemetry, required this.params});

  final Store store;
  final Fx fx;
  final Telemetry telemetry;
  RemoteParams params;

  late final AdManager ads = AdManager(
    policy: AdPolicy(params: params, session: store.get('session', 1)),
    telemetry: telemetry,
    isAdFree: () => adFree,
  );
  late final Billing billing = Billing(
    telemetry: telemetry,
    cached: store.get<List<Object?>>('owned', const []).whereType<String>().toSet(),
    onOwnedChanged: (s) => unawaited(store.set('owned', s.toList())),
  );

  // --- entitlements -------------------------------------------------------
  bool get premiumOwned => billing.owned.contains(Env.premiumSku);
  DateTime get passUntil => DateTime.fromMillisecondsSinceEpoch(store.get('pass_until', 0));
  bool get passActive => clock.now().isBefore(passUntil);
  bool get premium => premiumOwned || passActive;
  bool get adFree => premium || billing.owned.contains(Env.removeAdsSku);

  // --- Impossible attempts --------------------------------------------------
  String get _attemptKey => 'imp_${dayNumber(clock.now())}';
  int get attemptsLeft => params.impossibleFreeAttempts - store.get(_attemptKey, 0);
  void useAttempt() => unawaited(store.set(_attemptKey, store.get(_attemptKey, 0) + 1));

  /// Applies a reward. Called only after the ad SDK confirmed it was earned.
  void grant(Reward r, {String? skin}) {
    switch (r) {
      case Reward.attempt:
        unawaited(store.set(_attemptKey, store.get(_attemptKey, 0) - 1));
      case Reward.pass:
        final t = clock.now().add(Duration(minutes: params.rewardPremiumMinutes));
        unawaited(store.set('pass_until', t.millisecondsSinceEpoch));
      case Reward.bonusDaily:
        unawaited(store.set('bonus_${dayNumber(clock.now())}', true));
      case Reward.skin:
        if (skin != null) unawaited(store.set('skin_$skin', true));
    }
  }

  bool get bonusUnlocked => premium || store.get('bonus_${dayNumber(clock.now())}', false);
  bool skinUnlocked(Skin s) => s == Skin.sun || premium || store.get('skin_${s.name}', false);

  bool _consentRunning = false;

  /// Consent, ads and analytics. Skipped until the first game is finished so
  /// the first launch goes straight to playing; nothing is collected before.
  Future<void> startPrivacySensitive(Settings s) async {
    if (_consentRunning || !store.get('first_done', false)) return;
    _consentRunning = true;
    await ads.gatherConsent();
    await applyAnalytics(s);
  }

  Future<void> applyAnalytics(Settings s) async {
    final tcf = await Native.tcfPurposes();
    await telemetry.setAllowed(
      analyticsAllowed(s.analytics, tcf, resolved: ads.consentResolved),
      adStorage: tcf == null || tcf.startsWith('1'),
    );
  }

  /// Where the TCF form applies ([tcf] is not null), analytics needs purpose 1
  /// (storage) and purpose 8 (measurement); elsewhere the switch decides. Until
  /// it is known which case this is ([resolved]), nothing is collected.
  static bool analyticsAllowed(bool enabled, String? tcf, {required bool resolved}) {
    if (!enabled || !resolved) return false;
    if (tcf == null) return true;
    return tcf.length >= 8 && tcf[0] == '1' && tcf[7] == '1';
  }
}

enum Reward { attempt, pass, bonusDaily, skin }

final servicesProvider = Provider<Services>((_) => throw UnimplementedError('overridden in main'));

// ---------------------------------------------------------------- settings
class Settings {
  const Settings({
    this.theme = ThemeMode.system,
    this.skin = Skin.sun,
    this.locale,
    this.sound = true,
    this.haptics = true,
    this.symbols = false,
    this.calm = false,
    this.analytics = true,
  });

  final ThemeMode theme;
  final Skin skin;

  /// Null follows the system language.
  final Locale? locale;
  final bool sound, haptics;

  /// Adds a symbol to every color, for color-blind players.
  final bool symbols;

  /// Reduced motion.
  final bool calm;
  final bool analytics;

  Settings copy({
    ThemeMode? theme,
    Skin? skin,
    Locale? Function()? locale,
    bool? sound,
    bool? haptics,
    bool? symbols,
    bool? calm,
    bool? analytics,
  }) => Settings(
    theme: theme ?? this.theme,
    skin: skin ?? this.skin,
    locale: locale == null ? this.locale : locale(),
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
    symbols: symbols ?? this.symbols,
    calm: calm ?? this.calm,
    analytics: analytics ?? this.analytics,
  );

  Map<String, Object?> toJson() => {
    'theme': theme.name,
    'skin': skin.name,
    'locale': locale?.toLanguageTag(),
    'sound': sound,
    'haptics': haptics,
    'symbols': symbols,
    'calm': calm,
    'analytics': analytics,
  };

  static Settings fromJson(Map<String, Object?> j) {
    final tag = (j['locale'] as String?)?.split('-');
    return Settings(
      theme: ThemeMode.values.asNameMap()[j['theme']] ?? ThemeMode.system,
      skin: Skin.values.asNameMap()[j['skin']] ?? Skin.sun,
      locale: tag == null ? null : Locale(tag[0], tag.length > 1 ? tag[1] : null),
      sound: j['sound'] as bool? ?? true,
      haptics: j['haptics'] as bool? ?? true,
      symbols: j['symbols'] as bool? ?? false,
      calm: j['calm'] as bool? ?? false,
      analytics: j['analytics'] as bool? ?? true,
    );
  }
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() {
    final s = ref.watch(servicesProvider);
    final v = Settings.fromJson(s.store.get<Map<String, Object?>>('settings', const {}));
    s.fx
      ..sound = v.sound
      ..haptics = v.haptics;
    return v;
  }

  void update(Settings Function(Settings) f) {
    final old = state;
    state = f(state);
    final s = ref.read(servicesProvider);
    s.fx
      ..sound = state.sound
      ..haptics = state.haptics;
    unawaited(s.store.set('settings', state.toJson()));
    if (old.analytics != state.analytics) unawaited(s.applyAnalytics(state));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);

// ---------------------------------------------------------------- progress
class ProgressNotifier extends Notifier<Progress> {
  Services get _s => ref.read(servicesProvider);

  @override
  Progress build() => _make();

  Progress _make() => Progress(
    _s.store.runs,
    now: clock.now(),
    earned: _s.store.get<List<Object?>>('earned', const []).whereType<String>().toSet(),
  );

  /// Stores a finished run and returns achievements it unlocked.
  ///
  /// [parts] are the single games inside a mix; they feed the skill profile
  /// but the whole mix counts as one game for ad pacing.
  Set<Achievement> add(Run run, {List<Run> parts = const [], double? endLevel}) {
    final s = _s;
    for (final r in [...parts, run]) {
      unawaited(s.store.addRun(r));
    }
    if (endLevel != null) unawaited(s.store.set('lvl_${run.game}', endLevel));
    s.ads.policy.gameFinished();
    final first = !s.store.get('first_done', false);
    if (first) {
      unawaited(s.store.set('first_done', true));
    }
    var p = _make();
    final fresh = p.reached.where((a) => !p.earned.contains(a.name)).toSet();
    if (fresh.isNotEmpty) {
      unawaited(s.store.set('earned', [...p.earned, ...fresh.map((a) => a.name)]));
      p = _make();
    }
    state = p;
    s.telemetry
      ..log('game_finished', {'game': run.game, 'mode': run.mode, 'score': run.score})
      ..setProperty('brain_score_band', '${p.brainScore ~/ 100 * 100}');
    if (first) s.telemetry.log('first_game_done');
    return fresh;
  }

  /// Recomputes date-dependent values after midnight.
  void refresh() => state = _make();

  /// Slightly below where the last run ended, so each run starts comfortably.
  double startLevel(GameId g) => (_s.store.get<num>('lvl_${g.name}', 2).toDouble() - 1.5).clamp(1, 12);
}

final progressProvider = NotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
