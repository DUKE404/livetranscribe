import 'dart:math' as math;

import '../core/rng.dart';
import 'catalog.dart';

class RoundOutcome {
  const RoundOutcome(this.quality, this.level, this.ms);

  /// 0-1. Anything from [passMark] up counts as solved.
  final double quality;
  final double level;

  /// Time from input being possible to the answer.
  final int ms;
  static const passMark = .5999;
  bool get solved => quality >= passMark;
}

/// Rules of one run of one game: which level comes next and what it is worth.
///
/// * [fair] runs (daily, challenge, duel) follow a fixed difficulty ladder so
///   every player with the same seed sees identical rounds.
/// * Other runs adapt to the player.
class RunEngine {
  RunEngine(this.def, {required this.seed, this.fair = false, double startLevel = 1, this.short = false})
    : _level = startLevel.clamp(minLevel, maxLevel).toDouble();

  final GameDef def;
  final int seed;
  final bool fair;

  /// Reduced length used inside mixes.
  final bool short;
  double _level;
  final outcomes = <RoundOutcome>[];

  static const minLevel = 1.0, maxLevel = 12.0, shortSeconds = 20, shortRounds = 3;

  int get seconds => short ? shortSeconds : def.seconds;
  int get rounds {
    if (!short) return def.rounds;
    return def.id == GameId.rhythm ? 1 : math.min(def.rounds, def.id == GameId.peripheral ? 5 : shortRounds);
  }

  int get index => outcomes.length;
  bool get finished => !def.timed && index >= rounds;
  double get endLevel => _level;

  /// Position on the fair ladder.
  double ladder(int i) {
    if (def.timed) return math.min(10, 2 + i * .5);
    return rounds == 1 ? 5 : 2 + 7 * i / (rounds - 1);
  }

  double get level => fair ? ladder(index) : _level;

  /// Harder rounds are worth more.
  static double weight(double level) => .55 + .045 * level.clamp(1, 10);

  Object nextRound() => def.generate(Rng.of([seed, def.id.index, index]), level);

  void record(double quality, int ms) {
    final o = RoundOutcome(quality.isFinite ? quality.clamp(0, 1).toDouble() : 0, level, math.max(0, ms));
    outcomes.add(o);
    _level = (_level + (o.solved ? .6 : -.8)).clamp(minLevel, maxLevel);
  }

  /// Always 0-1000.
  int get score {
    if (outcomes.isEmpty) return 0;
    if (def.timed) {
      var raw = 0.0;
      for (final o in outcomes) {
        raw += (o.solved ? o.quality : -.6) * weight(o.level);
      }
      final k = def.k * seconds / def.seconds;
      return (1000 * (1 - math.exp(-math.max(0, raw) / k))).round();
    }
    var got = 0.0, max = 0.0;
    for (var i = 0; i < rounds; i++) {
      max += weight(ladder(i));
      if (i < outcomes.length) got += outcomes[i].quality * weight(outcomes[i].level);
    }
    return (1000 * got / max).round().clamp(0, 1000);
  }

  int get solved => outcomes.where((o) => o.solved).length;
  double get accuracy => outcomes.isEmpty ? 0 : solved / outcomes.length;

  /// Mean answer time over solved rounds, or null if there were none.
  int? get meanMs {
    final s = outcomes.where((o) => o.solved).toList();
    return s.isEmpty ? null : s.fold<int>(0, (a, o) => a + o.ms) ~/ s.length;
  }
}

/// Level curve of Impossible mode: starts hard and keeps going past the cap.
double impossibleLevel(int round) => math.min(14, 4 + round * .6);
double impossibleTimeFactor(int round) => math.max(.45, 1 - round * .025);

/// The daily mix: three games from three different skills, the same for
/// everyone on that date. [bonus] selects the second set of the day.
List<GameId> mixGames(int seed) {
  final r = Rng.of([seed, 777]);
  return [
    for (final s in r.sample(Skill.values, 3)) r.pick(kGames.values.where((g) => g.skill == s).toList()).id,
  ];
}

int dayNumber(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
int dailySeed(DateTime d, {bool bonus = false}) =>
    Rng.of([dayNumber(d), bonus ? 2 : 1, 4242]).next32() & 0xFFFFF;
