/// Pure round generators and scoring rules for every mini-game.
///
/// No Flutter imports: everything here is unit-tested directly and must stay
/// deterministic for a given [Rng]. `level` runs from 1 to about 14.
library;

import 'dart:math' as math;

import '../core/rng.dart';

const kPaletteSize = 6;

/// Shapes the glyph painter can draw. The first five look different in all
/// eight 45-degree rotations.
enum Shape { arrow, hook, half, quarter, flag, square, circle, triangle, cross, ring }

const kDirectional = [Shape.arrow, Shape.hook, Shape.half, Shape.quarter, Shape.flag];

class GlyphSpec {
  const GlyphSpec(this.shape, {this.rot = 0, this.color = 0, this.filled = true, this.count = 1});
  final Shape shape;

  /// 45-degree steps.
  final int rot;
  final int color;
  final bool filled;
  final int count;

  GlyphSpec copy({Shape? shape, int? rot, int? color, bool? filled, int? count}) => GlyphSpec(
    shape ?? this.shape,
    rot: (rot ?? this.rot) & 7,
    color: color ?? this.color,
    filled: filled ?? this.filled,
    count: count ?? this.count,
  );

  /// Rotation that is visible to a human, given the symmetry of the shape.
  int get visibleRot => switch (shape) {
    Shape.circle || Shape.ring => 0,
    Shape.square || Shape.cross => rot % 2,
    _ => rot,
  };

  @override
  bool operator ==(Object other) =>
      other is GlyphSpec &&
      other.shape == shape &&
      other.visibleRot == visibleRot &&
      other.color == color &&
      other.filled == filled &&
      other.count == count;
  @override
  int get hashCode => Object.hash(shape, visibleRot, color, filled, count);
  @override
  String toString() => '$shape r$rot c$color ${filled ? 'F' : 'O'} x$count';
}

int _lerpInt(double level, int a, int b, [double maxLevel = 10]) =>
    (a + (b - a) * ((level - 1) / (maxLevel - 1)).clamp(0, 1)).round();
double _lerp(double level, double a, double b, [double maxLevel = 10]) =>
    a + (b - a) * ((level - 1) / (maxLevel - 1)).clamp(0, 1);

// 1 ------------------------------------------------------------- Reaction speed
class ReactionRound {
  const ReactionRound(this.goAt, this.decoys);
  final int goAt;

  /// Moments (ms) at which the halves twitch without aligning.
  final List<int> decoys;

  static const decoyLength = 260;
  static const falseStartMs = 100;
  static const timeoutMs = 1500;

  static ReactionRound generate(Rng r, double level) {
    final go = r.range(1300, 3600);
    final n = level < 3 ? 0 : (level < 6 ? r.below(2) : r.range(1, 2));
    final decoys = <int>[];
    for (var i = 0; i < n; i++) {
      final at = r.range(500, go - 500);
      if (decoys.every((d) => (d - at).abs() > 450)) decoys.add(at);
    }
    return ReactionRound(go, decoys..sort());
  }

  /// 190 ms or faster is perfect, 620 ms or slower is worth nothing. Taps
  /// under 100 ms are anticipation rather than reaction, so they score zero.
  static double quality(int ms) => ms < falseStartMs ? 0 : ((620 - ms) / 430).clamp(0, 1).toDouble();
}

// 2 ------------------------------------------------------------- Visual memory
class GridRound {
  const GridRound(this.size, this.lit, this.showMs);
  final int size;
  final Set<int> lit;
  final int showMs;
  static const maxMistakes = 2;

  static GridRound generate(Rng r, double level) {
    final size = level < 3 ? 3 : (level < 7 ? 4 : (level < 11 ? 5 : 6));
    final n = _lerpInt(level, 3, 9);
    return GridRound(size, r.sample(List.generate(size * size, (i) => i), n).toSet(), 750 + n * 90);
  }

  static double quality(int found, int total, int mistakes) =>
      mistakes == 0 && found == total ? 1 : (found == total ? .6 : .5 * found / total);
}

// 3 ------------------------------------------------------------- Number memory
class DigitsRound {
  const DigitsRound(this.digits, this.showMs);
  final String digits;
  final int showMs;

