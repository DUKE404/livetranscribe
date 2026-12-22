// Walks through the app's screens on a device or emulator so that
// tool/media/device_shots.sh can photograph them. Never shipped: it is only
// built when passed to `flutter build -t`.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapwit/app_state.dart';
import 'package:snapwit/data/store.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/games/round_view.dart';
import 'package:snapwit/services/fx.dart';
import 'package:snapwit/services/remote_params.dart';
import 'package:snapwit/services/telemetry.dart';
import 'package:snapwit/ui/app.dart';
import 'package:snapwit/ui/run_plan.dart';
import 'package:snapwit/ui/screens/duel_screen.dart';
import 'package:snapwit/ui/screens/game_screen.dart';
import 'package:snapwit/ui/screens/premium_screen.dart';
import 'package:snapwit/ui/screens/result_screen.dart';
import 'package:snapwit/ui/screens/settings_screen.dart';
import 'package:snapwit/ui/screens/share_screen.dart';
import 'package:sqflite/sqflite.dart';

import 'sample.dart';

const _langs = String.fromEnvironment('LANGS', defaultValue: 'en,de,es,fr,it,pl,pt');
const _set = String.fromEnvironment('SET', defaultValue: 'store');

/// Waits for an answer that never comes, so the round stays on screen.
Pilot get _idle => Pilot(thinkMs: 3600000);

Widget _game(GameId g, {int seed = 21}) => GameScreen(
  RunPlan(mode: Mode.quick, games: [g], seed: seed, fair: true),
  skipIntro: true,
  pilot: _idle,
  onSummary: (_) {},
);

final _store = <String, (bool, Widget Function())>{
  '1_home': (false, () => const Shell()),
  '2_ring': (true, () => _game(GameId.colorConfusion)),
  '3_share': (false, () => const ShareScreen(sampleSummary)),
  '4_scenes': (false, () => _game(GameId.findDiff, seed: 4)),
  '5_duel': (true, () => DuelScreen(only: GameId.oddOneOut, pilots: (_idle, _idle))),
  '6_pattern': (true, () => _game(GameId.pattern, seed: 77)),
  '7_stats': (false, () => const Shell(tab: 2)),
  '8_odd': (true, () => _game(GameId.oddOneOut)),
};
final _audit = <String, (bool, Widget Function())>{
  for (final dark in [false, true])
    for (final (n, w) in <(String, Widget Function())>[
      ('home', () => const Shell()),
      ('training', () => const Shell(tab: 1)),
      ('stats', () => const Shell(tab: 2)),
      ('settings', () => const SettingsScreen()),
      ('premium', () => const PremiumScreen()),
      ('result', () => const ResultScreen(sampleSummary)),
    ])
      '${n}_${dark ? 'dark' : 'light'}': (dark, w),
  for (final g in GameId.values) 'play_${g.name}': (g.index.isOdd, () => _game(g)),
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  for (final lang in _langs.split(',')) {
    for (final e in (_set == 'store' ? _store : _audit).entries) {
      final (dark, build) = e.value;
      final store = await Store.open(inMemoryDatabasePath);
      await store.set(
        'settings',
        Settings(theme: dark ? ThemeMode.dark : ThemeMode.light, locale: Locale(lang)).toJson(),
      );
      await store.set('session', 9);
      for (final r in sampleRuns()) {
        await store.addRun(r);
      }
      final s = Services(
        store: store,
        fx: Fx(sound: false, haptics: false),
        telemetry: Telemetry(),
        params: const RemoteParams(),
      );
      runApp(
        ProviderScope(
          key: UniqueKey(),
          overrides: [servicesProvider.overrideWithValue(s)],
          child: SnapwitApp(home: build()),
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 7));
      // ignore: avoid_print
      print('SHOT ${lang}_${e.key}');
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }
  // ignore: avoid_print
  print('SHOT end');
}
