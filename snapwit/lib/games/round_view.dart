import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../core/rng.dart';
import '../services/fx.dart';
import '../ui/theme.dart';
import '../ui/widgets/kit.dart';
import '../ui/widgets/marks.dart';
import 'catalog.dart';
import 'logic.dart';

part 'views_choice.dart';
part 'views_memory.dart';
part 'views_motion.dart';

/// Plays a round by itself. Used by the how-to demos, UI tests and the promo
/// video renderer. Runs played by a pilot are never saved.
class Pilot {
  Pilot({this.accuracy = 1, this.thinkMs = 500, this.show, int seed = 1}) : rng = Rng(seed);
  final double accuracy;
  final int thinkMs;

  /// Receives the global position of each simulated touch.
  final void Function(Offset global)? show;
  final Rng rng;
  bool get correct => rng.unit() < accuracy;
}

/// What a round needs from its host.
class RoundEnv {
  const RoundEnv({
    required this.fx,
    required this.onDone,
    this.onReady,
    this.pilot,
    this.compact = false,
    this.symbols = false,
    this.calm = false,
  });

  final Fx fx;

  /// Input is now possible.
  final VoidCallback? onReady;

  /// Called exactly once with quality 0-1 and the answer time.
  final void Function(double quality, int ms) onDone;
  final Pilot? pilot;

  /// Half-screen layout for duels and demos.
  final bool compact, symbols, calm;
}

/// One round of any mini-game. Give it a new [Key] for every round.
class RoundView extends StatefulWidget {
  const RoundView({super.key, required this.game, required this.data, required this.env});
  final GameId game;
  final Object data;
  final RoundEnv env;

  @override
  // One host type, fifteen behaviours: a factory keeps callers unaware of them.
  // ignore: no_logic_in_create_state
  State<RoundView> createState() => switch (game) {
    GameId.reaction => _ReactionState(),
    GameId.visualMemory => _GridState(),
    GameId.numberMemory => _DigitsState(),
    GameId.colorConfusion => _InkState(),
    GameId.pattern => _PatternState(),
    GameId.fastMath => _MathState(),
    GameId.findDiff => _DiffState(),
    GameId.sequence => _SequenceState(),
    GameId.peripheral => _PeripheralState(),
    GameId.tracking => _TrackingState(),
    GameId.oddOneOut => _OddState(),
    GameId.precisionTap => _RingState(),
    GameId.reverse => _ArrowState(),
    GameId.spatial => _WalkState(),
    GameId.rhythm => _RhythmState(),
  };
}

abstract class _RoundState<D> extends State<RoundView> with TickerProviderStateMixin {
  D get d => widget.data as D;
  RoundEnv get env => widget.env;
  Pilot? get pilot => env.pilot;
  Sw get sw => context.sw;

  bool ready = false, done = false;
  late final Stopwatch watch = clock.stopwatch();
  final _timers = <Timer>[];
  Ticker? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) begin();
    });
  }

  /// Starts the round. Games with nothing to show first are ready at once.
  void begin() => makeReady();

  void autoplay();

  void makeReady() {
    if (done || ready) return;
    setState(() => ready = true);
    watch
      ..reset()
      ..start();
    env.onReady?.call();
    if (pilot case final p?) after(p.thinkMs, autoplay);
  }

  void finish(double q, {int? ms}) {
    if (done) return;
    final t = ms ?? watch.elapsedMilliseconds;
    setState(() => done = true);
    _ticker?.stop();
    env.onDone(q, t);
  }

  void after(int ms, VoidCallback f) {
    _timers.add(
      Timer(Duration(milliseconds: ms), () {
        if (mounted && !done) f();
      }),
    );
  }

  /// Calls [f] with elapsed ms every frame until the round ends.
  void everyFrame(void Function(int ms) f) {
    _ticker?.dispose();
    _ticker = createTicker((e) {
      if (!done) f(e.inMilliseconds);
    })..start();
  }

  void botTap(Offset local, VoidCallback act) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    pilot?.show?.call(box.localToGlobal(local));
    after(90, act);
  }

  void botTapKey(GlobalKey k, VoidCallback act) {
    final box = k.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    pilot?.show?.call(box.localToGlobal(box.size.center(Offset.zero)));
    after(90, act);
  }

  Color gameColor(int i) => kGameColors[i];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _ticker?.dispose();
    super.dispose();
  }
}

/// A key or tile that reacts on touch-down: waiting for touch-up would add
/// tens of milliseconds to every measured time.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.color,
    required this.onTap,
    this.child,
    this.label,
    this.border,
    this.radius = 16,
  });
  final Color color;
  final VoidCallback? onTap;
  final Widget? child;
  final String? label;
  final Color? border;
  final double radius;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onTap: onTap,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: onTap == null ? null : (_) => onTap!(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border ?? Colors.transparent, width: 3),
        ),
        child: Center(child: child),
      ),
    ),
  );
}

/// Square board of n x n tiles that uses the available space.
class _Board extends StatelessWidget {
  const _Board({required this.size, required this.tile, this.rows});
  final int size;
  final int? rows;
  final Widget Function(int i) tile;

  @override
  Widget build(BuildContext context) {
    final r = rows ?? size;
    return Center(
      heightFactor: 1,
      child: AspectRatio(
        aspectRatio: size / r,
        child: Column(
          children: [
            for (var y = 0; y < r; y++)
              Expanded(
                child: Row(
                  children: [
                    for (var x = 0; x < size; x++)
                      Expanded(
                        child: Padding(padding: const EdgeInsets.all(4), child: tile(y * size + x)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
