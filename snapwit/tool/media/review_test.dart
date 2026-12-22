// Renders real app screens to PNG for visual review and store listings.
//   flutter test tool/media/review_test.dart --dart-define=OUT=/tmp/shots [--dart-define=LANG=pl]
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapwit/app_state.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/games/round_view.dart';
import 'package:snapwit/ui/app.dart';
import 'package:snapwit/ui/run_plan.dart';
import 'package:snapwit/ui/screens/challenge_screen.dart';
import 'package:snapwit/ui/screens/duel_screen.dart';
import 'package:snapwit/ui/screens/game_screen.dart';
import 'package:snapwit/ui/screens/premium_screen.dart';
import 'package:snapwit/ui/screens/result_screen.dart';
import 'package:snapwit/ui/screens/settings_screen.dart';
import 'package:snapwit/ui/screens/share_screen.dart';

import '../../test/support/harness.dart';
import 'sample.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/shots');
const lang = String.fromEnvironment('LANG', defaultValue: 'en');
const only = String.fromEnvironment('ONLY'); // comma-separated screen names
const dpr = 2.0;

void main() {
  setUpAll(loadFonts);
  setUp(mockPlugins);
  final screens = <String, (Widget Function(), int)>{
    'welcome': (() => const Shell(), 1800),
    'home': (() => const Shell(), 600),
    'training': (() => const Shell(tab: 1), 600),
    'stats': (() => const Shell(tab: 2), 600),
    'settings': (() => const SettingsScreen(), 400),
    'premium': (() => const PremiumScreen(), 400),
    'challenge': (() => const ChallengeScreen(), 400),
    'result': (() => const ResultScreen(sampleSummary), 2000),
    'share': (() => const ShareScreen(sampleSummary), 600),
    'intro': (() => GameScreen(RunPlan.training(GameId.pattern)), 1500),
    'impossible': (() => GameScreen(RunPlan.impossible()), 400),
    'duel': (
      () => DuelScreen(only: GameId.colorConfusion, pilots: (Pilot(thinkMs: 700), Pilot(thinkMs: 900))),
      3900,
    ),
    for (final g in GameId.values)
      'play_${g.name}': (
        () => GameScreen(
          RunPlan(mode: Mode.quick, games: [g], seed: 21, fair: true),
          skipIntro: true,
          pilot: Pilot(thinkMs: 600),
          onSummary: (_) {},
        ),
        const {
              GameId.numberMemory: 1200,
              GameId.visualMemory: 700,
              GameId.tracking: 900,
              GameId.rhythm: 4200,
              GameId.spatial: 1400,
              GameId.sequence: 900,
              GameId.peripheral: 2350,
              GameId.precisionTap: 1300,
              GameId.reaction: 900,
            }[g] ??
            6000,
      ),
  };
  for (final dark in [false, true]) {
    testWidgets('render ${dark ? 'dark' : 'light'}', (t) async {
      setScreen(t, const Size(412, 892), dpr: dpr);
      for (final e in screens.entries) {
        if (only.isNotEmpty && !only.split(',').contains(e.key)) continue;
        final s = await makeServices(
          runs: e.key == 'welcome' ? [] : sampleRuns(),
          kv: {
            'settings': Settings(
              theme: dark ? ThemeMode.dark : ThemeMode.light,
              locale: Locale(lang),
            ).toJson(),
          },
        );
        final key = GlobalKey();
        await t.pumpWidget(
          RepaintBoundary(
            key: key,
            child: appWith(s, home: e.value.$1()),
          ),
        );
        await run(t, Duration(milliseconds: e.value.$2));
        await t.runAsync(() async {
          final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await b.toImage(pixelRatio: dpr);
          final d = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/${dark ? 'dark' : 'light'}_${e.key}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(d!.buffer.asUint8List());
        });
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 6));
      }
    });
  }
}
