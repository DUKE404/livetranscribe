import 'package:material_ui/material_ui.dart';

import '../../games/catalog.dart';
import '../names.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'duel_screen.dart';

class DuelSetup extends StatefulWidget {
  const DuelSetup({super.key});
  @override
  State<DuelSetup> createState() => _DuelSetupState();
}

class _DuelSetupState extends State<DuelSetup> {
  GameId? game;

  @override
  Widget build(BuildContext context) => SwPage(
    title: context.l.modeDuel,
    footer: SizedBox(
      width: double.infinity,
      child: SwButton(
        context.l.start,
        icon: Icons.play_arrow_rounded,
        onTap: () => push<void>(context, DuelScreen(only: game)),
      ),
    ),
    children: [
      Text(context.l.duelHow, style: Type.body.copyWith(fontSize: 16.5)),
      const SizedBox(height: 18),
      for (final g in [null, ...kDuelPool])
        PickRow(
          game: g,
          title: g == null ? context.l.allGames : context.l.game(g),
          selected: game == g,
          onTap: () => setState(() => game = g),
        ),
    ],
  );
}

class PickRow extends StatelessWidget {
  const PickRow({
    super.key,
    required this.game,
    required this.title,
    required this.selected,
    required this.onTap,
  });
  final GameId? game;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Pressable(
      onTap: onTap,
      label: title,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: context.sw.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? context.sw.accent : context.sw.surface, width: 3),
        ),
        child: Row(
          children: [
            if (game == null)
              const SizedBox(width: 44, height: 44, child: Center(child: Halves(size: 28)))
            else
              GameIcon(game!, size: 44),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: Type.heading)),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? context.sw.ink : context.sw.line,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    ),
  );
}
