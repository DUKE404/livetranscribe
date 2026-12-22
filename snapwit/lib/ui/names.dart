import '../data/progress.dart';
import '../games/catalog.dart';
import '../l10n/app_localizations.dart';

extension Names on AppLocalizations {
  String game(GameId g) => switch (g) {
    GameId.reaction => gReaction,
    GameId.visualMemory => gVisualMemory,
    GameId.numberMemory => gNumberMemory,
    GameId.colorConfusion => gColorConfusion,
    GameId.pattern => gPattern,
    GameId.fastMath => gFastMath,
    GameId.findDiff => gFindDiff,
    GameId.sequence => gSequence,
    GameId.peripheral => gPeripheral,
    GameId.tracking => gTracking,
    GameId.oddOneOut => gOddOneOut,
    GameId.precisionTap => gPrecisionTap,
    GameId.reverse => gReverse,
    GameId.spatial => gSpatial,
    GameId.rhythm => gRhythm,
  };

  String how(GameId g) => switch (g) {
    GameId.reaction => hReaction,
    GameId.visualMemory => hVisualMemory,
    GameId.numberMemory => hNumberMemory,
    GameId.colorConfusion => hColorConfusion,
    GameId.pattern => hPattern,
    GameId.fastMath => hFastMath,
    GameId.findDiff => hFindDiff,
    GameId.sequence => hSequence,
    GameId.peripheral => hPeripheral,
    GameId.tracking => hTracking,
    GameId.oddOneOut => hOddOneOut,
    GameId.precisionTap => hPrecisionTap,
    GameId.reverse => hReverse,
    GameId.spatial => hSpatial,
    GameId.rhythm => hRhythm,
  };

  String skill(Skill s) => switch (s) {
    Skill.speed => sSpeed,
    Skill.memory => sMemory,
    Skill.focus => sFocus,
    Skill.logic => sLogic,
    Skill.precision => sPrecision,
  };

  /// Title of a stored run.
  String runName(String key) => switch (key) {
    'mix' => modeMix,
    'impossible' => modeImpossible,
    'duel' => modeDuel,
    _ => game(GameId.values.asNameMap()[key] ?? GameId.reaction),
  };

  String achievement(Achievement a) => switch (a) {
    Achievement.firstGame => aFirstGame,
    Achievement.allGames => aAllGames,
    Achievement.score800 => aScore(800),
    Achievement.score950 => aScore(950),
    Achievement.streak3 => aStreak(3),
    Achievement.streak7 => aStreak(7),
    Achievement.streak30 => aStreak(30),
    Achievement.games100 => aGames(100),
    Achievement.brain500 => aBrain(500),
    Achievement.brain700 => aBrain(700),
    Achievement.impossible10 => aImpossible(10),
    Achievement.impossible20 => aImpossible(20),
    Achievement.duel => aDuel,
    Achievement.challenge => aChallenge,
  };

  /// One remark per score band, so results never read like a diagnosis.
  String remark(int score) => score >= 900
      ? rTop
      : score >= 750
      ? rGreat
      : score >= 550
      ? rGood
      : score >= 300
      ? rOk
      : rLow;
}
