part of 'round_view.dart';

// ------------------------------------------------------------- Reaction speed
class _ReactionState extends _RoundState<ReactionRound> {
  bool go = false, twitch = false, early = false;
  int? result;

  @override
  void begin() {
    // The whole area is tappable from the start: tapping early is a mistake.
    for (final t in d.decoys) {
      after(t, () => setState(() => twitch = true));
      after(t + ReactionRound.decoyLength, () => setState(() => twitch = false));
    }
    after(d.goAt, () {
      setState(() {
        go = true;
        twitch = false;
      });
      // Time runs from the frame that shows the signal, not from the timer.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || done) return;
        env.fx.play(Sfx.go);
        makeReady();
        after(ReactionRound.timeoutMs, () => finish(0));
      });
    });
    final p = pilot;
    if (p != null && !p.correct) {
      after(math.max(300, d.goAt - 400), () => botTap(context.size!.center(Offset.zero), tap));
    }
  }

  void tap() {
    if (done) return;
    if (!ready) {
      early = true;
      finish(0, ms: 0);
      return;
    }
    final ms = watch.elapsedMilliseconds;
    result = ms;
    early = ms < ReactionRound.falseStartMs;
    finish(ReactionRound.quality(ms), ms: ms);
  }

  @override
  void autoplay() => botTap(context.size!.center(Offset.zero), tap);

  @override
  Widget build(BuildContext context) {
    final c = kGames[GameId.reaction]!.skill.color;
    final fg = go && !early ? Sw.onAccent : sw.ink;
    return Semantics(
      button: true,
      label: go ? '!' : '…',
      liveRegion: true,
      onTap: tap,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => tap(),
        child: Container(
          decoration: BoxDecoration(
            color: early ? sw.bad.withValues(alpha: .25) : (go ? c : sw.surface),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Center(
            child: result != null && !early
                ? FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text('$result ms', style: Type.score.copyWith(fontSize: 60, color: fg)),
                    ),
                  )
                : early
                ? Icon(Icons.front_hand_rounded, size: 72, color: sw.bad)
                : FractionallySizedBox(
                    widthFactor: .7,
                    heightFactor: .6,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: go ? 1 : (twitch ? .62 : 0)),
                      duration: Duration(milliseconds: go ? 40 : 70),
                      builder: (_, v, _) => CustomPaint(
                        size: Size.infinite,
                        painter: HalvesPainter(v, go ? fg : c, go ? fg : sw.muted),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Peripheral vision
class _PeripheralState extends _RoundState<PeripheralRound> {
  bool flash = false;
  int? picked;

  Offset spot(int i, Size z) {
    final a = -math.pi / 2 + i * 2 * math.pi / d.spots;
    return z.center(Offset.zero) +
        Offset(math.cos(a) * z.width * .43, math.sin(a) * math.min(z.height * .43, z.width * .56));
  }

  @override
  void begin() {
    after(d.delayMs, () => setState(() => flash = true));
    after(d.delayMs + d.flashMs, () {
      setState(() => flash = false);
      makeReady();
    });
  }

  int nearest(Offset p, Size z) {
    var b = 0;
    for (var i = 1; i < d.spots; i++) {
      if ((spot(i, z) - p).distance < (spot(b, z) - p).distance) b = i;
    }
    return b;
  }

  void tap(int i) {
    if (!ready || done) return;
    picked = i;
    finish(d.quality(i));
  }

  @override
  void autoplay() {
    final i = pilot!.correct ? d.target : (d.target + d.spots ~/ 2) % d.spots;
    botTap(spot(i, context.size!), () => tap(i));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) => Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => tap(nearest(e.localPosition, b.biggest)),
      child: CustomPaint(
        size: Size.infinite,
        painter: _PeripheralPainter(this, d, flash, ready, done, picked, sw),
      ),
    ),
  );
}

class _PeripheralPainter extends CustomPainter {
  const _PeripheralPainter(this.st, this.d, this.flash, this.ready, this.done, this.picked, this.s);
  final _PeripheralState st;
  final PeripheralRound d;
  final bool flash, ready, done;
  final int? picked;
  final Sw s;

  @override
  void paint(Canvas c, Size z) {
    final m = z.center(Offset.zero), r = z.shortestSide * .07;
    final col = kGames[GameId.peripheral]!.skill.color;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var i = 0; i < d.spots; i++) {
      final p = st.spot(i, z);
      c.drawCircle(p, r, Paint()..color = s.cell);
      if (ready && !done) c.drawCircle(p, r, line..color = s.muted);
      if (flash && i == d.target || done && i == d.target) {
        c.drawCircle(p, r, Paint()..color = done ? s.good : col);
      }
      if (flash && d.decoys.contains(i)) c.drawCircle(p, r * .8, line..color = col);
      if (done && i == picked && i != d.target) c.drawCircle(p, r, Paint()..color = s.bad);
    }
    // Fixation cross; fades once it is time to answer.
    final f = Paint()
      ..color = ready ? s.raised : s.ink
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    c
      ..drawLine(m - const Offset(11, 0), m + const Offset(11, 0), f)
      ..drawLine(m - const Offset(0, 11), m + const Offset(0, 11), f);
  }

  @override
  bool shouldRepaint(_PeripheralPainter o) =>
      o.flash != flash || o.ready != ready || o.done != done || o.s != s;
}

// ------------------------------------------------------------- Target tracking
class _TrackingState extends _RoundState<TrackingRound> {
  static const markMs = 1300;
  final ms = ValueNotifier(0);
  final picks = <int>[];

  @override
  void begin() {
    after(markMs, () => everyFrame((t) => ms.value = math.min(t, d.moveMs)));
    after(markMs + d.moveMs + 60, () {
      _ticker?.stop();
      ms.value = d.moveMs;
      makeReady();
    });
  }

  @override
  void dispose() {
    ms.dispose();
    super.dispose();
  }

  double _side(Size z) => math.min(z.width, z.height);
  Offset _pos(int i, Size z) {
    final (x, y) = d.at(i, ms.value);
    final a = _side(z);
    return Offset((z.width - a) / 2 + x * a, (z.height - a) / 2 + y * a);
  }

  void tapAt(Offset p, Size z) {
    if (!ready || done) return;
    int? best;
    var bd = _side(z) * .11;
    for (var i = 0; i < d.balls; i++) {
      final dist = (_pos(i, z) - p).distance;
      if (!picks.contains(i) && dist < bd) {
        bd = dist;
        best = i;
      }
    }
    if (best == null) return;
    env.fx.play(Sfx.tap);
    setState(() => picks.add(best!));
    if (picks.length == d.targets) finish(d.quality(picks));
  }

  @override
  void autoplay() {
    final i = pilot!.correct ? picks.length : d.balls - 1 - picks.length;
    final at = _pos(i, context.size!);
    botTap(at, () => tapAt(at, context.size!));
    if (picks.length + 1 < d.targets) after(420, autoplay);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) => Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => tapAt(e.localPosition, b.biggest),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _TrackingPainter(this, ms, done, ready, [...picks], sw),
        ),
      ),
    ),
  );
}

