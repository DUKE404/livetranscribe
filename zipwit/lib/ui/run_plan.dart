import 'dart:math';

import '../core/challenge_code.dart';
import '../games/catalog.dart';
import '../games/engine.dart';

enum Mode { quick, training, daily, challenge, impossible, custom }

/// Describes one run from start to result screen.
class RunPlan {
  const RunPlan({
    required this.mode,
    required this.games,
    required this.seed,
    this.fair = false,
    this.toBeat = 0,
    this.bonus = false,
  });

  final Mode mode;

  /// Empty for Impossible, which picks a game every round.
  final List<GameId> games;
  final int seed;

  /// Same rounds for everyone with this seed. True for everything except
  /// Training and Custom Mix, whose difficulty adapts to the player.
  final bool fair;
  final int toBeat;
  final bool bonus;

  bool get mix => games.length > 1;
  bool get short => mix;
  GameId? get single => games.length == 1 ? games.first : null;

  static int newSeed() => Random().nextInt(Challenge.seedMask + 1);

  factory RunPlan.quick(GameId g) => RunPlan(mode: Mode.quick, games: [g], seed: newSeed(), fair: true);
  factory RunPlan.training(GameId g) => RunPlan(mode: Mode.training, games: [g], seed: newSeed());
  factory RunPlan.impossible() =>
      RunPlan(mode: Mode.impossible, games: const [], seed: newSeed(), fair: true);
  factory RunPlan.custom(List<GameId> g) => RunPlan(mode: Mode.custom, games: g, seed: newSeed());

  factory RunPlan.daily(DateTime day, {bool bonus = false}) {
    final seed = dailySeed(day, bonus: bonus);
    return RunPlan(mode: Mode.daily, games: mixGames(seed), seed: seed, fair: true, bonus: bonus);
  }

  factory RunPlan.challenge(Challenge c) => RunPlan(
    mode: Mode.challenge,
    games: c.game == null ? mixGames(c.seed) : [c.game!],
    seed: c.seed,
    fair: true,
    toBeat: c.score,
  );

  /// Repeating a fair run would replay memorised rounds, so "again" always
  /// means new rounds; only challenge and daily keep their seed.
  RunPlan again() => switch (mode) {
    Mode.quick => RunPlan.quick(games.first),
    Mode.training => RunPlan.training(games.first),
    Mode.impossible => RunPlan.impossible(),
    Mode.custom => RunPlan.custom(games),
    Mode.challenge => RunPlan.challenge(Challenge(game: single, seed: newSeed(), score: 0)),
    Mode.daily => this,
  };
}

/// What the result screen needs.
class RunSummary {
  const RunSummary({
    required this.plan,
    required this.score,
    required this.marks,
    this.parts = const {},
    this.meanMs,
    this.accuracy = 0,
    this.previousBest = 0,
  });

  final RunPlan plan;

  /// 0-1000; rounds survived in Impossible mode.
  final int score;

  /// Quality of every round, for the strip on the result card.
  final List<double> marks;
  final Map<GameId, int> parts;
  final int? meanMs;
  final double accuracy;
  final int previousBest;

  bool get impossible => plan.mode == Mode.impossible;
  bool get newBest => score > previousBest;
}
