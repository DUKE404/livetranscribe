import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../games/catalog.dart';
import '../../games/logic.dart';
import '../theme.dart';

/// The brand mark: a disc cut in two halves that slide apart. [align] is
/// 0 (fully apart) to 1 (snapped into a whole circle), so the same shape
/// doubles as a score gauge everywhere in the app.
class Halves extends StatelessWidget {
  const Halves({super.key, required this.size, this.align = .45, this.top, this.bottom});
  final double size, align;
  final Color? top, bottom;

  @override
  Widget build(BuildContext context) {
    final s = Sw.of(context);
    return CustomPaint(
      size: Size(size * 1.5, size),
      painter: HalvesPainter(align, top ?? s.accent, bottom ?? s.ink),
    );
  }
}

class HalvesPainter extends CustomPainter {
  const HalvesPainter(this.align, this.top, this.bottom);
  final double align;
  final Color top, bottom;

  @override
  void paint(Canvas c, Size z) =>
      paintHalves(c, z.center(Offset.zero), math.min(z.height / 2, z.width / 3), align, top, bottom);

  @override
  bool shouldRepaint(HalvesPainter o) => o.align != align || o.top != top || o.bottom != bottom;
}

void paintHalves(Canvas c, Offset m, double r, double align, Color top, Color bottom, {double maxShift = 1}) {
  final a = align.clamp(0.0, 1.0);
  final dx = r * .5 * maxShift * (1 - a);
  final gap = r * .035 * (1 - a) + .5;
  c.drawArc(
    Rect.fromCircle(center: m + Offset(-dx, -gap), radius: r),
    math.pi,
    math.pi,
    true,
    Paint()..color = top,
  );
  c.drawArc(
    Rect.fromCircle(center: m + Offset(dx, gap), radius: r),
    0,
    math.pi,
    true,
    Paint()..color = bottom,
  );
}

/// Draws one [GlyphSpec] centered on [m]; [r] is its half-size.
void paintGlyph(
  Canvas c,
  Offset m,
  double r,
  GlyphSpec g,
  Color color, {
  bool symbol = false,
  Color? symbolColor,
}) {
  final n = g.count;
  if (n > 1) {
    final rr = r * (n == 2 ? .54 : .46);
    final spots = n == 2
        ? const [Offset(-.5, 0), Offset(.5, 0)]
        : const [Offset(0, -.5), Offset(-.54, .46), Offset(.54, .46)];
    for (final o in spots) {
      _shape(c, m + o * r, rr, g, color);
    }
  } else {
    _shape(c, m, r, g, color);
  }
  if (symbol) {
    paintSymbol(c, m + Offset(r * .82, r * .82), math.max(5, r * .3), g.color, symbolColor ?? color);
  }
}

