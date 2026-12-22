import 'dart:math' as math;

import '../games/catalog.dart';
import '../games/engine.dart';
import 'store.dart';

enum Achievement {
  firstGame,
  allGames,
  score800,
  score950,
  streak3,
  streak7,
  streak30,
  games100,
  brain500,
  brain700,
  impossible10,
  impossible20,
  duel,
  challenge,
}

/// Everything derived from the list of runs. Pure, so it is easy to test.
class Progress {
  Progress(this.runs, {DateTime? now, this.earned = const {}}) : now = now ?? DateTime.now();

  final List<Run> runs;
  final DateTime now;
  final Set<String> earned;

  late final Map<String, int> _best = () {
    final m = <String, int>{};
    for (final r in runs) {
      m[r.game] = math.max(m[r.game] ?? 0, r.score);
    }
    return m;
  }();

  int best(String game) => _best[game] ?? 0;
  bool played(GameId g) => _best.containsKey(g.name);

  /// Current form in one game: mean of the best three of the last ten runs,
  /// so a single lucky or unlucky run does not swing it.
  late final Map<GameId, int> form = () {
    final m = <GameId, int>{};
    for (final g in GameId.values) {
      final last = <int>[];
      for (final r in runs.reversed) {
        if (r.game == g.name) last.add(r.score);
        if (last.length == 10) break;
      }
      if (last.isEmpty) continue;
      last.sort((a, b) => b.compareTo(a));
      final top = last.take(3).toList();
      m[g] = (top.reduce((a, b) => a + b) / top.length).round();
    }
    return m;
  }();

  /// 0-1000. Mean of the three games of the skill; unplayed games count as 0.
  int skill(Skill s) {
    final g = kGames.values.where((d) => d.skill == s);
    return (g.fold<int>(0, (a, d) => a + (form[d.id] ?? 0)) / g.length).round();
  }

  /// 0-1000, the mean of the five skills. A game score, not a test of
  /// intelligence or health.
  late final int brainScore = (Skill.values.fold<int>(0, (a, s) => a + skill(s)) / Skill.values.length)
      .round();

  late final Map<int, int> gamesPerDay = () {
    final m = <int, int>{};
    for (final r in runs) {
      m.update(dayNumber(r.at), (v) => v + 1, ifAbsent: () => 1);
    }
    return m;
  }();

  bool get playedToday => gamesPerDay.containsKey(dayNumber(now));

  /// Consecutive days with at least one finished game, ending today or yesterday.
  late final int streak = () {
    var d = dayNumber(now);
    if (!gamesPerDay.containsKey(d)) d--;
    var n = 0;
    while (gamesPerDay.containsKey(d - n)) {
      n++;
    }
    return n;
  }();

  late final int longestStreak = () {
    var best = 0, cur = 0;
    int? prev;
    for (final d in gamesPerDay.keys.toList()..sort()) {
      cur = prev != null && d == prev + 1 ? cur + 1 : 1;
      best = math.max(best, cur);
      prev = d;
    }
    return best;
  }();

  /// Next thing worth playing: anything new first, then the weakest form.
  GameId suggest({GameId? not}) {
    final c = GameId.values.where((g) => g != not).toList();
    for (final g in c) {
      if (!played(g)) return g;
    }
    c.sort((a, b) => form[a]!.compareTo(form[b]!));
    return c[dayNumber(now) % 3 == 0 ? 1 : 0];
  }

  Set<Achievement> get reached {
    final ids = GameId.values.map((g) => g.name).toSet();
    final top = runs.where((r) => ids.contains(r.game)).fold<int>(0, (a, r) => math.max(a, r.score));
    return {
      if (runs.isNotEmpty) Achievement.firstGame,
      if (GameId.values.every(played)) Achievement.allGames,
      if (top >= 800) Achievement.score800,
      if (top >= 950) Achievement.score950,
      if (longestStreak >= 3) Achievement.streak3,
      if (longestStreak >= 7) Achievement.streak7,
      if (longestStreak >= 30) Achievement.streak30,
      if (runs.length >= 100) Achievement.games100,
      if (brainScore >= 500) Achievement.brain500,
      if (brainScore >= 700) Achievement.brain700,
      if (best('impossible') >= 10) Achievement.impossible10,
      if (best('impossible') >= 20) Achievement.impossible20,
      if (runs.any((r) => r.mode == 'duel')) Achievement.duel,
      if (runs.any((r) => r.mode == 'challenge')) Achievement.challenge,
    };
  }
}