  static DigitsRound generate(Rng r, double level) {
    final n = _lerpInt(level, 4, 9);
    final b = StringBuffer();
    var prev = -1;
    for (var i = 0; i < n; i++) {
      var d = r.below(10);
      if (d == prev) d = (d + 1 + r.below(9)) % 10;
      b.write(d);
      prev = d;
    }
    return DigitsRound(b.toString(), 600 + n * 260);
  }

  double quality(String answer) {
    if (answer == digits) return 1;
    var ok = 0;
    for (var i = 0; i < digits.length && i < answer.length; i++) {
      if (digits[i] == answer[i]) ok++;
    }
    return .5 * ok / digits.length;
  }
}

// 4 ----------------------------------------------------------- Color confusion
class InkRound {
  const InkRound(this.ring, this.core, this.askRing, this.options);
  final int ring, core;
  final bool askRing;
  final List<int> options;
  int get answer => askRing ? ring : core;

  static InkRound generate(Rng r, double level) {
    final n = level < 4 ? 4 : (level < 8 ? 5 : 6);
    final colors = r.sample(List.generate(kPaletteSize, (i) => i), n);
    final two = r.sample(colors, 2);
    return InkRound(two[0], two[1], r.chance(.5), r.shuffled(colors));
  }
}

// 5 ----------------------------------------------------------- Pattern
class PatternRound {
  const PatternRound(this.shown, this.options, this.answer);
  final List<GlyphSpec> shown;
  final List<GlyphSpec> options;
  final int answer;

  static PatternRound generate(Rng r, double level) {
    final rules = level < 3 ? 1 : (level < 7 ? 2 : 3);
    final kinds = r.sample([0, 1, 2, 3, 4], rules);
    final step = r.pick(level < 5 ? [2, 6] : [1, 2, 3, 5, 6, 7]);
    final cycle = r.sample(kDirectional, level < 4 ? 2 : 3);
    final colors = r.sample(List.generate(kPaletteSize, (i) => i), level < 5 ? 2 : 3);
    final countUp = r.chance(.5);
    final base = GlyphSpec(cycle[0], rot: r.below(4) * 2, color: colors[0]);

    GlyphSpec at(int i) {
      var g = base;
      if (kinds.contains(0)) g = g.copy(rot: base.rot + step * i);
      if (kinds.contains(1)) g = g.copy(shape: cycle[i % cycle.length]);
      if (kinds.contains(2)) g = g.copy(color: colors[i % colors.length]);
      if (kinds.contains(3)) g = g.copy(count: countUp ? 1 + i % 3 : 3 - i % 3);
      if (kinds.contains(4)) g = g.copy(filled: i.isEven);
      return g;
    }

    const n = 5; // enough to see a period-3 cycle and its repetition
    final right = at(n);
    final options = <GlyphSpec>[right];
    // Prefer near misses on the attributes that matter in this round.
    while (options.length < 4) {
      final k = r.chance(.75) ? r.pick(kinds) : r.below(5);
      final from = r.pick(options);
      final w = switch (k) {
        0 => from.copy(rot: from.rot + r.pick([1, 2, 4, 6, 7])),
        1 => from.copy(shape: r.pick(cycle)),
        2 => from.copy(color: r.pick(colors)),
        3 => from.copy(count: r.range(1, 3)),
        _ => from.copy(filled: !from.filled),
      };
      if (!options.contains(w)) options.add(w);
    }
    final mixed = r.shuffled(options);
    return PatternRound([for (var i = 0; i < n; i++) at(i)], mixed, mixed.indexOf(right));
  }
}

// 6 ----------------------------------------------------------- Fast math
class MathRound {
  const MathRound(this.a, this.op, this.b, this.c, this.blank, this.options, this.answer);
  final int a, b, c;
  final String op;

  /// 0, 1 or 2: which of a, b, c is hidden.
  final int blank;
  final List<int> options;
  final int answer;

