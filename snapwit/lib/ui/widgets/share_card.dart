import 'package:material_ui/material_ui.dart';

import '../../core/env.dart';
import '../../games/catalog.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import 'kit.dart';
import 'marks.dart';

/// The image people post. Laid out at 360 logical pixels wide and exported
/// at 3x, i.e. 1080x1920 or 1080x1080.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.summary, required this.code, required this.tall});
  final RunSummary summary;
  final String? code;
  final bool tall;

  static const width = 360.0;
  double get height => tall ? 640 : 360;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = summary.plan;
    final color = summary.impossible
        ? const Color(0xFFFF6B6B)
        : p.mix
        ? Skin.sun.color
        : kGames[p.single]!.skill.color;
    const ink = Sw.onAccent;
    final title = summary.impossible ? l.modeImpossible : (p.mix ? l.modeMix : l.game(p.single!));
    final gauge = tall ? 186.0 : 104.0;

    final score = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${summary.score}',
          style: Type.score.copyWith(fontSize: tall ? 104 : 74, color: ink, letterSpacing: -4, height: .95),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: tall ? 12 : 8, left: 5),
          child: Text(
            summary.impossible ? l.inARow : '/1000',
            style: Type.title.copyWith(color: ink.withValues(alpha: .7), fontSize: tall ? 24 : 18),
          ),
        ),
      ],
    );

    final footer = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.canYouBeatMe,
                maxLines: 2,
                style: Type.title.copyWith(color: ink, fontSize: tall ? 27 : 18),
              ),
              const SizedBox(height: 3),
              Text(
                Env.siteHost,
                style: Type.label.copyWith(color: ink.withValues(alpha: .75), fontSize: 12.5),
              ),
            ],
          ),
        ),
        if (code != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12)),
            child: Text(
              code!,
              style: Type.heading.copyWith(color: color, letterSpacing: .5, fontSize: tall ? 19 : 16),
            ),
          ),
      ],
    );

    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        height: height,
        color: color,
        padding: tall ? const EdgeInsets.fromLTRB(28, 52, 28, 52) : const EdgeInsets.fromLTRB(24, 22, 24, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Halves(size: 22, align: .4, top: ink, bottom: ink),
                const SizedBox(width: 6),
                Text('Snapwit', style: Type.heading.copyWith(color: ink, fontSize: 19)),
                const Spacer(),
                if (!summary.impossible && !p.mix) GameIcon(p.single!, size: 36, color: ink, ink: color),
              ],
            ),
            if (tall) ...[
              const Spacer(),
              Center(
                child: Halves(size: gauge, align: _align, top: Colors.white, bottom: ink),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(title, style: Type.display.copyWith(color: ink, fontSize: 30)),
              ),
              const SizedBox(height: 6),
              FittedBox(fit: BoxFit.scaleDown, child: score),
              const SizedBox(height: 14),
              MarkStrip(summary.marks, on: ink, off: ink.withValues(alpha: .22)),
              const SizedBox(height: 24),
            ] else ...[
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(title, style: Type.title.copyWith(color: ink)),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(fit: BoxFit.scaleDown, child: score),
                      ],
                    ),
                  ),
                  Halves(size: gauge * .8, align: _align, top: Colors.white, bottom: ink),
                ],
              ),
              const SizedBox(height: 12),
              MarkStrip(summary.marks, on: ink, off: ink.withValues(alpha: .22)),
              const Spacer(),
            ],
            footer,
          ],
        ),
      ),
    );
  }

  double get _align => summary.impossible ? (summary.score / 25).clamp(0, 1) : summary.score / 1000;
}

/// One bar per round; its height shows how well the round went.
class MarkStrip extends StatelessWidget {
  const MarkStrip(this.marks, {super.key, required this.on, required this.off});
  final List<double> marks;
  final Color on, off;

  @override
  Widget build(BuildContext context) {
    // The most recent 40 rounds are plenty to recognise a run by.
    final m = marks.length > 40 ? marks.sublist(marks.length - 40) : marks;
    return SizedBox(
      height: 26,
      child: LayoutBuilder(
        builder: (_, b) {
          final w = (b.maxWidth / m.length.clamp(1, 40)).clamp(3.0, 22.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final q in m)
                Container(
                  width: w - 3,
                  height: 6 + 20 * q,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(color: q > .5 ? on : off, borderRadius: BorderRadius.circular(3)),
                ),
            ],
          );
        },
      ),
    );
  }
}
