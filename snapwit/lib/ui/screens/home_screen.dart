import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../games/engine.dart';
import '../../services/ad_manager.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'challenge_screen.dart';
import 'duel_setup.dart';
import 'game_screen.dart';
import 'mix_screen.dart';
import 'premium_screen.dart';
import 'settings_screen.dart';

/// Shows a rewarded ad and applies the reward only if it was earned.
Future<bool> watchForReward(BuildContext context, WidgetRef ref, Reward r, {String? skin}) async {
  final sv = ref.read(servicesProvider);
  final result = await sv.ads.showRewarded(r.name);
  if (result == RewardResult.earned) {
    sv.grant(r, skin: skin);
    return true;
  }
  if (context.mounted && result == RewardResult.unavailable) toast(context, context.l.adUnavailable);
  return false;
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Services get sv => ref.read(servicesProvider);

  Future<void> _impossible() async {
    if (!sv.premium) {
      if (sv.attemptsLeft <= 0) {
        final ok = await watchForReward(context, ref, Reward.attempt);
        if (!ok || !mounted) return;
      }
      sv.useAttempt();
    }
    await push<void>(context, GameScreen(RunPlan.impossible()));
    if (mounted) setState(() {});
  }

  Future<void> _daily(bool bonus) async {
    if (bonus && !sv.bonusUnlocked) {
      final ok = await watchForReward(context, ref, Reward.bonusDaily);
      if (!ok || !mounted) return;
    }
    await push<void>(context, GameScreen(RunPlan.daily(clock.now(), bonus: bonus)));
    if (mounted) setState(() {});
  }

  Future<void> _mix() async {
    await push<void>(context, sv.premium ? const MixScreen() : const PremiumScreen());
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = context.sw;
    final p = ref.watch(progressProvider);
    final today = dayNumber(clock.now());
    final daily = sv.store.get<int?>('daily_$today', null);
    final bonus = sv.store.get<int?>('daily_${today}b', null);
    final next = p.suggest();
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sw.page, 12, Sw.page, 28),
      children: [
        Narrow(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          const Halves(size: 30, align: .4),
                          const SizedBox(width: 6),
                          Text('Snapwit', style: Type.title.copyWith(fontSize: 24)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (p.streak > 0)
                    Semantics(
                      label: l.streakDays(p.streak),
                      excludeSemantics: true,
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: p.playedToday ? s.accent : s.raised,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 21,
                              color: p.playedToday ? Sw.onAccent : s.muted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${p.streak}',
                              style: Type.heading.copyWith(color: p.playedToday ? Sw.onAccent : s.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                  RoundIcon(
                    Icons.tune_rounded,
                    label: l.settings,
                    onTap: () => push<void>(context, const SettingsScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _DailyCard(score: daily, onTap: daily == null ? () => _daily(false) : null),
              if (daily != null) ...[
                const SizedBox(height: 10),
                _Row(
                  icon: Icons.add_task_rounded,
                  title: l.bonusDaily,
                  subtitle: bonus != null
                      ? '$bonus/1000'
                      : (sv.bonusUnlocked ? l.bonusReady : l.watchAdToUnlock),
                  trailing: bonus != null
                      ? Icons.check_rounded
                      : (sv.bonusUnlocked ? Icons.chevron_right_rounded : Icons.smart_display_outlined),
                  onTap: bonus != null ? null : () => _daily(true),
                ),
              ],
              const SizedBox(height: 14),
              Panel(
                color: s.surface,
                label: '${l.quickPlay}: ${l.game(next)}',
                onTap: () => push<void>(context, GameScreen(RunPlan.quick(next), skipIntro: p.played(next))),
                child: Row(
                  children: [
                    GameIcon(next, size: 58),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.quickPlay, style: Type.label.copyWith(color: s.muted)),
                          Text(l.game(next), style: Type.title),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: s.accent, shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow_rounded, color: Sw.onAccent, size: 28),
                    ),
                  ],
                ),
              ),
              SectionTitle(l.modes),
              _Row(
                mark: const Halves(size: 26, align: 0, top: Color(0xFFFF6B6B)),
                title: l.modeImpossible,
                subtitle: sv.premium
                    ? l.impossibleSub
                    : (sv.attemptsLeft > 0 ? l.attemptsLeft(sv.attemptsLeft) : l.watchAdToPlay),
                value: p.best('impossible') > 0 ? '${p.best('impossible')}' : null,
                trailing: sv.premium || sv.attemptsLeft > 0
                    ? Icons.chevron_right_rounded
                    : Icons.smart_display_outlined,
                onTap: _impossible,
              ),
              const SizedBox(height: 10),
              _Row(
                icon: Icons.people_alt_rounded,
                title: l.modeDuel,
                subtitle: l.duelSub,
                onTap: () => push<void>(context, const DuelSetup()),
              ),
              const SizedBox(height: 10),
              _Row(
                icon: Icons.outgoing_mail,
                title: l.challengeFriend,
                subtitle: l.challengeSub,
                onTap: () => push<void>(context, const ChallengeScreen()),
              ),
              const SizedBox(height: 10),
              _Row(
                icon: Icons.playlist_add_rounded,
                title: l.customMix,
                subtitle: l.customMixSub,
                trailing: sv.premium ? Icons.chevron_right_rounded : Icons.lock_outline_rounded,
                onTap: _mix,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.score, required this.onTap});
  final int? score;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = context.sw, now = clock.now();
    final games = mixGames(dailySeed(now));
    const ink = Sw.onAccent;
    return Panel(
      color: s.accent,
      padding: const EdgeInsets.all(22),
      label:
          '${l.dailyChallenge}. ${games.map(l.game).join(', ')}. ${score == null ? l.start : '$score/1000'}',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.dailyChallenge, style: Type.display.copyWith(color: ink, fontSize: 30)),
              ),
              Halves(size: 52, align: (score ?? 300) / 1000, top: ink, bottom: Colors.white),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            MaterialLocalizations.of(context).formatMediumDate(now),
            style: Type.label.copyWith(color: ink.withValues(alpha: .8)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 162,
                  child: Row(
                    children: [
                      for (final g in games)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GameIcon(g, size: 46, color: ink, ink: s.accent),
                        ),
                    ],
                  ),
                ),
                if (score == null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(16)),
                    child: Text(l.play, style: Type.button.copyWith(color: Colors.white)),
                  )
                else
                  Text('$score', style: Type.score.copyWith(fontSize: 42, color: ink)),
              ],
            ),
          ),
          if (score != null) ...[const SizedBox(height: 12), _Countdown(ink: ink)],
        ],
      ),
    );
  }
}

/// Time to the next daily challenge.
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown({required this.ink});
  final Color ink;
  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
  late final Timer _t;
  final int _day = dayNumber(clock.now());

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      if (dayNumber(clock.now()) != _day) ref.read(progressProvider.notifier).refresh();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = clock.now();
    final left = DateTime(now.year, now.month, now.day + 1).difference(now);
    return Text(
      context.l.nextIn('${left.inHours}:${(left.inMinutes % 60).toString().padLeft(2, '0')}'),
      style: Type.label.copyWith(color: widget.ink.withValues(alpha: .8)),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    this.icon,
    this.mark,
    this.value,
    this.trailing = Icons.chevron_right_rounded,
    this.onTap,
  });
  final String title, subtitle;
  final IconData? icon;
  final Widget? mark;
  final String? value;
  final IconData trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.sw;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      label: '$title. $subtitle',
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Center(child: mark ?? Icon(icon, size: 27, color: s.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Type.heading),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Type.label.copyWith(color: s.muted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (value != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(value!, style: Type.title),
            ),
          const SizedBox(width: 6),
          Icon(trailing, color: s.muted, size: 22),
        ],
      ),
    );
  }
}