  static MathRound generate(Rng r, double level) {
    final ops = level < 3 ? '+-' : (level < 6 ? '+-×' : '+-×÷');
    final op = ops[r.below(ops.length)];
    int a, b, c;
    switch (op) {
      case '+':
        final hi = _lerpInt(level, 9, 75);
        a = r.range(2, hi);
        b = r.range(2, hi);
        c = a + b;
      case '-':
        final hi = _lerpInt(level, 9, 60);
        b = r.range(2, hi);
        c = r.range(1, hi);
        a = b + c;
      case '×':
        a = r.range(2, _lerpInt(level, 5, 15));
        b = r.range(2, 9);
        c = a * b;
      default:
        b = r.range(2, 9);
        c = r.range(2, _lerpInt(level, 5, 15));
        a = b * c;
    }
    final blank = level < 4 ? 2 : r.below(3);
    final right = [a, b, c][blank];
    final opts = <int>{right};
    final near = [1, -1, 2, -2, 10, -10, 3, -3];
    while (opts.length < 4) {
      final v = right + r.pick<int>(near);
      if (v > 0) opts.add(v);
    }
    final mixed = r.shuffled(opts);
    return MathRound(a, op, b, c, blank, mixed, mixed.indexOf(right));
  }

  bool check(int v) {
    final x = blank == 0 ? v : a, y = blank == 1 ? v : b, z = blank == 2 ? v : c;
    return switch (op) {
      '+' => x + y == z,
      '-' => x - y == z,
      '×' => x * y == z,
      _ => y != 0 && x == y * z,
    };
  }
}

// 7 ----------------------------------------------------------- Find the difference
class PlacedGlyph {
  const PlacedGlyph(this.x, this.y, this.scale, this.glyph);

  /// Centre in 0-1 panel coordinates; [scale] is relative to a grid cell.
  final double x, y, scale;
  final GlyphSpec glyph;
}

class DiffRound {
  const DiffRound(this.cols, this.rows, this.left, this.right, this.changed);
  final int cols, rows;
  final List<PlacedGlyph> left, right;
  final int changed;

  static DiffRound generate(Rng r, double level) {
    final cols = level < 5 ? 4 : 5, rows = level < 3 ? 2 : (level < 9 ? 3 : 4);
    final n = math.min<int>(cols * rows, _lerpInt(level, 6, 17));
    final cells = r.sample(List.generate(cols * rows, (i) => i), n);
    PlacedGlyph place(int cell) => PlacedGlyph(
      // 4% margin on every side, so nothing touches the panel's edge.
      .04 + .92 * (cell % cols + .5 + r.between(-.1, .1)) / cols,
      .04 + .92 * (cell ~/ cols + .5 + r.between(-.1, .1)) / rows,
      r.between(.58, .7),
      GlyphSpec(r.pick(kDirectional), rot: r.below(8), color: r.below(kPaletteSize), filled: r.chance(.7)),
    );
    final left = cells.map(place).toList();
    final i = r.below(n);
    final o = left[i], g = o.glyph;
    final kind = level < 4 ? r.below(3) : r.below(4);
    final changed = switch (kind) {
      0 => g.copy(shape: r.pick(kDirectional.where((s) => s != g.shape).toList())),
      1 => g.copy(filled: !g.filled),
      2 => g.copy(rot: g.rot + r.pick([3, 4, 5])),
      _ => g.copy(rot: g.rot + r.pick([2, 6])),
    };
    final right = [...left]..[i] = PlacedGlyph(o.x, o.y, o.scale, changed);
    return DiffRound(cols, rows, left, right, i);
  }

  /// Item closest to a tap; [aspect] is panel width / height.
  int nearest(double x, double y, double aspect) {
    var best = 0;
    var bd = double.infinity;
    for (var i = 0; i < left.length; i++) {
      final dx = (left[i].x - x) * aspect, dy = left[i].y - y;
      final d = dx * dx + dy * dy;
      if (d < bd) {
        bd = d;
        best = i;
      }
    }
    return best;
  }
}

// 8 ----------------------------------------------------------- Sequence recall
class SequenceRound {
  const SequenceRound(this.pads, this.steps, this.stepMs);
  final int pads;
  final List<int> steps;
  final int stepMs;

  static SequenceRound generate(Rng r, double level) {
    final pads = level < 5 ? 6 : 9;
    final n = _lerpInt(level, 3, 9);
    final s = <int>[];
    while (s.length < n) {
      final p = r.below(pads);
      if (s.isEmpty || s.last != p) s.add(p);
    }
    return SequenceRound(pads, s, _lerpInt(level, 520, 300));
  }

  double quality(int done) => done >= steps.length ? 1 : .55 * done / steps.length;
}

// 9 ----------------------------------------------------------- Peripheral vision
class PeripheralRound {
  const PeripheralRound(this.spots, this.target, this.delayMs, this.flashMs, this.decoys);
  final int spots, target, delayMs, flashMs;

