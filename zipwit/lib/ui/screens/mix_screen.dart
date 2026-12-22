import 'package:material_ui/material_ui.dart';

import '../../games/catalog.dart';
import '../names.dart';
import '../run_plan.dart';
import '../widgets/kit.dart';
import 'duel_setup.dart';
import 'game_screen.dart';

/// Premium: any selection of games, or the full marathon of fifteen.
class MixScreen extends StatefulWidget {
  const MixScreen({super.key});
  @override
  State<MixScreen> createState() => _MixScreenState();
}

class _MixScreenState extends State<MixScreen> {
  final picked = <GameId>[];

  void _start(List<GameId> g) => push<void>(context, GameScreen(RunPlan.custom(g)));

  @override
  Widget build(BuildContext context) => SwPage(
    title: context.l.customMix,
    footer: Row(
      children: [
        Expanded(
          child: SwButton(context.l.marathon, tone: Tone.quiet, onTap: () => _start(GameId.values.toList())),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SwButton(
            '${context.l.start} (${picked.length})',
            onTap: picked.length < 2 ? null : () => _start([...picked]),
          ),
        ),
      ],
    ),
    children: [
      Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(context.l.customMixHow)),
      for (final g in GameId.values)
        PickRow(
          game: g,
          title: context.l.game(g),
          selected: picked.contains(g),
          onTap: () => setState(() => picked.contains(g) ? picked.remove(g) : picked.add(g)),
        ),
    ],
  );
}
