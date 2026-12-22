import 'package:snapwit/core/rng.dart';
import 'package:snapwit/data/store.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/ui/run_plan.dart';

/// Example history of an imaginary player who has been playing for a month.
/// Used only for screenshots and tests, never shown as other people's data.
List<Run> sampleRuns({DateTime? now}) {
  final t = now ?? DateTime.now();
  final r = Rng(8);
  return [
    for (var day = 30; day >= 0; day--)
      if (day < 9 || r.chance(.6))
        for (var i = 0, n = r.range(1, 7); i < n; i++)
          () {
            final g = r.pick(GameId.values);
            final base = 430 + (30 - day) * 9 + (g.index % 4) * 25;
            return Run(
              game: g.name,
              mode: 'quick',
              score: (base + r.range(-90, 90)).clamp(120, 965),
              at: t.subtract(Duration(days: day, minutes: 10 + 7 * (n - i))),
              level: 5,
              accuracy: .85,
              meanMs: 620 - (30 - day) * 6 + r.range(-40, 40),
            );
          }(),
    for (final g in GameId.values)
      Run(
        game: g.name,
        mode: 'quick',
        score: 640 + g.index * 13,
        at: t.subtract(const Duration(hours: 5)),
        meanMs: 480,
      ),
    Run(game: 'impossible', mode: 'impossible', score: 14, at: t.subtract(const Duration(hours: 4))),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

const sampleSummary = RunSummary(
  plan: RunPlan(mode: Mode.quick, games: [GameId.reaction], seed: 4242, fair: true),
  score: 847,
  marks: [.82, .9, .74, .88, .91],
  meanMs: 254,
  accuracy: 1,
  previousBest: 791,
);