  /// Spots showing a hollow shape at the same time as the solid target.
  final List<int> decoys;

  static PeripheralRound generate(Rng r, double level) {
    final spots = level < 5 ? 8 : 12;
    final t = r.below(spots);
    final others = [
      for (var i = 0; i < spots; i++)
        if (i != t) i,
    ];
    return PeripheralRound(
      spots,
      t,
      r.range(700, 1700),
      _lerpInt(level, 200, 70),
      r.sample(others, _lerpInt(level, 0, 5)),
    );
  }

  double quality(int pick) {
    final d = (pick - target).abs();
    final gap = math.min(d, spots - d);
    return gap == 0 ? 1 : (gap == 1 ? .35 : 0);
  }
}

// 10 ---------------------------------------------------------- Target tracking
class TrackingRound {
  const TrackingRound(this.balls, this.targets, this.speed, this.moveMs, this.start, this.angle);
  final int balls, targets;

  /// Arena widths per second.
  final double speed;
  final int moveMs;
  final List<(double, double)> start;
  final List<double> angle;
  static const radius = .055;

  static TrackingRound generate(Rng r, double level) {
    final targets = level < 3 ? 2 : (level < 8 ? 3 : 4);
    final balls = targets + _lerpInt(level, 3, 6);
    final cells = r.sample(List.generate(16, (i) => i), balls);
    return TrackingRound(
      balls,
      targets,
      _lerp(level, .22, .5),
      _lerpInt(level, 3500, 5500),
      [
        for (final c in cells)
          ((c % 4 + .5) / 4 + r.between(-.05, .05), (c ~/ 4 + .5) / 4 + r.between(-.05, .05)),
      ],
      [for (var i = 0; i < balls; i++) r.between(0, 2 * math.pi)],
    );
  }

  /// Position after [ms]; walls reflect. Closed form, so frame rate is irrelevant.
  (double, double) at(int i, int ms) {
    double fold(double v) {
      const lo = radius, span = 1 - 2 * radius;
      var t = (v - lo) % (2 * span);
      if (t < 0) t += 2 * span;
      return lo + (t <= span ? t : 2 * span - t);
    }

    final d = speed * math.min(ms, moveMs) / 1000;
    final (x, y) = start[i];
    return (fold(x + math.cos(angle[i]) * d), fold(y + math.sin(angle[i]) * d));
  }

  double quality(Iterable<int> picks) {
    final hit = picks.where((p) => p < targets).length;
    return hit == targets ? 1 : .55 * hit / targets;
  }
}

// 11 ---------------------------------------------------------- Odd one out
class OddRound {
  const OddRound(this.size, this.common, this.odd, this.index);
  final int size;
  final GlyphSpec common, odd;
  final int index;

  static OddRound generate(Rng r, double level) {
    final size = level < 3 ? 3 : (level < 6 ? 4 : (level < 10 ? 5 : 6));
    final g = GlyphSpec(
      r.pick(kDirectional),
      rot: r.below(8),
      color: r.below(kPaletteSize),
      filled: r.chance(.7),
    );
    final kind = level < 3 ? r.below(3) : (level < 7 ? r.range(1, 3) : r.range(2, 3));
    final odd = switch (kind) {
      0 => g.copy(shape: r.pick(kDirectional.where((s) => s != g.shape).toList())),
      1 => g.copy(filled: !g.filled),
      2 => g.copy(rot: g.rot + r.pick([2, 4, 6])),
      _ => g.copy(rot: g.rot + r.pick(level < 5 ? [3, 5] : [1, 7])),
    };
    return OddRound(size, g, odd, r.below(size * size));
  }
}

// 12 ---------------------------------------------------------- Precision tap
class RingRound {
  const RingRound(this.travelMs, this.targetRadius, this.accelerating, this.hideAfter);

  /// Time for the ring to shrink from 1 to 0.
  final int travelMs;
  final double targetRadius;
  final bool accelerating;

  /// Fraction of the way to the target after which the ring disappears; 1 = never.
  final double hideAfter;

  static RingRound generate(Rng r, double level) => RingRound(
    _lerpInt(level, 2400, 1250) + r.range(-120, 120),
    r.between(.28, .55),
    level >= 5 && r.chance(.6),
    level < 7 ? 1 : r.between(.6, .8),
  );

