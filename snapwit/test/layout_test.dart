import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapwit/app_state.dart';
import 'package:snapwit/core/rng.dart';
import 'package:snapwit/data/store.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/l10n/app_localizations.dart';
import 'package:snapwit/ui/app.dart';
import 'package:snapwit/ui/run_plan.dart';
import 'package:snapwit/ui/screens/challenge_screen.dart';
import 'package:snapwit/ui/screens/duel_setup.dart';
import 'package:snapwit/ui/screens/game_screen.dart';
import 'package:snapwit/ui/screens/mix_screen.dart';
import 'package:snapwit/ui/screens/premium_screen.dart';
import 'package:snapwit/ui/screens/result_screen.dart';
import 'package:snapwit/ui/screens/settings_screen.dart';
import 'package:snapwit/ui/screens/share_screen.dart';

import 'support/harness.dart';

/// Any overflow or build error fails the test, so this sweep covers every
/// screen in every language on a small phone with large text, and on a tablet.
void main() {
  setUpAll(loadFonts);

  final r = Rng(3);
  final now = DateTime.now();
  final runs = [
    for (var i = 0; i < 90; i++)
      Run(
        game: GameId.values[i % 15].name,
        mode: 'quick',
        score: r.range(200, 990),
        at: now.subtract(Duration(hours: (90 - i) * 5)),
        meanMs: 400,
      ),
    Run(game: 'impossible', mode: 'impossible', score: 12, at: now),
  ];
  const summary = RunSummary(
    plan: RunPlan(mode: Mode.challenge, games: [GameId.colorConfusion], seed: 9, fair: true, toBeat: 640),
    score: 847,
    marks: [1, 1, 0, 1, 1, .4, 1, 1],
    meanMs: 512,
    accuracy: .9,
    previousBest: 700,
  );
  const mix = RunSummary(
    plan: RunPlan(
      mode: Mode.daily,
      games: [GameId.peripheral, GameId.colorConfusion, GameId.tracking],
      seed: 9,
      fair: true,
    ),
    score: 612,
    marks: [1, 0, 1],
    parts: {GameId.peripheral: 500, GameId.colorConfusion: 700, GameId.tracking: 636},
  );

  final screens = <String, Widget Function()>{
    'home': () => const Shell(),
    'training': () => const Shell(tab: 1),
    'stats': () => const Shell(tab: 2),
    'settings': () => const SettingsScreen(),
    'premium': () => const PremiumScreen(),
    'challenge': () => const ChallengeScreen(),
    'duel': () => const DuelSetup(),
    'mix': () => const MixScreen(),
    'result': () => const ResultScreen(summary),
    'result mix': () => const ResultScreen(mix),
    'share': () => const ShareScreen(summary),
    'impossible intro': () => GameScreen(RunPlan.impossible()),
    for (final g in GameId.values) 'intro ${g.name}': () => GameScreen(RunPlan.training(g)),
  };

  const sizes = {
    'small phone, large text': (Size(320, 568), 1.6),
    'phone': (Size(412, 915), 1.0),
    'tablet': (Size(840, 1200), 1.0),
  };

  for (final loc in AppLocalizations.supportedLocales) {
    for (final z in sizes.entries) {
      // English everywhere; other languages where text is tightest.
      if (loc.languageCode != 'en' && z.key != 'small phone, large text') continue;
      testWidgets('${loc.languageCode}, ${z.key}', (t) async {
        setScreen(t, z.value.$1, text: z.value.$2);
        final s = await makeServices(
          runs: runs,
          kv: {
            'settings': Settings(
              locale: loc,
              theme: loc.languageCode == 'pl' ? ThemeMode.dark : ThemeMode.light,
            ).toJson(),
          },
        );
        final broken = <String>[];
        for (final e in screens.entries) {
          await t.pumpWidget(
            KeyedSubtree(
              key: ValueKey(e.key),
              child: appWith(s, home: e.value()),
            ),
          );
          await run(t, const Duration(milliseconds: 1500), stepMs: 150);
          void check() {
            for (Object? x = t.takeException(); x != null; x = t.takeException()) {
              broken.add('${e.key}: ${'$x'.split('\n').first}');
            }
          }

          check();
          final list = find.byType(Scrollable);
          if (list.evaluate().isNotEmpty) {
            for (var i = 0; i < 6; i++) {
              await t.drag(list.first, const Offset(0, -450), warnIfMissed: false);
              await t.pump(const Duration(milliseconds: 100));
            }
          }
          check();
        }
        expect(broken, isEmpty, reason: broken.join('\n'));
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 6));
      });
    }
  }

  testWidgets('first launch: one tap to the first round', (t) async {
    setScreen(t, const Size(360, 720));
    final s = await makeServices();
    await t.pumpWidget(appWith(s));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('How fast are you?'), findsOneWidget);
    await t.tap(find.text('Start'));
    await run(t, const Duration(milliseconds: 700));
    expect(find.byType(GameScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('challenge code entry', (t) async {
    setScreen(t, const Size(360, 720));
    final s = await makeServices(runs: runs);
    await t.pumpWidget(appWith(s, home: const ChallengeScreen()));
    await t.enterText(find.byType(TextField), 'AAAA-AAAA');
    await t.tap(find.text('Go'));
    await t.pump();
    expect(find.textContaining('This code does not work'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Beat me! https://x.y/c/${codeFor(summary)}');
    await t.tap(find.text('Go'));
    await run(t, const Duration(milliseconds: 600));
    expect(find.text('To beat: 847'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('settings change language and theme at once', (t) async {
    setScreen(t, const Size(360, 900));
    final s = await makeServices(runs: runs);
    await t.pumpWidget(appWith(s, home: const SettingsScreen()));
    await t.pump();
    await t.tap(find.text('Dark'));
    await t.pump();
    expect(Theme.of(t.element(find.byType(SettingsScreen))).brightness, Brightness.dark);
    await t.tap(find.byType(DropdownButton<String>));
    await run(t, const Duration(milliseconds: 500));
    await t.tap(find.text('Polski').last);
    await run(t, const Duration(milliseconds: 500));
    expect(find.text('Ustawienia'), findsOneWidget);
    expect((s.store.kv['settings']! as Map)['locale'], 'pl');
  });

  testWidgets('screen reader and touch target guidelines', (t) async {
    setScreen(t, const Size(400, 1600));
    final h = t.ensureSemantics();
    final s = await makeServices(runs: runs);
    for (final w in [const Shell(), const SettingsScreen(), const ResultScreen(summary)]) {
      await t.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: appWith(s, home: w),
        ),
      );
      await run(t, const Duration(milliseconds: 1500), stepMs: 100);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
    h.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  test(
    'fonts bundle',
    () async => expect((await rootBundle.load('assets/fonts/Archivo.ttf')).lengthInBytes, greaterThan(1000)),
  );
}
