import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../core/rng.dart';
import '../../data/store.dart';
import '../../games/catalog.dart';
import '../../games/engine.dart';
import '../../games/round_view.dart';
import '../../services/fx.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';

/// Two players, one phone, opposite sides of the table. Both halves get the
/// same round; the first correct answer takes the point, a wrong one hands
/// the round to the other side unless they miss too.
class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({super.key, this.only, this.pilots});

  /// Null rotates through all duel games.
  final GameId? only;
  final (Pilot, Pilot)? pilots;
  static const target = 5;

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  final score = [0, 0];
  final answered = <int, bool>{};
  int n = 0, countdown = 3;
  int? point;
  int seed = RunPlan.newSeed();
  Timer? _t;
  late Fx fx = ref.read(servicesProvider).fx;
  static const colors = [Color(0xFFFF7A33), Color(0xFF6C8CFF)];

  bool get over => score.contains(DuelScreen.target);
  GameId get game =>
      widget.only ?? Rng.of([seed, n ~/ kDuelPool.length]).shuffled(kDuelPool)[n % kDuelPool.length];

  @override
  void initState() {
    super.initState();
    _count();
  }

  void _count() {
    _t = Timer(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      setState(() => countdown--);
      fx.play(countdown == 0 ? Sfx.go : Sfx.tick);
      if (countdown > 0) _count();
    });
  }

  void _answer(int side, double q) {
    if (point != null || over) return;
    final ok = q >= RoundOutcome.passMark || (game == GameId.reaction && q > 0);
    answered[side] = ok;
    if (ok) {
      setState(() {
        point = side;
        score[side]++;
      });
      fx.play(Sfx.good);
      _advance();
    } else {
      fx.play(Sfx.bad);
      setState(() {});
      if (answered.length == 2) {
        setState(() => point = -1);
        _advance();
      }
    }
  }

  void _advance() {
    _t = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (over) {
        fx.play(Sfx.win);
        if (widget.pilots == null) {
          ref
              .read(progressProvider.notifier)
              .add(
                Run(
                  game: 'duel',
                  mode: 'duel',
                  score: score.reduce((a, b) => a > b ? a : b) * 100,
                  at: clock.now(),
                ),
              );
        }
        setState(() {});
        return;
      }
      setState(() {
        n++;
        point = null;
        answered.clear();
      });
    });
  }

  void _rematch() => setState(() {
    score.setAll(0, [0, 0]);
    answered.clear();
    point = null;
    n = 0;
    seed = RunPlan.newSeed();
    countdown = 3;
    _count();
  });

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Expanded(child: RotatedBox(quarterTurns: 2, child: _side(context, 1))),
          _middle(context),
          Expanded(child: _side(context, 0)),
        ],
      ),
    ),
  );

  Widget _middle(BuildContext context) => SizedBox(
    height: 52,
    child: Row(
      children: [
        const SizedBox(width: 8),
        RoundIcon(
          Icons.close_rounded,
          plain: true,
          label: context.l.close,
          onTap: () => Navigator.pop(context),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < DuelScreen.target; i++) _dot(i < score[0], colors[0], context),
              const SizedBox(width: 18),
              for (var i = DuelScreen.target - 1; i >= 0; i--) _dot(i < score[1], colors[1], context),
            ],
          ),
        ),
        const SizedBox(width: 56),
      ],
    ),
  );

  Widget _dot(bool on, Color c, BuildContext context) => Container(
    width: 15,
    height: 15,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(color: on ? c : context.sw.raised, shape: BoxShape.circle),
  );

  Widget _side(BuildContext context, int i) {
    final s = context.sw, l = context.l;
    Widget body;
    if (countdown > 0) {
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$countdown', style: Type.score.copyWith(fontSize: 92, color: colors[i])),
          const SizedBox(height: 6),
          Text(
            l.duelRule(DuelScreen.target),
            textAlign: TextAlign.center,
            style: Type.body.copyWith(color: s.muted),
          ),
        ],
      );
    } else if (over && point != null && !(_t?.isActive ?? false)) {
      final won = score[i] == DuelScreen.target;
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Halves(size: 74, align: won ? 1 : 0, top: colors[i], bottom: won ? colors[i] : s.muted),
          const SizedBox(height: 14),
          Text(won ? l.duelWin : l.duelLose, style: Type.display),
          const SizedBox(height: 16),
          SwButton(l.rematch, tone: won ? Tone.quiet : Tone.primary, onTap: _rematch),
        ],
      );
    } else {
      final locked = answered[i] == false;
      body = Column(
        children: [
          Text(
            l.how(game),
            maxLines: 2,
            textAlign: TextAlign.center,
            style: Type.label.copyWith(color: s.muted, height: 1.2),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: IgnorePointer(
              ignoring: locked || point != null,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: locked || (point != null && point != i) ? .35 : 1,
                child: RoundView(
                  key: ValueKey('$seed-$n-$i'),
                  game: game,
                  data: kGames[game]!.generate(Rng.of([seed, n]), 3 + n * .25),
                  env: RoundEnv(
                    // One side makes the sounds, otherwise everything plays twice.
                    fx: i == 0 ? fx : Fx(sound: false, haptics: false),
                    compact: true,
                    symbols: ref.watch(settingsProvider).symbols,
                    pilot: i == 0 ? widget.pilots?.$1 : widget.pilots?.$2,
                    onDone: (q, _) => _answer(i, q),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: point == i ? colors[i] : s.line, width: point == i ? 5 : 2),
      ),
      child: body,
    );
  }
}
