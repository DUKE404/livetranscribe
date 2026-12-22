part of 'round_view.dart';

/// Common look of answer options: right turns green, a wrong pick turns red.
mixin _Options<D> on _RoundState<D> {
  int? picked;
  late final keys = List.generate(6, (_) => GlobalKey());
  int get correctIndex;
  int get optionCount;

  void choose(int i) {
    if (!ready || done) return;
    picked = i;
    finish(i == correctIndex ? 1 : 0);
  }

  @override
  void autoplay() {
    final p = pilot!;
    final i = p.correct ? correctIndex : (correctIndex + 1 + p.rng.below(optionCount - 1)) % optionCount;
    botTapKey(keys[i], () => choose(i));
  }

  Color? edge(int i) => !done
      ? null
      : i == correctIndex
      ? sw.good
      : (i == picked ? sw.bad : null);
}

// ------------------------------------------------------------- Color confusion
class _InkState extends _RoundState<InkRound> with _Options<InkRound> {
  @override
  int get correctIndex => d.options.indexOf(d.answer);
  @override
  int get optionCount => d.options.length;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = env.compact;
      return Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: wide ? 1.9 : 1.15,
                child: CustomPaint(painter: _InkPainter(d, sw, env.symbols), size: Size.infinite),
              ),
            ),
          ),
          SizedBox(height: wide ? 8 : 20),
          SizedBox(
            height: math.min(box.maxHeight * (wide ? .4 : .32), 132),
            child: Row(
              children: [
                for (var i = 0; i < d.options.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: _Tile(
                        key: keys[i],
                        color: gameColor(d.options[i]),
                        border: edge(i) == null ? null : sw.ink,
                        onTap: () => choose(i),
                        child: env.symbols
                            ? CustomPaint(size: const Size.square(26), painter: _SymbolPainter(d.options[i]))
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _SymbolPainter extends CustomPainter {
  const _SymbolPainter(this.i);
  final int i;
  @override
  void paint(Canvas c, Size z) => paintSymbol(c, z.center(Offset.zero), z.width / 2, i, Sw.onAccent);
  @override
  bool shouldRepaint(_SymbolPainter o) => o.i != i;
}

/// A disc inside a ring, plus a cue pointing at the part being asked about.
class _InkPainter extends CustomPainter {
  const _InkPainter(this.d, this.s, this.symbols);
  final InkRound d;
  final Sw s;
  final bool symbols;

  @override
  void paint(Canvas c, Size z) {
    final m = Offset(z.width / 2, z.height * .54), r = z.height * .4;
    c
      ..drawCircle(
        m,
        r * .8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .4
          ..color = kGameColors[d.ring],
      )
      ..drawCircle(m, r * .46, Paint()..color = kGameColors[d.core]);
    if (symbols) {
      paintSymbol(c, m, r * .2, d.core, Sw.onAccent);
      paintSymbol(c, m + Offset(-r * .8, 0), r * .13, d.ring, Sw.onAccent);
    }
    // Cue: a pin whose tip sits on the ring or reaches into the core.
    final tip = m + Offset(r * .02, d.askRing ? -r * .82 : -r * .1);
    final head = Offset(m.dx, math.max(z.height * .07, m.dy - r * 1.3));
    c
      ..drawLine(
        head,
        tip,
        Paint()
          ..color = s.dark ? Colors.white : Sw.onAccent
          ..strokeWidth = r * .075
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(tip, r * .11, Paint()..color = Colors.white)
      ..drawCircle(tip, r * .07, Paint()..color = Sw.onAccent);
  }

  @override
  bool shouldRepaint(_InkPainter o) => o.d != d || o.s != s;
}

// ------------------------------------------------------------- Pattern
class _PatternState extends _RoundState<PatternRound> with _Options<PatternRound> {
  @override
  int get correctIndex => d.answer;
  @override
  int get optionCount => 4;

  @override
  Widget build(BuildContext context) {
    Widget glyph(GlyphSpec g) => Padding(
      padding: const EdgeInsets.all(3),
      child: LayoutBuilder(
        builder: (_, b) => GlyphView(g, size: math.min(b.maxWidth, b.maxHeight), symbol: env.symbols),
      ),
    );
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: Center(
            child: Row(
              children: [
                for (final g in d.shown) Expanded(child: AspectRatio(aspectRatio: 1, child: glyph(g))),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: done ? sw.good : sw.muted, width: 2.5),
                      ),
                      child: done
                          ? glyph(d.options[d.answer])
                          : Center(
                              child: Text('?', style: Type.title.copyWith(color: sw.ink)),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: env.compact ? 4 : 6,
          child: env.compact
              ? Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(4), child: _option(i, glyph)),
                      ),
                  ],
                )
              : _Board(size: 2, tile: (i) => _option(i, glyph)),
        ),
      ],
    );
  }

  Widget _option(int i, Widget Function(GlyphSpec) glyph) => _Tile(
    key: keys[i],
    color: sw.surface,
    border: edge(i),
    onTap: () => choose(i),
    child: glyph(d.options[i]),
  );
}

// ------------------------------------------------------------- Fast math
class _MathState extends _RoundState<MathRound> with _Options<MathRound> {
  @override
  int get correctIndex => d.answer;
  @override
  int get optionCount => 4;

  @override
  Widget build(BuildContext context) {
    final parts = ['${d.a}', d.op == '-' ? '−' : d.op, '${d.b}', '=', '${d.c}'];
    final hidden = const [0, 2, 4][d.blank];
    final style = Type.score.copyWith(fontSize: 46, letterSpacing: -1, color: sw.ink);
    final opts = [
      for (var i = 0; i < 4; i++)
        _Tile(
          key: keys[i],
          color: sw.surface,
          border: edge(i),
          onTap: () => choose(i),
          child: Text(
            '${d.options[i]}',
            textScaler: TextScaler.noScaling,
            style: Type.display.copyWith(color: sw.ink),
          ),
        ),
    ];
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: Center(
            child: FittedBox(
              child: Row(
                children: [
                  for (var i = 0; i < parts.length; i++)
                    if (i == hidden)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: done ? sw.good : sw.raised,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          done ? parts[i] : '?',
                          textScaler: TextScaler.noScaling,
                          style: style.copyWith(color: done ? Sw.onAccent : sw.muted),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(parts[i], textScaler: TextScaler.noScaling, style: style),
                      ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: env.compact ? 4 : 5,
          child: env.compact
              ? Row(
                  children: [
                    for (final o in opts)
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(4), child: o),
                      ),
                  ],
                )
              : Column(
                  children: [
                    for (var y = 0; y < 2; y++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var x = 0; x < 2; x++)
                              Expanded(
                                child: Padding(padding: const EdgeInsets.all(5), child: opts[y * 2 + x]),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Odd one out
class _OddState extends _RoundState<OddRound> {
  int? picked;
  late final cells = List.generate(d.size * d.size, (_) => GlobalKey());

  void choose(int i) {
    if (!ready || done) return;
    picked = i;
    finish(i == d.index ? 1 : 0);
  }

  @override
  void autoplay() {
    final p = pilot!;
    final i = p.correct ? d.index : (d.index + 1 + p.rng.below(cells.length - 1)) % cells.length;
    botTapKey(cells[i], () => choose(i));
  }

  @override
  Widget build(BuildContext context) => _Board(
    size: d.size,
    tile: (i) => _Tile(
      key: cells[i],
      radius: 12,
      color: sw.surface,
      border: !done
          ? null
          : i == d.index
          ? sw.good
          : (i == picked ? sw.bad : null),
      onTap: () => choose(i),
      child: LayoutBuilder(
        builder: (_, b) => GlyphView(i == d.index ? d.odd : d.common, size: b.biggest.shortestSide * .95),
      ),
    ),
  );
}

// ------------------------------------------------------------- Find the difference
class _DiffState extends _RoundState<DiffRound> {
  int? picked;
  final panels = [GlobalKey(), GlobalKey()];

  void tap(int i) {
    if (!ready || done) return;
    picked = i;
    finish(i == d.changed ? 1 : 0);
  }

  @override
  void autoplay() {
    final p = pilot!;
    final i = p.correct ? d.changed : (d.changed + 1) % d.left.length;
    final box = panels[1].currentContext!.findRenderObject()! as RenderBox;
    final at = Offset(d.right[i].x * box.size.width, d.right[i].y * box.size.height);
    p.show?.call(box.localToGlobal(at));
    after(90, () => tap(i));
  }

  Widget _panel(int side) => Expanded(
    child: LayoutBuilder(
      builder: (_, b) => Listener(
        key: panels[side],
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => tap(
          d.nearest(
            e.localPosition.dx / b.maxWidth,
            e.localPosition.dy / b.maxHeight,
            b.maxWidth / b.maxHeight,
          ),
        ),
        child: CustomPaint(
          size: Size.infinite,
          painter: _DiffPainter(d, side == 0 ? d.left : d.right, sw, done, picked),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) => Flex(
      direction: b.maxWidth > b.maxHeight ? Axis.horizontal : Axis.vertical,
      children: [_panel(0), const SizedBox.square(dimension: 12), _panel(1)],
    ),
  );
}

class _DiffPainter extends CustomPainter {
  const _DiffPainter(this.d, this.items, this.s, this.done, this.picked);
  final DiffRound d;
  final List<PlacedGlyph> items;
  final Sw s;
  final bool done;
  final int? picked;

  @override
  void paint(Canvas c, Size z) {
    c.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & z, const Radius.circular(Sw.r)),
      Paint()..color = s.surface,
    );
    final cell = math.min(z.width / d.cols, z.height / d.rows);
    for (var i = 0; i < items.length; i++) {
      final p = items[i], m = Offset(p.x * z.width, p.y * z.height), r = cell * p.scale * .5;
      paintGlyph(c, m, r, p.glyph, kGameColors[p.glyph.color]);
      if (done && (i == d.changed || i == picked)) {
        c.drawCircle(
          m,
          r * 1.45,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = i == d.changed ? s.good : s.bad,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DiffPainter o) => o.done != done || o.items != items || o.s != s;
}

// ------------------------------------------------------------- Reverse controls
class _ArrowState extends _RoundState<ArrowRound> {
  Offset _drag = Offset.zero;
  int? given;

  void answer(int dir) {
    if (!ready || done) return;
    given = dir;
    finish(dir == d.answer ? 1 : 0);
  }

  static int _dir(Offset o) => o.dx.abs() > o.dy.abs() ? (o.dx > 0 ? 1 : 3) : (o.dy > 0 ? 2 : 0);

  @override
  void autoplay() {
    final p = pilot!;
    final dir = p.correct ? d.answer : (d.answer + 1 + p.rng.below(3)) % 4;
    final box = context.findRenderObject()! as RenderBox;
    final m = box.size.center(Offset.zero);
    botTap(m + const [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)][dir] * 60, () => answer(dir));
  }

  @override
  Widget build(BuildContext context) {
    final c = d.reversed ? kGameColors[4] : kGameColors[2];
    final shift = given == null
        ? Offset.zero
        : const [Offset(0, -.35), Offset(.35, 0), Offset(0, .35), Offset(-.35, 0)][given!];
    final l = MaterialLocalizations.of(context);
    return LayoutBuilder(
      builder: (_, box) {
        final side = math.min(box.maxWidth, box.maxHeight) * (env.compact ? .62 : .56);
        return Semantics(
          label: l.moreButtonTooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (_) => _drag = Offset.zero,
            onPanUpdate: (e) {
              _drag += e.delta;
              if (_drag.distance > 22) answer(_dir(_drag));
            },
            // Tapping towards an edge works too, for players who cannot swipe.
            onTapUp: (e) {
              final v = e.localPosition - Offset(box.maxWidth / 2, box.maxHeight / 2);
              if (v.distance > side * .3) answer(_dir(v));
            },
            child: Center(
              child: AnimatedSlide(
                offset: shift,
                duration: Duration(milliseconds: env.calm ? 0 : 130),
                child: Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(
                    color: sw.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: !done ? sw.surface : (given == d.answer ? sw.good : sw.bad),
                      width: 6,
                    ),
                  ),
                  child: Center(
                    child: GlyphView(
                      GlyphSpec(Shape.arrow, rot: d.shown * 2, filled: !d.reversed),
                      size: side * .7,
                      color: c,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
