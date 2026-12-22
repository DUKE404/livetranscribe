import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Shows where a [Pilot] touches the screen.
class GhostLayer extends StatefulWidget {
  const GhostLayer({super.key, required this.child, required this.touches});
  final Widget child;
  final ValueNotifier<Offset?> touches;

  @override
  State<GhostLayer> createState() => _GhostLayerState();
}

class _GhostLayerState extends State<GhostLayer> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  Offset? _at;

  @override
  void initState() {
    super.initState();
    widget.touches.addListener(_show);
  }

  void _show() {
    final g = widget.touches.value;
    final box = context.findRenderObject() as RenderBox?;
    if (g == null || box == null || !mounted) return;
    setState(() => _at = box.globalToLocal(g));
    c.forward(from: 0);
  }

  @override
  void dispose() {
    widget.touches.removeListener(_show);
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      if (_at != null)
        AnimatedBuilder(
          animation: c,
          builder: (_, _) => Positioned(
            left: _at!.dx - 26,
            top: _at!.dy - 26,
            child: IgnorePointer(
              child: Opacity(
                opacity: (1 - c.value).clamp(0, 1),
                child: Transform.scale(
                  scale: .7 + .5 * c.value,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Sw.of(context).ink.withValues(alpha: .35),
                      border: Border.all(color: Sw.of(context).ink, width: 3),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