class _TrackingPainter extends CustomPainter {
  _TrackingPainter(this.st, this.ms, this.done, this.ready, this.picks, this.s) : super(repaint: ms);
  final _TrackingState st;
  final ValueNotifier<int> ms;
  final bool done, ready;
  final List<int> picks;
  final Sw s;

  @override
  void paint(Canvas c, Size z) {
    final a = st._side(z), r = a * TrackingRound.radius;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: z.center(Offset.zero), width: a, height: a),
        const Radius.circular(24),
      ),
      Paint()..color = s.surface,
    );
    final marking = ms.value == 0 && !ready;
    for (var i = 0; i < st.d.balls; i++) {
      final p = st._pos(i, z), target = i < st.d.targets, picked = picks.contains(i);
      final color = done
          ? (target ? s.good : (picked ? s.bad : s.muted))
          : (marking && target) || picked
          ? s.accent
          : s.muted;
      c.drawCircle(p, r, Paint()..color = color);
      if (marking && target || picked) {
        c.drawCircle(
          p,
          r * 1.35,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TrackingPainter o) =>
      o.done != done || o.ready != ready || o.picks.length != picks.length || o.s != s;
}

// ------------------------------------------------------------- Precision tap
class _RingState extends _RoundState<RingRound> {
  final ms = ValueNotifier(0);
  int? hit;

  @override
  void begin() => after(450, () {
    makeReady();
    everyFrame((t) {
      ms.value = t;
      if (t > d.travelMs) finish(0, ms: d.travelMs);
    });
  });

  @override
  void dispose() {
    ms.dispose();
    super.dispose();
  }

  void tap() {
    if (!ready || done) return;
    // The frame on screen when the finger lands is what the player aimed at.
    hit = ms.value;
    finish(RingRound.quality(hit! - d.hitMs), ms: (hit! - d.hitMs).abs());
  }

  @override
  void makeReady() {
    if (done || ready) return;
    super.makeReady();
  }

  @override
  void autoplay() {
    final p = pilot!;
    final aim = d.hitMs + (p.correct ? p.rng.range(-45, 45) : 230) - p.thinkMs;
    after(math.max(0, aim - 90), () => botTap(context.size!.center(Offset.zero), tap));
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    onTap: tap,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => tap(),
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _RingPainter(d, ms, hit, done, sw)),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.d, this.ms, this.hit, this.done, this.s) : super(repaint: ms);
  final RingRound d;
  final ValueNotifier<int> ms;
  final int? hit;
  final bool done;
  final Sw s;

  @override
  void paint(Canvas c, Size z) {
    final m = z.center(Offset.zero), big = z.shortestSide * .46;
    final col = kGames[GameId.precisionTap]!.skill.color;
    Paint ring(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = c;
    c
      ..drawCircle(m, big * 1.06, Paint()..color = s.surface)
      ..drawCircle(m, big * d.targetRadius, ring(s.raised, 16))
      ..drawCircle(m, big * d.targetRadius, ring(s.ink, 2.5));
    final hidden = !done && ms.value > d.hitMs * d.hideAfter;
    if (!hidden) {
      c.drawCircle(m, math.max(2, big * d.radiusAt(hit ?? ms.value)), ring(col, 7));
    }
    if (done) {
      final e = hit == null ? null : hit! - d.hitMs;
      final t = TextPainter(
        text: TextSpan(
          text: e == null ? '×' : '${e > 0 ? '+' : ''}$e ms',
          style: Type.title.copyWith(color: s.ink),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, m - Offset(t.width / 2, t.height / 2));
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.done != done || o.s != s;
}

// ------------------------------------------------------------- Rhythm
class _RhythmState extends _RoundState<RhythmRound> {
  final taps = <int>[];
  int beat = -1;
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void begin() {
    const lead = 600;
    final beats = d.beats;
    for (var i = 0; i < beats.length; i++) {
      after(lead + beats[i], () {
        env.fx.play(Sfx.beat);
        unawaited(pulse.forward(from: 0));
        setState(() => beat = i);
      });
    }
    after(lead + beats.last + 120, makeReady);
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  void tap() {
    if (!ready || done) return;
    env.fx.play(Sfx.beat);
    unawaited(pulse.forward(from: 0));
    taps.add(watch.elapsedMilliseconds);
    if (taps.length == d.taps) {
      finish(d.quality(taps));
    } else {
      setState(() {});
      // Gave up or lost count: do not leave the round hanging.
      final n = taps.length;
      after(3500, () {
        if (taps.length == n) finish(0);
      });
    }
  }

  @override
  void autoplay() {
    final p = pilot!;
    var t = 0;
    for (var i = 0; i < d.taps; i++) {
      after(
        t + (p.correct ? p.rng.range(-18, 18) : p.rng.range(-120, 120)).clamp(-t, 200),
        () => botTap(context.size!.center(Offset.zero), tap),
      );
      t += d.pattern[i % d.pattern.length];
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = kGames[GameId.rhythm]!.skill.color;
    return Semantics(
      button: true,
      onTap: tap,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => tap(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Center(
                heightFactor: 1,
                child: AnimatedBuilder(
                  animation: pulse,
                  builder: (_, _) {
                    final v = pulse.isAnimating ? 1 - pulse.value : 0.0;
                    return FractionallySizedBox(
                      widthFactor: .62 + (env.calm ? 0 : .1 * v),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color.lerp(sw.surface, c, ready ? .35 + .65 * v : v),
                            border: Border.all(color: ready ? c : sw.line, width: 6),
                          ),
                          child: Icon(
                            ready ? Icons.touch_app_rounded : Icons.hearing_rounded,
                            size: 64,
                            color: Color.lerp(sw.ink, Sw.onAccent, ready ? 1 : v),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 28),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < (ready ? d.taps : d.listen); i++)
                    Container(
                      // Dot spacing follows the rhythm, so it can also be read.
                      margin: EdgeInsets.only(
                        right: 34.0 * d.pattern[i % d.pattern.length] / d.pattern.reduce(math.max) - 10,
                      ),
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (ready ? i < taps.length : i <= beat) ? c : sw.line,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
