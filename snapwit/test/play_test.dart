import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/games/engine.dart';
import 'package:snapwit/games/round_view.dart';
import 'package:snapwit/ui/run_plan.dart';
import 'package:snapwit/ui/screens/duel_screen.dart';
import 'package:snapwit/ui/screens/game_screen.dart';

import 'support/harness.dart';

/// The pilot plays through the same widgets and callbacks a finger does.
void main() {
  setUpAll(loadFonts);

  Future<RunSummary> play(WidgetTester t, RunPlan plan, double accuracy, {int think = 450}) async {
    setScreen(t, const Size(360, 720));
    RunSummary? out;
    final s = await makeServices();
    await t.pumpWidget(
      appWith(
        s,
        home: GameScreen(
          plan,
          skipIntro: true,
          pilot: Pilot(accuracy: accuracy, thinkMs: think),
          onSummary: (x) => out = x,
        ),
      ),
    );
    for (var i = 0; i < 9000 && out == null; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (plan.mix && find.text('Start').evaluate().isNotEmpty) await t.tap(find.text('Start'));
    }
    expect(out, isNotNull, reason: 'run never finished');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
    return out!;
  }

  for (final g in GameId.values) {
    testWidgets('${g.name}: good play scores well, bad play badly', (t) async {
      final plan = RunPlan(mode: Mode.quick, games: [g], seed: 42, fair: true);
      final good = await play(t, plan, 1, think: g == GameId.reaction ? 160 : 450);
      final bad = await play(t, plan, 0);
      expect(good.score, inInclusiveRange(600, 1000), reason: 'good ${good.score}');
      expect(bad.score, lessThan(300), reason: 'bad ${bad.score}');
      if (!kGames[g]!.timed) expect(good.marks.length, kGames[g]!.rounds);
    });
  }

  testWidgets('daily mix runs three games in about a minute', (t) async {
    final r = await play(t, RunPlan.daily(DateTime(2027, 1, 1)), 1);
    expect(r.parts.length, 3);
    expect(r.score, greaterThan(500));
  });

  testWidgets('impossible ends on the first mistake', (t) async {
    const plan = RunPlan(mode: Mode.impossible, games: [], seed: 5, fair: true);
    expect((await play(t, plan, 0)).score, 0);
    expect((await play(t, plan, .9, think: 300)).score, greaterThan(0));
  });

  testWidgets('duel: the better side wins', (t) async {
    setScreen(t, const Size(360, 720));
    final s = await makeServices();
    await t.pumpWidget(
      appWith(
        s,
        home: DuelScreen(pilots: (Pilot(accuracy: 1, thinkMs: 300), Pilot(accuracy: 1, thinkMs: 900))),
      ),
    );
    await run(t, const Duration(seconds: 45), stepMs: 30);
    expect(find.text('You win!'), findsOneWidget);
    expect(find.text('Rematch'), findsNWidgets(2));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('leaving the app pauses, and the open round counts as a miss', (t) async {
    setScreen(t, const Size(360, 720));
    final s = await makeServices();
    await t.pumpWidget(appWith(s, home: GameScreen(RunPlan.quick(GameId.fastMath), skipIntro: true)));
    await run(t, const Duration(seconds: 2));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('Paused'), findsOneWidget);
    await run(t, const Duration(seconds: 60), stepMs: 100); // time must not run out meanwhile
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.tap(find.text('Continue'));
    await run(t, const Duration(seconds: 1));
    expect(find.byType(RoundView), findsOneWidget);
    await run(t, const Duration(seconds: 28));
    await run(t, const Duration(seconds: 2));
    expect(s.store.runs.single.score, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  test('level ladder tops out where the spec says', () {
    final e = RunEngine(kGames[GameId.reverse]!, seed: 1, fair: true);
    expect((e.ladder(0), e.ladder(100)), (2, 10));
  });
}