void _shape(Canvas c, Offset m, double r, GlyphSpec g, Color color) {
  final p = Path();
  switch (g.shape) {
    case Shape.arrow:
      p
        ..moveTo(0, -.95)
        ..lineTo(.8, -.05)
        ..lineTo(.32, -.05)
        ..lineTo(.32, .9)
        ..lineTo(-.32, .9)
        ..lineTo(-.32, -.05)
        ..lineTo(-.8, -.05)
        ..close();
    case Shape.hook:
      p
        ..moveTo(-.75, -.85)
        ..lineTo(-.15, -.85)
        ..lineTo(-.15, .25)
        ..lineTo(.8, .25)
        ..lineTo(.8, .85)
        ..lineTo(-.75, .85)
        ..close();
    case Shape.half:
      p
        ..addArc(Rect.fromCircle(center: const Offset(0, .42), radius: .95), math.pi, math.pi)
        ..close();
    case Shape.quarter:
      p
        ..moveTo(-.7, .7)
        ..lineTo(-.7, -.8)
        ..arcToPoint(const Offset(.8, .7), radius: const Radius.circular(1.5))
        ..close();
    case Shape.flag:
      p
        ..moveTo(-.6, -.9)
        ..lineTo(.85, -.35)
        ..lineTo(-.18, .15)
        ..lineTo(-.18, .9)
        ..lineTo(-.6, .9)
        ..close();
    case Shape.square:
      p.addRect(Rect.fromCircle(center: Offset.zero, radius: .72));
    case Shape.circle:
      p.addOval(Rect.fromCircle(center: Offset.zero, radius: .85));
    case Shape.triangle:
      p
        ..moveTo(0, -.85)
        ..lineTo(.85, .7)
        ..lineTo(-.85, .7)
        ..close();
    case Shape.cross:
      const a = .28, b = .85;
      p
        ..addRect(const Rect.fromLTRB(-a, -b, a, b))
        ..addRect(const Rect.fromLTRB(-b, -a, b, a));
    case Shape.ring:
      p
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: Offset.zero, radius: .88))
        ..addOval(Rect.fromCircle(center: Offset.zero, radius: .5));
  }
  c
    ..save()
    ..translate(m.dx, m.dy)
    ..rotate(g.rot * math.pi / 4)
    ..scale(r);
  final paint = Paint()
    ..color = color
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = .2
    ..style = g.filled ? PaintingStyle.fill : PaintingStyle.stroke;
  c
    ..drawPath(p, paint)
    ..restore();
}

/// Color-blind helper: a distinct small symbol per game color.
void paintSymbol(Canvas c, Offset m, double r, int color, Color ink) {
  const shapes = [Shape.triangle, Shape.square, Shape.circle, Shape.cross, Shape.ring, Shape.half];
  _shape(c, m, r, GlyphSpec(shapes[color % shapes.length]), ink);
}

class GlyphView extends StatelessWidget {
  const GlyphView(this.glyph, {super.key, required this.size, this.color, this.symbol = false});
  final GlyphSpec glyph;
  final double size;
  final Color? color;
  final bool symbol;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlyphPainter(glyph, color ?? kGameColors[glyph.color], symbol, Sw.of(context).ink),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.g, this.color, this.symbol, this.ink);
  final GlyphSpec g;
  final Color color, ink;
  final bool symbol;
  @override
  void paint(Canvas c, Size z) =>
      paintGlyph(c, z.center(Offset.zero), z.shortestSide * .4, g, color, symbol: symbol, symbolColor: ink);
  @override
  bool shouldRepaint(_GlyphPainter o) => o.g != g || o.color != color || o.symbol != symbol || o.ink != ink;
}

