import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../core/rng.dart';
import '../../data/progress.dart';
import '../../data/store.dart';
import '../../games/catalog.dart';
import '../../games/engine.dart';
import '../../games/round_view.dart';
import '../../services/fx.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/ghost.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'result_screen.dart';

enum _Phase { intro, playing, paused, over }

/// Runs a [RunPlan] from the how-to card to the result screen.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen(this.plan, {super.key, this.skipIntro = false, this.pilot, this.onSummary});
  final RunPlan plan;
  final bool skipIntro;

  /// With a pilot the run plays itself and is not saved.
  final Pilot? pilot;

  /// Replaces navigation to the result screen (tests, video renderer).
  final void Function(RunSummary)? onSummary;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  RunPlan get plan => widget.plan;
  bool get impossible => plan.mode == Mode.impossible;
  late final Fx fx = ref.read(servicesProvider).fx;

  _Phase phase = _Phase.intro;
  int part = 0;
  late RunEngine engine = _engineFor(0);
  final engines = <RunEngine>[];

  Object? round;
  int roundKey = 0;
  bool answered = false;
  int combo = 0;

  /// Impossible mode state.
  int survived = 0;
  late GameId game = impossible ? _impossibleGame(0) : plan.games.first;
  final marks = <double>[];

  late final Ticker _ticker = createTicker((_) => _onFrame());

  /// Time used in the current timed game, excluding pauses.
  final Stopwatch _used = clock.stopwatch();

  /// Time since input became possible (Impossible deadline).
  final Stopwatch _answer = clock.stopwatch();
  final _bar = ValueNotifier<double>(1);
  Timer? _next;

  RunEngine _engineFor(int i) {
    if (impossible) return RunEngine(kGames[GameId.reaction]!, seed: plan.seed);
    final g = plan.games[i];
    return RunEngine(
      kGames[g]!,
      seed: plan.seed,
      fair: plan.fair,
      short: plan.short,
      startLevel: plan.fair ? 1 : ref.read(progressProvider.notifier).startLevel(g),
    );
  }

  GameId _impossibleGame(int i) {
    final r = Rng.of([plan.seed, 99, i ~/ kImpossiblePool.length]);
    return r.shuffled(kImpossiblePool)[i % kImpossiblePool.length];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.skipIntro) phase = _Phase.playing;
    if (widget.skipIntro) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _startPart() : null);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _next?.cancel();
    _ticker.dispose();
    _bar.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed && phase == _Phase.playing) _pause();
  }

  void _startPart() {
    _used
      ..reset()
      ..stop();
    _answer
      ..reset()
      ..stop();
    if (!_ticker.isActive) unawaited(_ticker.start());
    setState(() => phase = _Phase.playing);
    _nextRound();
  }

  void _nextRound() {
    if (!mounted || phase != _Phase.playing) return;
    setState(() {
      answered = false;
      roundKey++;
      if (impossible) {
        game = _impossibleGame(survived);
        round = kGames[game]!.generate(Rng.of([plan.seed, survived]), impossibleLevel(survived));
        _bar.value = 1;
      } else {
        game = plan.games[part];
        round = engine.nextRound();
        if (engine.def.timed) _used.start();
      }
    });
  }

  void _onReady() {
    if (impossible) {
      _answer
        ..reset()
        ..start();
    }
  }

  int get _deadline => (kGames[game]!.deadline * impossibleTimeFactor(survived)).round();

  void _onFrame() {
    if (phase != _Phase.playing) return;
    if (impossible) {
      if (!_answer.isRunning) return;
      final left = 1 - _answer.elapsedMilliseconds / _deadline;
      _bar.value = left.clamp(0, 1).toDouble();
      if (left <= 0 && !answered) _onDone(0, _deadline);
    } else if (engine.def.timed) {
      final left = 1 - _used.elapsedMilliseconds / (engine.seconds * 1000);
      _bar.value = left.clamp(0, 1).toDouble();
      // An unanswered round at the buzzer simply does not count.
      if (left <= 0) _partDone();
    }
  }

  void _onDone(double q, int ms) {
    if (answered || phase != _Phase.playing) return;
    _answer.stop();
    final ok = q >= RoundOutcome.passMark;
    setState(() {
      answered = true;
      combo = ok ? combo + 1 : 0;
      marks.add(q);
      if (!impossible) engine.record(q, ms);
    });
    fx.play(ok ? Sfx.good : Sfx.bad, step: ok ? combo : 0);
    final timed = !impossible && engine.def.timed;
    _next?.cancel();
    _next = Timer(Duration(milliseconds: ok ? (timed ? 220 : 650) : (timed ? 650 : 1100)), () {
      if (!mounted || phase != _Phase.playing) return;
      if (impossible) {
        if (!ok) return _over();
        survived++;
        _nextRound();
      } else if (engine.finished) {
        _partDone();
      } else {
        _nextRound();
      }
    });
  }

  void _partDone() {
    if (phase != _Phase.playing) return;
    _next?.cancel();
    _used.stop();
    engines.add(engine);
    if (part + 1 < plan.games.length) {
      setState(() {
        part++;
        engine = _engineFor(part);
        game = plan.games[part];
        combo = 0;
        round = null;
        phase = _Phase.intro;
      });
      if (widget.pilot != null) {
        _next = Timer(const Duration(milliseconds: 1500), () {
          if (mounted && phase == _Phase.intro) _startPart();
        });
      }
    } else {
      _over();
    }
  }

  void _pause() {
    _next?.cancel();
    _used.stop();
    _answer.stop();
    setState(() => phase = _Phase.paused);
  }

  /// The interrupted round counts as a miss: otherwise pausing would be a way
  /// to study the screen or skip a hard round.
  void _resume() {
    setState(() => phase = _Phase.playing);
    if (impossible) {
      if (answered && marks.last >= RoundOutcome.passMark) {
        survived++;
        _nextRound();
      } else {
        _over();
      }
      return;
    }
    if (!answered) {
      engine.record(0, 0);
      marks.add(0);
      combo = 0;
    }
    engine.finished ? _partDone() : _nextRound();
  }

  void _over() {
    _ticker.stop();
    setState(() => phase = _Phase.over);
    final summary = _save();
    if (widget.onSummary != null) {
      widget.onSummary!(summary.$1);
      return;
    }
    fx.play(Sfx.win);
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(summary.$1, unlocked: summary.$2, demo: widget.pilot != null),
        ),
      ),
    );
  }

  (RunSummary, Set<Achievement>) _save() {
    final progress = ref.read(progressProvider);
    final now = clock.now();
    final key = impossible ? 'impossible' : (plan.mix ? 'mix' : plan.games.first.name);
    final all = engines.expand((e) => e.outcomes).toList();
    final solved = all.where((o) => o.solved).length;
    final score = impossible
        ? survived
        : (engines.fold<int>(0, (a, e) => a + e.score) / engines.length).round();
    final accuracy = impossible ? 1.0 : (all.isEmpty ? 0.0 : solved / all.length);
    final single = !impossible && !plan.mix ? engines.single : null;
    final summary = RunSummary(
      plan: plan,
      score: score,
      marks: marks,
      parts: {
        if (plan.mix)
          for (final e in engines) e.def.id: e.score,
      },
      meanMs: single?.meanMs,
      accuracy: accuracy,
      previousBest: progress.best(key),
    );
    if (widget.pilot != null) return (summary, const {});
    if (plan.mode == Mode.daily) {
      unawaited(
        ref.read(servicesProvider).store.set('daily_${dayNumber(now)}${plan.bonus ? 'b' : ''}', score),
      );
    }
    Run run(String game, int score, double level, double acc, int? ms) =>
        Run(game: game, mode: plan.mode.name, score: score, at: now, level: level, accuracy: acc, meanMs: ms);
    final unlocked = ref
        .read(progressProvider.notifier)
        .add(
          run(key, score, single?.endLevel ?? 0, accuracy, single?.meanMs),
          parts: [
            if (plan.mix)
              for (final e in engines) run(e.def.id.name, e.score, e.level, e.accuracy, e.meanMs),
          ],
          endLevel: single == null || plan.fair ? null : single.endLevel,
        );
    return (summary, unlocked);
  }

  Future<void> _askQuit() async {
    if (phase == _Phase.playing) _pause();
  }

  int get _liveScore => impossible
      ? survived
      : ((engines.fold<int>(0, (a, e) => a + e.score) + (engines.contains(engine) ? 0 : engine.score)) /
                plan.games.length)
            .round();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final l = context.l;
    return PopScope(
      canPop: phase == _Phase.intro || phase == _Phase.paused || phase == _Phase.over,
      onPopInvokedWithResult: (did, _) => did ? null : _askQuit(),
      child: Scaffold(
        body: SafeArea(
          child: switch (phase) {
            _Phase.intro => _Intro(
              key: ValueKey('intro$part'),
              plan: plan,
              part: part,
              game: game,
              settings: settings,
              pilot: widget.pilot,
              onStart: _startPart,
            ),
            _Phase.paused => _Paused(onResume: _resume, onQuit: () => Navigator.of(context).pop()),
            _ => Narrow(
              Padding(
                padding: const EdgeInsets.fromLTRB(Sw.page, 8, Sw.page, 20),
                child: Column(
                  children: [
                    _hud(context),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: Center(
                        child: Text(
                          l.how(game),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: Type.label.copyWith(color: context.sw.muted, fontSize: 14.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: round == null
                          ? const SizedBox()
                          : RoundView(
                              key: ValueKey(roundKey),
                              game: game,
                              data: round!,
                              env: RoundEnv(
                                fx: fx,
                                onReady: _onReady,
                                onDone: _onDone,
                                pilot: widget.pilot,
                                symbols: settings.symbols,
                                calm: calmMotion(context, settings.calm),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          },
        ),
      ),
    );
  }

  Widget _hud(BuildContext context) {
    final s = context.sw;
    final skill = kGames[game]!.skill.color;
    return Column(
      children: [
        Row(
          children: [
            RoundIcon(Icons.pause_rounded, label: context.l.pause, onTap: _pause),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                impossible ? context.l.modeImpossible : context.l.game(game),
                style: Type.heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (combo >= 3) ...[
              _Combo(combo, key: ValueKey(combo), calm: calmMotion(context, ref.read(settingsProvider).calm)),
              const SizedBox(width: 10),
            ],
            Semantics(
              label: '${context.l.score} $_liveScore',
              excludeSemantics: true,
              child: Text(
                '$_liveScore',
                style: Type.title.copyWith(fontSize: 28, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 8,
          child: impossible || engine.def.timed
              ? ValueListenableBuilder(
                  valueListenable: _bar,
                  builder: (_, v, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: s.raised),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: v,
                          child: ColoredBox(color: v < .2 ? s.bad : skill),
                        ),
                      ],
                    ),
                  ),
                )
              : Row(
                  children: [
                    for (var i = 0; i < engine.rounds; i++)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(right: i == engine.rounds - 1 ? 0 : 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: i < engine.index
                                ? (engine.outcomes[i].solved ? s.good : s.bad)
                                : (i == engine.index ? skill : s.raised),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Combo extends StatelessWidget {
  const _Combo(this.n, {super.key, required this.calm});
  final int n;
  final bool calm;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: calm ? 1 : 1.45, end: 1),
    duration: const Duration(milliseconds: 180),
    builder: (_, v, c) => Transform.scale(scale: v, child: c),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: context.sw.accent, borderRadius: BorderRadius.circular(10)),
      child: Text(
        '×$n',
        style: Type.label.copyWith(color: Sw.onAccent, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

class _Paused extends StatelessWidget {
  const _Paused({required this.onResume, required this.onQuit});
  final VoidCallback onResume, onQuit;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Sw.page),
      child: Narrow(
        Column(
          children: [
            const Halves(size: 96, align: 0),
            const SizedBox(height: 28),
            Text(context.l.paused, style: Type.display),
            const SizedBox(height: 10),
            Text(
              context.l.pausedHint,
              textAlign: TextAlign.center,
              style: Type.body.copyWith(color: context.sw.muted),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: SwButton(context.l.resume, onTap: onResume),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SwButton(context.l.quit, tone: Tone.quiet, onTap: onQuit),
            ),
          ],
        ),
      ),
    ),
  );
}

/// How-to card with a live demonstration of the real game.
class _Intro extends StatelessWidget {
  const _Intro({
    super.key,
    required this.plan,
    required this.part,
    required this.game,
    required this.settings,
    required this.onStart,
    this.pilot,
  });

  final RunPlan plan;
  final int part;
  final GameId game;
  final Settings settings;
  final VoidCallback onStart;
  final Pilot? pilot;

  @override
  Widget build(BuildContext context) {
    final s = context.sw, l = context.l;
    final impossible = plan.mode == Mode.impossible;
    final def = kGames[game]!;
    final head = <Widget>[
      const SizedBox(height: 14),
      Row(
        children: [
          if (impossible) const Halves(size: 40, align: 0) else GameIcon(game, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(impossible ? l.modeImpossible : l.game(game), style: Type.display),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(impossible ? l.impossibleHow : l.how(game), style: Type.body.copyWith(fontSize: 17)),
      const SizedBox(height: 16),
    ];
    final show = impossible
        ? const _ImpossibleArt()
        : ExcludeSemantics(
            child: IgnorePointer(
              child: DemoLoop(key: ValueKey(game), game: game, symbols: settings.symbols),
            ),
          );
    // Small phone or very large text: the explanation scrolls, Start stays put.
    final cramped =
        MediaQuery.sizeOf(context).height < 640 || MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return Narrow(
      Padding(
        padding: const EdgeInsets.fromLTRB(Sw.page, 8, Sw.page, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RoundIcon(Icons.close_rounded, label: l.close, onTap: () => Navigator.of(context).maybePop()),
                const Spacer(),
                if (plan.mix)
                  Text('${part + 1}/${plan.games.length}', style: Type.title.copyWith(color: s.muted))
                else if (plan.toBeat > 0)
                  Text(l.toBeat(plan.toBeat), style: Type.heading.copyWith(color: s.muted)),
              ],
            ),
            Expanded(
              child: cramped
                  ? ListView(
                      children: [
                        ...head,
                        if (impossible) show else SizedBox(height: 250, child: show),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...head,
                        Expanded(child: show),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                impossible
                    ? l.oneMistake
                    : def.timed
                    ? l.seconds(plan.short ? RunEngine.shortSeconds : def.seconds)
                    : l.rounds(RunEngine(def, seed: 0, short: plan.short).rounds),
                style: Type.label.copyWith(color: s.muted),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SwButton(l.start, icon: Icons.play_arrow_rounded, onTap: onStart),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpossibleArt extends StatelessWidget {
  const _ImpossibleArt();
  @override
  Widget build(BuildContext context) => Center(
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [for (final g in kImpossiblePool) GameIcon(g, size: 64)],
    ),
  );
}

/// Plays easy rounds of a game on repeat, using the real game widgets.
class DemoLoop extends StatefulWidget {
  const DemoLoop({super.key, required this.game, this.symbols = false});
  final GameId game;
  final bool symbols;
  @override
  State<DemoLoop> createState() => _DemoLoopState();
}

class _DemoLoopState extends State<DemoLoop> {
  int n = 0;
  final touches = ValueNotifier<Offset?>(null);
  late final fx = Fx(sound: false, haptics: false);
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    touches.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      border: Border.all(color: context.sw.line, width: 2),
      borderRadius: BorderRadius.circular(Sw.r),
    ),
    child: GhostLayer(
      touches: touches,
      child: FittedBox(
        // Laid out at one size and scaled, so the demo fits any screen.
        child: SizedBox(
          width: 330,
          height: 390,
          child: RoundView(
            key: ValueKey(n),
            game: widget.game,
            data: kGames[widget.game]!.generate(Rng.of([widget.game.index, n % 5, 5]), 2),
            env: RoundEnv(
              fx: fx,
              compact: true,
              symbols: widget.symbols,
              pilot: Pilot(
                thinkMs: widget.game == GameId.reaction ? 260 : 900,
                show: (o) => touches.value = o,
              ),
              onDone: (_, _) => _t = Timer(const Duration(milliseconds: 1100), () {
                if (mounted) setState(() => n++);
              }),
            ),
          ),
        ),
      ),
    ),
  );
}
