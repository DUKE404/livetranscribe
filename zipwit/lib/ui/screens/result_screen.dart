import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../app_state.dart';
import '../../data/progress.dart';
import '../../games/catalog.dart';
import '../../services/ad_manager.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import '../widgets/share_card.dart';
import 'game_screen.dart';
import 'share_screen.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen(this.summary, {super.key, this.unlocked = const {}, this.demo = false});
  final RunSummary summary;
  final Set<Achievement> unlocked;
  final bool demo;
  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> with SingleTickerProviderStateMixin {
  late final anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool leaving = false;
  RunSummary get s => widget.summary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (anim.value == 0 && !anim.isAnimating) {
      calmMotion(context, ref.read(settingsProvider).calm) ? anim.value = 1 : unawaited(anim.forward());
    }
  }

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  /// Every way out passes through here: it is the one natural break where a
  /// full-screen ad may appear.
  Future<void> _leave(Widget? next) async {
    if (leaving) return;
    leaving = true;
    final sv = ref.read(servicesProvider);
    if (!widget.demo) {
      await sv.ads.maybeShowInterstitial();
      unawaited(_maybeAskReview(sv));
    }
    if (!mounted) return;
    final nav = Navigator.of(context);
    next == null
        ? nav.popUntil((r) => r.isFirst)
        : unawaited(nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => next)));
  }

  /// Once, after a personal best, for players who clearly stayed.
  Future<void> _maybeAskReview(Services sv) async {
    final enough = ref.read(progressProvider).runs.length >= sv.params.number('review_prompt_min_games');
    if (!enough || !s.newBest || sv.store.get('review_asked', false)) return;
    unawaited(sv.store.set('review_asked', true));
    try {
      if (await InAppReview.instance.isAvailable()) await InAppReview.instance.requestReview();
    } catch (_) {}
  }

  Future<void> _again() async {
    final sv = ref.read(servicesProvider);
    if (s.impossible && !sv.premium) {
      if (sv.attemptsLeft <= 0 && !await _buyAttempt(sv)) return;
      sv.useAttempt();
    }
    await _leave(GameScreen(s.plan.again(), skipIntro: !s.plan.mix));
  }

  Future<bool> _buyAttempt(Services sv) async {
    final r = await sv.ads.showRewarded('attempt');
    if (r == RewardResult.earned) {
      sv.grant(Reward.attempt);
      return true;
    }
    if (mounted && r == RewardResult.unavailable) toast(context, context.l.adUnavailable);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, sw = context.sw, p = s.plan;
    final sv = ref.watch(servicesProvider);
    final name = p.mix
        ? (p.mode == Mode.daily ? l.dailyChallenge : l.modeMix)
        : (p.single == null ? l.modeImpossible : l.game(p.single!));
    final beat = p.toBeat > 0;
    final won = s.score > p.toBeat;
    final color = p.single == null ? sw.accent : kGames[p.single]!.skill.color;
    final needAd = s.impossible && !sv.premium && sv.attemptsLeft <= 0;
    final again = p.mode != Mode.daily;
    final progress = ref.watch(progressProvider);
    final next = progress.suggest(not: p.single);

    final weak = again && s.score < (s.impossible ? 3 : 300);
    Widget share(Tone t) => SwButton(
      codeFor(s) == null || t == Tone.quiet ? l.share : l.challengeFriend,
      tone: t,
      icon: Icons.ios_share_rounded,
      onTap: () => push<void>(context, ShareScreen(s)),
    );
    Widget retry(Tone t) => SwButton(
      l.again,
      tone: t,
      icon: needAd ? Icons.smart_display_outlined : Icons.replay_rounded,
      onTap: _again,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) => did ? null : unawaited(_leave(null)),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    RoundIcon(Icons.home_rounded, plain: true, label: l.home, onTap: () => _leave(null)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(name, style: Type.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: Sw.page),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Narrow(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Semantics(
                              label: s.impossible ? '${s.score} ${l.inARow}' : '${s.score}/1000',
                              excludeSemantics: true,
                              child: AnimatedBuilder(
                                animation: anim,
                                builder: (_, _) {
                                  final v = Curves.easeOutCubic.transform(anim.value);
                                  final target = s.impossible
                                      ? (s.score / 25).clamp(0.0, 1.0)
                                      : s.score / 1000;
                                  return Column(
                                    children: [
                                      Halves(
                                        size: (box.maxHeight * .26).clamp(90, 190),
                                        align: target * v,
                                        top: color,
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        '${(s.score * v).round()}',
                                        style: Type.score.copyWith(fontSize: 88),
                                      ),
                                      Text(
                                        s.impossible ? l.inARow : '/1000',
                                        style: Type.heading.copyWith(color: sw.muted),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (beat)
                              _Badge(
                                won
                                    ? l.youWon(p.toBeat)
                                    : (s.score == p.toBeat ? l.draw : l.youLost(p.toBeat)),
                                won ? sw.good : sw.raised,
                                won && !sw.dark ? Colors.white : (won ? Sw.onAccent : sw.ink),
                              )
                            else if (s.newBest && s.score > 0)
                              _Badge(
                                s.previousBest == 0 ? l.firstResult : l.newBest(s.score - s.previousBest),
                                sw.accent,
                                Sw.onAccent,
                              )
                            else
                              Text(
                                [
                                  if (!s.impossible) l.remark(s.score),
                                  if (s.previousBest > 0) l.bestIs(s.previousBest),
                                ].join(' '),
                                textAlign: TextAlign.center,
                                style: Type.body.copyWith(color: sw.muted),
                              ),
                            const SizedBox(height: 20),
                            if (s.marks.isNotEmpty)
                              Center(
                                child: SizedBox(
                                  width: (s.marks.length * 22.0).clamp(22, 400),
                                  child: MarkStrip(s.marks, on: color, off: sw.raised),
                                ),
                              ),
                            const SizedBox(height: 14),
                            if (s.meanMs != null || (!s.impossible && !p.mix))
                              Text(
                                [
                                  if (s.meanMs != null &&
                                      p.single != GameId.precisionTap &&
                                      p.single != GameId.rhythm)
                                    l.avgMs(s.meanMs!),
                                  l.accuracy((s.accuracy * 100).round()),
                                ].join('   ·   '),
                                style: Type.label.copyWith(color: sw.muted),
                              ),
                            for (final e in s.parts.entries)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Row(
                                  children: [
                                    GameIcon(e.key, size: 36),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(l.game(e.key), style: Type.heading)),
                                    Text('${e.value}', style: Type.heading),
                                  ],
                                ),
                              ),
                            for (final a in widget.unlocked)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Panel(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      const Halves(size: 26, align: 1),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(l.unlocked, style: Type.label.copyWith(color: sw.muted)),
                                            Text(l.achievement(a), style: Type.heading),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Sw.page, 8, Sw.page, 18),
                child: Narrow(
                  Column(
                    children: [
                      // Nobody wants to show off a bad run: offer another go first.
                      SizedBox(
                        width: double.infinity,
                        child: weak ? retry(Tone.primary) : share(Tone.primary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (again) Expanded(child: weak ? share(Tone.quiet) : retry(Tone.quiet)),
                          if (again) const SizedBox(width: 10),
                          Expanded(
                            child: s.impossible || p.mode == Mode.custom
                                ? SwButton(l.home, tone: Tone.quiet, onTap: () => _leave(null))
                                : SwButton(
                                    l.nextGame,
                                    tone: Tone.quiet,
                                    icon: Icons.skip_next_rounded,
                                    onTap: () => _leave(
                                      GameScreen(RunPlan.quick(next), skipIntro: progress.played(next)),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.color, this.ink);
  final String text;
  final Color color, ink;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Type.heading.copyWith(color: ink),
    ),
  );
}
