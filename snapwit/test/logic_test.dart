import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:snapwit/core/challenge_code.dart';
import 'package:snapwit/core/rng.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/games/engine.dart';
import 'package:snapwit/games/logic.dart';

void forEachRound<T>(GameId id, void Function(T d, double level) check) {
  for (final level in [1.0, 2.0, 3.5, 5.0, 6.0, 7.0, 8.5, 10.0, 12.0, 14.0]) {
    for (var s = 0; s < 400; s++) {
      check(kGames[id]!.generate(Rng.of([s, id.index]), level) as T, level);
    }
  }
}

void main() {
  group('rng', () {
    test('fixed output: changing it breaks shared challenges', () {
      final r = Rng.of([1, 2, 3]);
      expect([for (var i = 0; i < 4; i++) r.next32()], [872171518, 3057349111, 759798563, 1904179577]);
    });
    test('roughly uniform', () {
      final r = Rng(7), n = List.filled(10, 0);
      for (var i = 0; i < 100000; i++) {
        n[r.below(10)]++;
      }
      expect(n.every((v) => (v - 10000).abs() < 500), isTrue, reason: '$n');
    });
  });

  group('every game', () {
    test('same seed gives the same round', () {
      for (final g in GameId.values) {
        for (var i = 0; i < 20; i++) {
          final a = RunEngine(kGames[g]!, seed: 99 + i, fair: true).nextRound();
          final b = RunEngine(kGames[g]!, seed: 99 + i, fair: true).nextRound();
          expect(describe(a), describe(b), reason: g.name);
        }
      }
    });
    test('15 games, 3 per skill', () {
      expect(kGames.length, 15);
      for (final s in Skill.values) {
        expect(kGames.values.where((g) => g.skill == s).length, 3);
      }
    });
  });

  group('rounds are solvable and unambiguous', () {
    test(
      'math: exactly one option is right',
      () => forEachRound<MathRound>(GameId.fastMath, (d, _) {
        expect(d.options.toSet().length, 4);
        expect(d.options.where(d.check).toList(), [d.options[d.answer]]);
        expect(d.options.every((v) => v > 0), isTrue);
      }),
    );
    test(
      'pattern: options differ visibly',
      () => forEachRound<PatternRound>(GameId.pattern, (d, _) {
        expect(d.options.toSet().length, 4);
        expect(d.shown.toSet().length, greaterThan(1), reason: '${d.shown}');
      }),
    );
    test(
      'odd one out: the odd shape looks different',
      () => forEachRound<OddRound>(GameId.oddOneOut, (d, _) {
        expect(d.odd == d.common, isFalse);
        expect(d.index, inInclusiveRange(0, d.size * d.size - 1));
      }),
    );
    test(
      'find the difference: exactly one change',
      () => forEachRound<DiffRound>(GameId.findDiff, (d, _) {
        final diff = [
          for (var i = 0; i < d.left.length; i++)
            if (d.left[i].glyph != d.right[i].glyph) i,
        ];
        expect(diff, [d.changed]);
        expect(d.nearest(d.left[d.changed].x, d.left[d.changed].y, 1.6), d.changed);
      }),
    );
    test(
      'ring or core: two different colors, both offered',
      () => forEachRound<InkRound>(GameId.colorConfusion, (d, _) {
        expect(d.ring, isNot(d.core));
        expect(d.options, containsAll([d.ring, d.core]));
        expect(d.options.toSet().length, d.options.length);
      }),
    );
    test(
      'blind walk stays on the board',
      () => forEachRound<WalkRound>(GameId.spatial, (d, _) {
        var c = d.start;
        for (final m in d.moves) {
          c = WalkRound.apply(c, m, d.size);
          expect(c, greaterThanOrEqualTo(0));
        }
        expect(c, d.end);
        expect(d.end, isNot(d.start));
      }),
    );
    test(
      'tracking stays inside the arena',
      () => forEachRound<TrackingRound>(GameId.tracking, (d, _) {
        for (final ms in [0, 1234, d.moveMs, d.moveMs + 999]) {
          for (var i = 0; i < d.balls; i++) {
            final (x, y) = d.at(i, ms);
            expect(x, inInclusiveRange(TrackingRound.radius - 1e-9, 1 - TrackingRound.radius + 1e-9));
            expect(y, inInclusiveRange(TrackingRound.radius - 1e-9, 1 - TrackingRound.radius + 1e-9));
          }
        }
        expect(d.at(0, d.moveMs), d.at(0, d.moveMs + 500));
      }),
    );
    test(
      'reaction: decoys end well before the signal',
      () => forEachRound<ReactionRound>(GameId.reaction, (d, _) {
        for (final t in d.decoys) {
          expect(t + ReactionRound.decoyLength, lessThan(d.goAt - 200));
        }
      }),
    );
    test('sequence and digits never repeat back to back', () {
      forEachRound<SequenceRound>(GameId.sequence, (d, _) {
        for (var i = 1; i < d.steps.length; i++) {
          expect(d.steps[i], isNot(d.steps[i - 1]));
        }
      });
      forEachRound<DigitsRound>(
        GameId.numberMemory,
        (d, _) => expect(RegExp(r'(\d)\1').hasMatch(d.digits), isFalse),
      );
    });
    test(
      'flash is at least three 60 Hz frames',
      () => forEachRound<PeripheralRound>(
        GameId.peripheral,
        (d, _) => expect(d.flashMs, greaterThanOrEqualTo(50)),
      ),
    );
    test(
      'ring: hitMs is when the ring meets the target',
      () => forEachRound<RingRound>(GameId.precisionTap, (d, _) {
        expect(d.radiusAt(d.hitMs), closeTo(d.targetRadius, .003));
      }),
    );
    test('higher level is harder', () {
      int digits(double l) => (kGames[GameId.numberMemory]!.generate(Rng(1), l) as DigitsRound).digits.length;
      expect(digits(1), lessThan(digits(5)));
      expect(digits(5), lessThan(digits(10)));
    });
  });

  group('scoring rules', () {
    test('reaction: anticipation scores nothing', () {
      expect(ReactionRound.quality(40), 0);
      expect(ReactionRound.quality(99), 0);
      expect(ReactionRound.quality(190), 1);
      expect(ReactionRound.quality(300), closeTo(.744, .01));
      expect(ReactionRound.quality(900), 0);
    });
    test('rhythm ignores constant latency', () {
      const d = RhythmRound([500], 4, 5);
      expect(d.quality([0, 500, 1000, 1500, 2000]), 1);
      expect(d.quality([170, 670, 1170, 1670, 2170]), 1);
      expect(d.quality([0, 700, 1400, 2100, 2800]), 0);
      expect(d.quality([0, 500]), 0);
    });
    test('digits give partial credit below the pass mark', () {
      const d = DigitsRound('1234', 0);
      expect(d.quality('1234'), 1);
      expect(d.quality('1235'), lessThan(RoundOutcome.passMark));
    });
    test('score stays within 0-1000 for any input', () {
      final r = Rng(5);
      for (final def in kGames.values) {
        for (var n = 0; n < 200; n++) {
          final e = RunEngine(
            def,
            seed: n,
            fair: r.chance(.5),
            short: r.chance(.5),
            startLevel: r.between(-3, 30),
          );
          for (var i = 0; i < 60 && !e.finished; i++) {
            e.record(r.pick([0.0, 1.0, .5, double.nan, double.infinity, -4, 9]), r.range(-50, 5000));
          }
          expect(e.score, inInclusiveRange(0, 1000));
        }
      }
    });
    test('perfect fair run of a fixed game is exactly 1000, an empty one 0', () {
      for (final def in kGames.values.where((d) => !d.timed)) {
        final e = RunEngine(def, seed: 1, fair: true);
        expect(e.score, 0);
        while (!e.finished) {
          e.record(1, 300);
        }
        expect(e.score, 1000, reason: def.id.name);
      }
    });
    test('random tapping does not pay in timed games', () {
      final r = Rng(3);
      for (final def in kGames.values.where((d) => d.timed)) {
        var sum = 0;
        for (var n = 0; n < 50; n++) {
          final e = RunEngine(def, seed: n, fair: true);
          for (var i = 0; i < 60; i++) {
            e.record(r.chance(.25) ? 1 : 0, 100);
          }
          sum += e.score;
        }
        expect(sum / 50, lessThan(60), reason: def.id.name);
      }
    });
    test('answering faster or better never lowers a score', () {
      for (final def in kGames.values.where((d) => d.timed)) {
        final e = RunEngine(def, seed: 1, fair: true);
        var prev = 0;
        for (var i = 0; i < 40; i++) {
          e.record(1, 500);
          expect(e.score, greaterThanOrEqualTo(prev));
          prev = e.score;
        }
      }
    });
    test('training adapts in both directions and stays bounded', () {
      final e = RunEngine(kGames[GameId.fastMath]!, seed: 1, startLevel: 5);
      e.record(1, 1);
      expect(e.level, greaterThan(5));
      for (var i = 0; i < 30; i++) {
        e.record(0, 1);
      }
      expect(e.level, RunEngine.minLevel);
    });
  });

  group('challenge codes', () {
    test('round-trip', () {
      final r = Rng(11);
      for (var i = 0; i < 5000; i++) {
        final c = Challenge(
          game: r.chance(.1) ? null : r.pick(GameId.values),
          seed: r.below(1 << 20),
          score: r.range(0, 1000),
        );
        final code = ChallengeCode.encode(c);
        expect(code, matches(RegExp(r'^[0-9A-Z]{4}-[0-9A-Z]{4}$')));
        final d = ChallengeCode.decode(code.toLowerCase().replaceAll('-', ' '))!;
        expect((d.game, d.seed, d.score), (c.game, c.seed, c.score));
      }
    });
    test('most typos are rejected', () {
      final r = Rng(12);
      var accepted = 0;
      for (var i = 0; i < 4000; i++) {
        final code = ChallengeCode.encode(
          Challenge(game: GameId.pattern, seed: r.below(1 << 20), score: 500),
        );
        final at = r.pick([0, 1, 2, 3, 5, 6, 7, 8]);
        final ch = r.pick('0123456789ABCDEFGHJKMNPQRSTVWXYZ'.split('').where((c) => c != code[at]).toList());
        if (ChallengeCode.decode(code.replaceRange(at, at + 1, ch)) != null) accepted++;
      }
      expect(accepted / 4000, lessThan(.06));
    });
    test('garbage and links', () {
      for (final s in ['', 'ABCD', 'UUUU-UUUU', '!!!!-????', 'A' * 300]) {
        expect(ChallengeCode.decode(s), isNull);
      }
      final code = ChallengeCode.encode(const Challenge(game: null, seed: 77, score: 847));
      expect(ChallengeCode.fromUri(Uri.parse('https://x.example/c/$code'))!.score, 847);
      expect(ChallengeCode.fromUri(Uri.parse('snapwit://c/$code'))!.seed, 77);
      expect(ChallengeCode.fromUri(Uri.parse('https://x.example/privacy')), isNull);
    });
  });

  test('daily changes every day, is stable within it, and covers all games', () {
    final d = DateTime(2027, 3, 28); // DST change in Europe
    expect(dailySeed(DateTime(2027, 3, 28, 0, 1)), dailySeed(DateTime(2027, 3, 28, 23, 59)));
    expect(dailySeed(d), isNot(dailySeed(d, bonus: true)));
    final seen = <GameId>{};
    var repeats = 0;
    for (var i = 0; i < 120; i++) {
      final g = mixGames(dailySeed(DateTime(2027, 1, 1 + i)));
      expect(g.map((x) => kGames[x]!.skill).toSet().length, 3);
      if (g.toSet().containsAll(mixGames(dailySeed(DateTime(2027, 1, 2 + i))))) repeats++;
      seen.addAll(g);
    }
    expect(seen.length, 15);
    expect(repeats, lessThan(3));
  });
}

String describe(Object o) => switch (o) {
  ReactionRound d => '${d.goAt} ${d.decoys}',
  GridRound d => '${d.size} ${d.lit}',
  DigitsRound d => d.digits,
  InkRound d => '${d.ring} ${d.core} ${d.askRing} ${d.options}',
  PatternRound d => '${d.shown} ${d.options}',
  MathRound d => '${d.a}${d.op}${d.b}=${d.c} ${d.options}',
  DiffRound d => '${d.changed} ${d.left.map((g) => '${g.x} ${g.y} ${g.glyph}')}',
  SequenceRound d => '${d.steps}',
  PeripheralRound d => '${d.target} ${d.delayMs} ${d.decoys}',
  TrackingRound d => '${d.start} ${d.angle}',
  OddRound d => '${d.common} ${d.odd} ${d.index}',
  RingRound d => '${d.travelMs} ${d.targetRadius}',
  ArrowRound d => '${d.shown} ${d.reversed}',
  WalkRound d => '${d.start} ${d.moves}',
  RhythmRound d => '${d.pattern}',
  _ => throw ArgumentError(math.e),
};
