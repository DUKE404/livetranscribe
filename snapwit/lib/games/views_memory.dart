part of 'round_view.dart';

// ------------------------------------------------------------- Visual memory
class _GridState extends _RoundState<GridRound> {
  final found = <int>{}, wrong = <int>{};
  bool showing = true;
  late final cells = List.generate(d.size * d.size, (_) => GlobalKey());

  @override
  void begin() => after(d.showMs, () {
    setState(() => showing = false);
    makeReady();
  });

  void tap(int i) {
    if (!ready || done || found.contains(i) || wrong.contains(i)) return;
    setState(() => (d.lit.contains(i) ? found : wrong).add(i));
    env.fx.play(d.lit.contains(i) ? Sfx.pad : Sfx.tick, step: found.length);
    if (found.length == d.lit.length || wrong.length >= GridRound.maxMistakes) {
      finish(GridRound.quality(found.length, d.lit.length, wrong.length));
    }
  }

  @override
  void autoplay() {
    final left = d.lit.difference(found);
    if (left.isEmpty) return;
    var i = left.first;
    if (!pilot!.correct) {
      i = List.generate(cells.length, (i) => i).firstWhere((c) => !d.lit.contains(c) && !wrong.contains(c));
    }
    botTapKey(cells[i], () => tap(i));
    after(330, autoplay);
  }

  @override
  Widget build(BuildContext context) => _Board(
    size: d.size,
    tile: (i) {
      final lit = d.lit.contains(i);
      final color = (showing && lit) || found.contains(i)
          ? sw.accent
          : wrong.contains(i)
          ? sw.bad
          : sw.cell;
      return _Tile(key: cells[i], color: color, border: done && lit ? sw.accent : null, onTap: () => tap(i));
    },
  );
}

