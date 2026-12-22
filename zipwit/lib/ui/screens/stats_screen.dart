import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../data/progress.dart';
import '../../data/store.dart';
import '../../games/catalog.dart';
import '../../games/engine.dart';
import '../names.dart';
import '../theme.dart';
import '../widgets/banner_slot.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'premium_screen.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});
  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  GameId? game;
  static const freeHistoryDays = 7;

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = context.sw;
    final p = ref.watch(progressProvider);
    final premium = ref.watch(servicesProvider).premium;
    final since = clock.now().subtract(const Duration(days: freeHistoryDays));
    final history = p.runs.reversed
        .where((r) => premium || r.at.isAfter(since))
        .take(premium ? 200 : 25)
        .toList();
    final playedGames = GameId.values.where(p.played).toList();
    final chart = game ?? (playedGames.isEmpty ? null : playedGames.first);

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sw.page, 18, Sw.page, 28),
      children: [
        Narrow(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(l.brainScore, style: Type.heading.copyWith(color: s.muted)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text('${p.brainScore}', style: Type.score),
                                Text(' /1000', style: Type.title.copyWith(color: s.muted)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Halves(size: 70, align: p.brainScore / 1000),
                      ],
                    ),
                    const SizedBox(height: 18),
                    for (final k in Skill.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Semantics(
                          label: '${l.skill(k)} ${p.skill(k)}',
                          excludeSemantics: true,
                          child: Row(
                            children: [
                              SizedBox(width: 104, child: Text(l.skill(k), style: Type.label)),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    minHeight: 10,
                                    value: p.skill(k) / 1000,
                                    color: k.color,
                                    backgroundColor: s.raised,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 44,
                                child: Text('${p.skill(k)}', textAlign: TextAlign.end, style: Type.label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      l.brainScoreNote,
                      style: Type.label.copyWith(color: s.muted, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SectionTitle(
                l.activity,
                trailing: Text(l.streakDays(p.streak), style: Type.label.copyWith(color: s.muted)),
              ),
              Panel(child: _Calendar(p)),
              const BannerSlot(),
              SectionTitle(l.progressTitle),
              if (chart == null)
                _Empty(l.statsEmpty)
              else if (premium)
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final g in playedGames)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Pressable(
                                  label: l.game(g),
                                  selected: g == chart,
                                  onTap: () => setState(() => game = g),
                                  child: Opacity(opacity: g == chart ? 1 : .4, child: GameIcon(g, size: 46)),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Trend(p.runs.where((r) => r.game == chart.name).toList(), chart),
                    ],
                  ),
                )
              else
                Panel(
                  onTap: () => push<void>(context, const PremiumScreen()),
                  label: l.advancedStats,
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded),
                      const SizedBox(width: 14),
                      Expanded(child: Text(l.advancedStats, style: Type.body)),
                      Icon(Icons.chevron_right_rounded, color: s.muted),
                    ],
                  ),
                ),
              SectionTitle(
                l.achievements,
                trailing: Text(
                  '${p.reached.length}/${Achievement.values.length}',
                  style: Type.label.copyWith(color: s.muted),
                ),
              ),
              Panel(
                child: Column(
                  children: [
                    for (final a in Achievement.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Halves(
                              size: 20,
                              align: p.reached.contains(a) ? 1 : 0,
                              top: p.reached.contains(a) ? s.accent : s.raised,
                              bottom: p.reached.contains(a) ? s.accent : s.raised,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l.achievement(a),
                                style: Type.body.copyWith(color: p.reached.contains(a) ? s.ink : s.muted),
                              ),
                            ),
                            if (p.reached.contains(a))
                              Icon(Icons.check_rounded, size: 20, semanticLabel: l.unlocked),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SectionTitle(l.history),
              if (history.isEmpty)
                _Empty(l.statsEmpty)
              else
                Panel(
                  child: Column(
                    children: [
                      for (final r in history)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              if (GameId.values.asNameMap()[r.game] case final g?)
                                GameIcon(g, size: 32)
                              else
                                const SizedBox(width: 32, child: Center(child: Halves(size: 20))),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.runName(r.game), style: Type.label),
                                    Text(
                                      _when(context, r),
                                      style: Type.label.copyWith(color: s.muted, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              if (r.game != 'duel') Text('${r.score}', style: Type.heading),
                            ],
                          ),
                        ),
                      if (!premium && p.runs.any((r) => !r.at.isAfter(since)))
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            l.historyLimit(freeHistoryDays),
                            style: Type.label.copyWith(color: s.muted),
                          ),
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

  static String _when(BuildContext c, Run r) {
    final m = MaterialLocalizations.of(c);
    return '${m.formatShortMonthDay(r.at)}, ${m.formatTimeOfDay(TimeOfDay.fromDateTime(r.at), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(c))}';
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      children: [
        const SizedBox(height: 8),
        Halves(size: 40, align: 0, top: context.sw.raised, bottom: context.sw.raised),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Type.body.copyWith(color: context.sw.muted),
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

/// Last five weeks, one square per day; stronger color means more games.
class _Calendar extends StatelessWidget {
  const _Calendar(this.p);
  final Progress p;

  @override
  Widget build(BuildContext context) {
    final s = context.sw, m = MaterialLocalizations.of(context);
    final now = clock.now(), today = dayNumber(now);
    final first = m.firstDayOfWeekIndex; // 0 = Sunday
    final col = (now.weekday % 7 - first) % 7;
    final start = today - col - 28;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    m.narrowWeekdays[(first + i) % 7],
                    style: Type.label.copyWith(color: s.muted, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var w = 0; w < 5; w++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Builder(
                    builder: (_) {
                      final day = start + w * 7 + i;
                      final n = p.gamesPerDay[day] ?? 0;
                      final date = DateTime.utc(1970).add(Duration(days: day));
                      final future = day > today;
                      final filled = Color.lerp(s.raised, s.accent, (.45 + n / 12).clamp(0, 1))!;
                      return Container(
                        height: 38,
                        margin: const EdgeInsets.all(2.5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: future
                              ? Colors.transparent
                              : n == 0
                              ? s.raised.withValues(alpha: .55)
                              : filled,
                          borderRadius: BorderRadius.circular(9),
                          border: day == today ? Border.all(color: s.ink, width: 2) : null,
                        ),
                        child: Text(
                          '${date.day}',
                          textScaler: TextScaler.noScaling,
                          style: Type.label.copyWith(
                            fontSize: 12.5,
                            color: future
                                ? s.line
                                : (n > 0 ? (filled.computeLuminance() > .18 ? Sw.onAccent : s.ink) : s.muted),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend(this.runs, this.game);
  final List<Run> runs;
  final GameId game;

  @override
  Widget build(BuildContext context) {
    final s = context.sw, l = context.l;
    final last = runs.length > 30 ? runs.sublist(runs.length - 30) : runs;
    final mean = last.isEmpty ? 0 : (last.fold<int>(0, (a, r) => a + r.score) / last.length).round();
    final ms = last.map((r) => r.meanMs).nonNulls.toList();
    final best = last.fold<int>(0, (a, r) => math.max(a, r.score));
    Widget cell(String k, String v) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(v, style: Type.title),
          Text(k, style: Type.label.copyWith(color: s.muted, fontSize: 12.5)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.game(game), style: Type.heading),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(last.map((r) => r.score).toList(), kGames[game]!.skill.color, s),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            cell(l.best, '$best'),
            cell(l.average, '$mean'),
            if (ms.isNotEmpty && game != GameId.rhythm)
              cell(l.time, '${ms.reduce((a, b) => a + b) ~/ ms.length} ms'),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.v, this.color, this.s);
  final List<int> v;
  final Color color;
  final Sw s;

  @override
  void paint(Canvas c, Size z) {
    const left = 34.0;
    for (final y in const [0, 500, 1000]) {
      final dy = z.height - 6 - (z.height - 12) * y / 1000;
      c.drawLine(Offset(left, dy), Offset(z.width, dy), Paint()..color = s.line);
      final t = TextPainter(
        text: TextSpan(
          text: '$y',
          style: Type.label.copyWith(fontSize: 11, color: s.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, Offset(0, dy - t.height / 2));
    }
    if (v.isEmpty) return;
    Offset at(int i) => Offset(
      v.length == 1 ? (z.width + left) / 2 : left + 6 + (z.width - left - 12) * i / (v.length - 1),
      z.height - 6 - (z.height - 12) * v[i] / 1000,
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < v.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    for (var i = 0; i < v.length; i++) {
      c.drawCircle(at(i), i == v.length - 1 ? 6 : 3.2, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter o) => true;
}
