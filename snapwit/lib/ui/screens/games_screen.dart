import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../games/catalog.dart';
import '../names.dart';
import '../run_plan.dart';
import '../theme.dart';
import '../widgets/banner_slot.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'game_screen.dart';

/// All games by skill. Runs started here adapt to the player.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider), l = context.l, s = context.sw;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sw.page, 18, Sw.page, 28),
      children: [
        Narrow(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(l.training, style: Type.display)),
              const SizedBox(height: 6),
              Text(l.trainingSub, style: Type.body.copyWith(color: s.muted)),
              for (final (i, skill) in Skill.values.indexed) ...[
                SectionTitle(
                  l.skill(skill),
                  trailing: Text(
                    '${p.skill(skill)}',
                    style: Type.title.copyWith(fontSize: 20, color: s.muted),
                  ),
                ),
                for (final d in kGames.values.where((d) => d.skill == skill))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Panel(
                      padding: const EdgeInsets.all(12),
                      label: '${l.game(d.id)}. ${l.how(d.id)}',
                      onTap: () => push<void>(context, GameScreen(RunPlan.training(d.id))),
                      child: Row(
                        children: [
                          GameIcon(d.id, size: 52),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.game(d.id), style: Type.heading),
                                const SizedBox(height: 2),
                                Text(
                                  l.how(d.id),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Type.label.copyWith(color: s.muted, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (p.played(d.id))
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${p.best(d.id.name)}', style: Type.heading),
                                const SizedBox(height: 4),
                                Halves(
                                  size: 16,
                                  align: p.best(d.id.name) / 1000,
                                  top: skill.color,
                                  bottom: s.muted,
                                ),
                              ],
                            )
                          else
                            Text(l.newLabel, style: Type.label.copyWith(color: s.muted)),
                        ],
                      ),
                    ),
                  ),
                if (i == 1) const BannerSlot(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