// ------------------------------------------------------------- Number memory
class _DigitsState extends _RoundState<DigitsRound> {
  String typed = '';
  bool showing = true;
  final keys = List.generate(11, (_) => GlobalKey());
  late final AnimationController bar = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: d.showMs),
    value: 1,
  );

  @override
  void begin() {
    unawaited(bar.reverse());
    after(d.showMs, () {
      setState(() => showing = false);
      makeReady();
    });
  }

  @override
  void dispose() {
    bar.dispose();
    super.dispose();
  }

  void press(int k) {
    if (!ready || done) return;
    if (k == 10) {
      if (typed.isNotEmpty) setState(() => typed = typed.substring(0, typed.length - 1));
      return;
    }
    env.fx.play(Sfx.tap);
    setState(() => typed += '$k');
    if (typed.length == d.digits.length) finish(d.quality(typed));
  }

  @override
  void autoplay() {
    if (typed.length >= d.digits.length) return;
    final n = int.parse(d.digits[typed.length]);
    final k = pilot!.correct ? n : (n + 1) % 10;
    botTapKey(keys[k], () => press(k));
    after(260, autoplay);
  }

  @override
  Widget build(BuildContext context) {
    final style = Type.score.copyWith(fontSize: 56, color: sw.ink, letterSpacing: 2);
    Widget key(int k) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: _Tile(
          key: keys[k],
          label: k == 10 ? MaterialLocalizations.of(context).deleteButtonTooltip : '$k',
          color: sw.surface,
          onTap: () => press(k),
          child: ExcludeSemantics(
            child: k == 10
                ? Icon(Icons.backspace_outlined, color: sw.ink)
                : Text(
                    '$k',
                    textScaler: TextScaler.noScaling,
                    style: Type.display.copyWith(color: sw.ink),
                  ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                child: showing
                    ? Text(d.digits, textScaler: TextScaler.noScaling, style: style)
                    : Row(
                        children: [
                          for (var i = 0; i < d.digits.length; i++)
                            Container(
                              width: 42,
                              height: 62,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    width: 4,
                                    color: i == typed.length ? sw.accent : sw.line,
                                  ),
                                ),
                              ),
                              child: Text(
                                done ? d.digits[i] : (i < typed.length ? typed[i] : ''),
                                textScaler: TextScaler.noScaling,
                                style: style.copyWith(
                                  fontSize: 44,
                                  letterSpacing: 0,
                                  color: !done ? sw.ink : (typed[i] == d.digits[i] ? sw.good : sw.bad),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 6,
                width: 140,
                child: showing
                    ? AnimatedBuilder(
                        animation: bar,
                        builder: (_, _) => FractionallySizedBox(
                          widthFactor: bar.value,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: sw.accent,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: AnimatedOpacity(
            opacity: showing ? .25 : 1,
            duration: const Duration(milliseconds: 150),
            child: Column(
              children: [
                for (final row in const [
                  [1, 2, 3],
                  [4, 5, 6],
                  [7, 8, 9],
                ])
                  Expanded(child: Row(children: row.map(key).toList())),
                Expanded(child: Row(children: [const Spacer(), key(0), key(10)])),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Sequence recall
class _SequenceState extends _RoundState<SequenceRound> {
  int? lit;
  int pos = 0;
  int? wrongPad;
  late final cells = List.generate(d.pads, (_) => GlobalKey());

  static const _notes = [0, 2, 4, 5, 7, 9, 10, 11, 12];

  @override
  void begin() {
    const lead = 350;
    for (var i = 0; i < d.steps.length; i++) {
      after(lead + i * d.stepMs, () {
        env.fx.play(Sfx.pad, step: _notes[d.steps[i]]);
        setState(() => lit = d.steps[i]);
      });
      after(lead + i * d.stepMs + (d.stepMs * .7).round(), () => setState(() => lit = null));
    }
    after(lead + d.steps.length * d.stepMs, makeReady);
  }

  void tap(int i) {
    if (!ready || done) return;
    if (d.steps[pos] == i) {
      env.fx.play(Sfx.pad, step: _notes[i]);
      setState(() {
        pos++;
        lit = i;
      });
      final at = pos;
      after(170, () {
        if (pos == at) setState(() => lit = null);
      });
      if (pos == d.steps.length) finish(1);
    } else {
      wrongPad = i;
      finish(d.quality(pos));
    }
  }

  @override
  void autoplay() {
    if (pos >= d.steps.length) return;
    final i = pilot!.correct ? d.steps[pos] : (d.steps[pos] + 1) % d.pads;
    botTapKey(cells[i], () => tap(i));
    after(330, autoplay);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < d.steps.length; i++)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(shape: BoxShape.circle, color: i < pos ? sw.accent : sw.line),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Flexible(
        child: _Board(
          size: 3,
          rows: d.pads ~/ 3,
          tile: (i) {
            final c = kGames[GameId.sequence]!.skill.color;
            return _Tile(
              key: cells[i],
              radius: 22,
              color: lit == i ? c : (wrongPad == i ? sw.bad : sw.cell),
              border: done && wrongPad != null && d.steps[pos] == i ? sw.good : null,
              onTap: () => tap(i),
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(shape: BoxShape.circle, color: lit == i ? Sw.onAccent : sw.bg),
              ),
            );
          },
        ),
      ),
    ],
  );
}

// ------------------------------------------------------------- Spatial memory
class _WalkState extends _RoundState<WalkRound> {
  int step = -1;
  int? picked;
  late final cells = List.generate(d.size * d.size, (_) => GlobalKey());

  @override
  void begin() {
    const lead = 900;
    for (var i = 0; i < d.moves.length; i++) {
      after(lead + i * d.stepMs, () {
        env.fx.play(Sfx.tick);
        setState(() => step = i);
      });
    }
    after(lead + d.moves.length * d.stepMs, () {
      step = d.moves.length;
      makeReady();
    });
  }

  void tap(int i) {
    if (!ready || done) return;
    picked = i;
    finish(d.quality(i));
  }

  @override
  void autoplay() {
    final i = pilot!.correct ? d.end : (d.end + 1) % cells.length;
    botTapKey(cells[i], () => tap(i));
  }

  @override
  Widget build(BuildContext context) {
    final showStart = !d.hideStart || step < 0 || done;
    final path = <int>{};
    if (done) {
      var c = d.start;
      for (final m in d.moves) {
        c = WalkRound.apply(c, m, d.size);
        path.add(c);
      }
    }
    return Column(
      children: [
        SizedBox(
          height: env.compact ? 64 : 96,
          child: Center(
            child: step < 0 || step >= d.moves.length
                ? Icon(ready ? Icons.touch_app_rounded : Icons.my_location_rounded, size: 40, color: sw.muted)
                : _PopIn(
                    key: ValueKey(step),
                    calm: env.calm,
                    child: GlyphView(
                      GlyphSpec(Shape.arrow, rot: d.moves[step] * 2),
                      size: env.compact ? 60 : 88,
                      color: sw.accent,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _Board(
            size: d.size,
            tile: (i) => _Tile(
              key: cells[i],
              radius: 12,
              color: path.contains(i) ? sw.muted : sw.cell,
              border: done && i == d.end ? sw.good : (done && i == picked ? sw.bad : null),
              onTap: () => tap(i),
              child: showStart && i == d.start
                  ? FractionallySizedBox(
                      widthFactor: .55,
                      heightFactor: .55,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: sw.accent, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _PopIn extends StatelessWidget {
  const _PopIn({super.key, required this.child, required this.calm});
  final Widget child;
  final bool calm;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: calm ? 1 : .6, end: 1),
    duration: const Duration(milliseconds: 160),
    curve: Curves.easeOutBack,
    builder: (_, v, c) => Transform.scale(scale: v, child: c),
    child: child,
  );
}
