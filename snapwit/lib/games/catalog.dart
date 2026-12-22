import '../core/rng.dart';
import 'logic.dart';

/// The order of these values is part of the challenge-code format: append only.
enum GameId {
  reaction,
  visualMemory,
  numberMemory,
  colorConfusion,
  pattern,
  fastMath,
  findDiff,
  sequence,
  peripheral,
  tracking,
  oddOneOut,
  precisionTap,
  reverse,
  spatial,
  rhythm,
}

enum Skill { speed, memory, focus, logic, precision }

/// Static description of a mini-game. A game either runs against the clock
/// ([seconds] set) or for a fixed number of [rounds].
class GameDef {
  const GameDef(
    this.id,
    this.skill,
    this.generate, {
    this.seconds = 0,
    this.rounds = 0,
    this.k = 1,
    this.deadline = 6000,
  });

  final GameId id;
  final Skill skill;
  final Object Function(Rng r, double level) generate;
  final int seconds;
  final int rounds;

  /// Timed games: raw points at which the score reaches ~632.
  final double k;

  /// Impossible mode: time to answer once input is possible, in ms.
  final int deadline;

  bool get timed => seconds > 0;
}

const Map<GameId, GameDef> kGames = {
  GameId.reaction: GameDef(GameId.reaction, Skill.speed, ReactionRound.generate, rounds: 5),
  GameId.visualMemory: GameDef(
    GameId.visualMemory,
    Skill.memory,
    GridRound.generate,
    rounds: 5,
    deadline: 9000,
  ),
  GameId.numberMemory: GameDef(
    GameId.numberMemory,
    Skill.memory,
    DigitsRound.generate,
    rounds: 4,
    deadline: 11000,
  ),
  GameId.colorConfusion: GameDef(
    GameId.colorConfusion,
    Skill.speed,
    InkRound.generate,
    seconds: 25,
    k: 18,
    deadline: 2600,
  ),
  GameId.pattern: GameDef(
    GameId.pattern,
    Skill.logic,
    PatternRound.generate,
    seconds: 40,
    k: 8,
    deadline: 11000,
  ),
  GameId.fastMath: GameDef(
    GameId.fastMath,
    Skill.logic,
    MathRound.generate,
    seconds: 30,
    k: 12,
    deadline: 8000,
  ),
  GameId.findDiff: GameDef(
    GameId.findDiff,
    Skill.focus,
    DiffRound.generate,
    seconds: 40,
    k: 10,
    deadline: 12000,
  ),
  GameId.sequence: GameDef(GameId.sequence, Skill.memory, SequenceRound.generate, rounds: 4, deadline: 12000),
  GameId.peripheral: GameDef(
    GameId.peripheral,
    Skill.precision,
    PeripheralRound.generate,
    rounds: 8,
    deadline: 4000,
  ),
  GameId.tracking: GameDef(GameId.tracking, Skill.focus, TrackingRound.generate, rounds: 3, deadline: 6000),
  GameId.oddOneOut: GameDef(
    GameId.oddOneOut,
    Skill.focus,
    OddRound.generate,
    seconds: 30,
    k: 15,
    deadline: 7000,
  ),
  GameId.precisionTap: GameDef(GameId.precisionTap, Skill.precision, RingRound.generate, rounds: 6),
  GameId.reverse: GameDef(
    GameId.reverse,
    Skill.speed,
    ArrowRound.generate,
    seconds: 25,
    k: 18,
    deadline: 2200,
  ),
  GameId.spatial: GameDef(GameId.spatial, Skill.logic, WalkRound.generate, rounds: 5, deadline: 5000),
  GameId.rhythm: GameDef(GameId.rhythm, Skill.precision, RhythmRound.generate, rounds: 2),
};

/// Games with a clear right/wrong answer; used where one mistake ends the run.
const kImpossiblePool = [
  GameId.colorConfusion,
  GameId.oddOneOut,
  GameId.fastMath,
  GameId.pattern,
  GameId.reverse,
  GameId.visualMemory,
  GameId.peripheral,
  GameId.findDiff,
  GameId.spatial,
];

/// Games that fit in half a screen and end with a single action.
const kDuelPool = [
  GameId.reaction,
  GameId.colorConfusion,
  GameId.oddOneOut,
  GameId.fastMath,
  GameId.pattern,
  GameId.reverse,
];