/// Pictogram of a mini-game, drawn from the same primitives as the games.
class GameIcon extends StatelessWidget {
  const GameIcon(this.game, {super.key, this.size = 48, this.color, this.ink = Sw.onAccent});
  final GameId game;
  final double size;
  final Color? color;
  final Color ink;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(game, color ?? kGames[game]!.skill.color, ink),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.g, this.bg, this.ink);
  final GameId g;
  final Color bg, ink;

  @override
  void paint(Canvas c, Size z) {
    final s = z.width;
    c
      ..drawRRect(RRect.fromRectAndRadius(Offset.zero & z, Radius.circular(s * .28)), Paint()..color = bg)
      ..translate(s / 2, s / 2)
      ..scale(s / 48);
    final f = Paint()..color = ink;
    final l = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void cell(double x, double y, double r, bool on) {
      final rr = RRect.fromRectAndRadius(
        Rect.fromCircle(center: Offset(x, y), radius: r),
        const Radius.circular(2),
      );
      c.drawRRect(rr, on ? f : (Paint()..color = ink.withValues(alpha: .25)));
    }

    switch (g) {
      case GameId.reaction:
        c.drawPath(
          Path()
            ..moveTo(3, -14)
            ..lineTo(-9, 3)
            ..lineTo(-1, 3)
            ..lineTo(-3, 14)
            ..lineTo(9, -3)
            ..lineTo(1, -3)
            ..close(),
          f,
        );
      case GameId.visualMemory:
        for (var i = 0; i < 9; i++) {
          cell((i % 3 - 1) * 9.5, (i ~/ 3 - 1) * 9.5, 4, const {0, 4, 5, 7}.contains(i));
        }
      case GameId.numberMemory:
        final t = TextPainter(
          text: TextSpan(
            text: '73',
            style: Type.score.copyWith(fontSize: 24, color: ink, letterSpacing: -1),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        t.paint(c, Offset(-t.width / 2, -t.height / 2));
      case GameId.colorConfusion:
        c
          ..drawCircle(Offset.zero, 12, l..strokeWidth = 5)
          ..drawCircle(Offset.zero, 4.5, f);
      case GameId.pattern:
        for (var i = 0; i < 3; i++) {
          _shape(c, Offset(-12 + 12.0 * i, 0), 5.5, GlyphSpec(Shape.half, rot: i * 2), ink);
        }
      case GameId.fastMath:
        c
          ..drawLine(const Offset(-12, 0), const Offset(-2, 0), l)
          ..drawLine(const Offset(-7, -5), const Offset(-7, 5), l)
          ..drawLine(const Offset(4, -4), const Offset(12, -4), l)
          ..drawLine(const Offset(4, 4), const Offset(12, 4), l);
      case GameId.findDiff:
        c
          ..drawCircle(const Offset(-3, -3), 8.5, l)
          ..drawLine(const Offset(4, 4), const Offset(12, 12), l..strokeWidth = 4.5);
      case GameId.sequence:
        for (var i = 0; i < 3; i++) {
          c.drawCircle(Offset(-11 + 11.0 * i, 7 - 7.0 * i), 3 + i * 1.4, f);
        }
      case GameId.peripheral:
        c
          ..drawCircle(Offset.zero, 3, f)
          ..drawArc(Rect.fromCircle(center: Offset.zero, radius: 13), -.4, 1.2, false, l)
          ..drawArc(Rect.fromCircle(center: Offset.zero, radius: 13), 2.7, 1.2, false, l);
      case GameId.tracking:
        c
          ..drawCircle(const Offset(-7, -6), 5, f)
          ..drawCircle(const Offset(8, -3), 4, l..strokeWidth = 2.4)
          ..drawCircle(const Offset(0, 9), 5, f);
      case GameId.oddOneOut:
        for (var i = 0; i < 4; i++) {
          _shape(
            c,
            Offset(i.isEven ? -7 : 7, i < 2 ? -7 : 7),
            5.4,
            GlyphSpec(Shape.quarter, rot: i == 1 ? 4 : 0, filled: i == 1),
            ink,
          );
        }
      case GameId.precisionTap:
        c
          ..drawCircle(Offset.zero, 13, l..strokeWidth = 2)
          ..drawCircle(Offset.zero, 7, l..strokeWidth = 4);
      case GameId.reverse:
        _shape(c, const Offset(-7, 0), 8, const GlyphSpec(Shape.arrow), ink);
        _shape(c, const Offset(7, 0), 8, const GlyphSpec(Shape.arrow, rot: 4, filled: false), ink);
      case GameId.spatial:
        c
          ..drawPath(
            Path()
              ..moveTo(-10, 10)
              ..lineTo(-10, -1)
              ..lineTo(3, -1)
              ..lineTo(3, -10)
              ..lineTo(9, -10),
            l,
          )
          ..drawCircle(const Offset(-10, 10), 4, f);
      case GameId.rhythm:
        for (final (x, h) in const [(-12.0, 6.0), (-4.0, 12.0), (4.0, 6.0), (12.0, 9.0)]) {
          c.drawLine(Offset(x, -h), Offset(x, h), l..strokeWidth = 4);
        }
    }
  }

  @override
  bool shouldRepaint(_IconPainter o) => o.g != g || o.bg != bg || o.ink != ink;
}