  double radiusAt(int ms) {
    final t = (ms / travelMs).clamp(0.0, 1.0);
    return 1 - (accelerating ? t * t : t);
  }

  int get hitMs => (travelMs * (accelerating ? math.sqrt(1 - targetRadius) : 1 - targetRadius)).round();

  static const perfectMs = 16;
  static double quality(int errorMs) {
    final e = errorMs.abs();
    return e <= perfectMs ? 1 : (1 - (e - perfectMs) / 170).clamp(0, 1).toDouble();
  }
}

// 13 ---------------------------------------------------------- Reverse controls
/// Directions: 0 up, 1 right, 2 down, 3 left.
class ArrowRound {
  const ArrowRound(this.shown, this.reversed);
  final int shown;
  final bool reversed;
  int get answer => reversed ? (shown + 2) % 4 : shown;

  static ArrowRound generate(Rng r, double level) => ArrowRound(r.below(4), r.chance(level < 2 ? .35 : .5));
}

// 14 ---------------------------------------------------------- Spatial memory
class WalkRound {
  const WalkRound(this.size, this.start, this.moves, this.stepMs, this.hideStart);
  final int size, start, stepMs;
  final List<int> moves;
  final bool hideStart;

  static int apply(int cell, int dir, int size) {
    final x = cell % size + const [0, 1, 0, -1][dir], y = cell ~/ size + const [-1, 0, 1, 0][dir];
    return x < 0 || y < 0 || x >= size || y >= size ? -1 : y * size + x;
  }

  int get end => moves.fold(start, (c, m) => apply(c, m, size));

  static WalkRound generate(Rng r, double level) {
    final size = level < 4 ? 4 : (level < 9 ? 5 : 6);
    final n = _lerpInt(level, 3, 8);
    while (true) {
      final start = r.below(size * size);
      var cell = start;
      final moves = <int>[];
      while (moves.length < n) {
        final d = r.below(4);
        // No immediate back-tracking: it cancels out and reads as a glitch.
        if (moves.isNotEmpty && (d + 2) % 4 == moves.last) continue;
        final to = apply(cell, d, size);
        if (to < 0) continue;
        moves.add(d);
        cell = to;
      }
      if (cell != start) return WalkRound(size, start, moves, _lerpInt(level, 750, 420), level >= 6);
    }
  }

  double quality(int pick) {
    final e = end;
    final d = (pick % size - e % size).abs() + (pick ~/ size - e ~/ size).abs();
    return d == 0 ? 1 : (d == 1 ? .3 : 0);
  }
}

// 15 ---------------------------------------------------------- Rhythm
class RhythmRound {
  const RhythmRound(this.pattern, this.listen, this.taps);

  /// Repeating intervals in ms.
  final List<int> pattern;

  /// Beats played before the player takes over, and taps required afterwards.
  final int listen, taps;

  static RhythmRound generate(Rng r, double level) {
    final beat = _lerpInt(level, 650, 480) + r.range(-40, 40);
    final pattern = level < 4
        ? [beat]
        : r.pick([
            [beat, beat ~/ 2, beat ~/ 2],
            [beat, beat ~/ 2],
            if (level >= 7) [beat ~/ 2, beat ~/ 2, beat, beat],
          ]);
    final listen = pattern.length == 1 ? 4 : pattern.length * 2 + 1;
    return RhythmRound(pattern, listen, pattern.length == 1 ? 7 : pattern.length * 2 + 1);
  }

  /// Start times of the listening beats.
  List<int> get beats {
    final out = [0];
    for (var i = 0; i < listen - 1; i++) {
      out.add(out.last + pattern[i % pattern.length]);
    }
    return out;
  }

  int get listenMs => beats.last + pattern[(listen - 1) % pattern.length];

  /// Only gaps between taps count, so constant touch or audio latency cancels.
  double quality(List<int> tapTimes) {
    if (tapTimes.length < taps) return 0;
    var err = 0.0;
    for (var i = 1; i < taps; i++) {
      final want = pattern[(i - 1) % pattern.length];
      err += ((tapTimes[i] - tapTimes[i - 1]) - want).abs() / want;
    }
    final mean = err / (taps - 1);
    return mean <= .03 ? 1 : (1 - (mean - .03) / .3).clamp(0, 1).toDouble();
  }
}
