import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

extension ContextX on BuildContext {
  Sw get sw => Sw.of(this);
  AppLocalizations get l => AppLocalizations.of(this);
}

/// Pressable base: shrinks slightly under the finger.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.child, this.label, this.selected});
  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.label != null ? widget.onTap : null,
    child: FocusableActionDetector(
      enabled: widget.onTap != null,
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .97 : 1,
          duration: const Duration(milliseconds: 90),
          child: widget.child,
        ),
      ),
    ),
  );
}

enum Tone { primary, quiet, outline }

class SwButton extends StatelessWidget {
  const SwButton(
    this.text, {
    super.key,
    required this.onTap,
    this.icon,
    this.tone = Tone.primary,
    this.busy = false,
  });
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final Tone tone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final s = context.sw;
    final off = onTap == null || busy;
    final fg = tone == Tone.primary ? Sw.onAccent : s.ink;
    return Pressable(
      onTap: off ? null : onTap,
      child: Opacity(
        opacity: off ? .5 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: switch (tone) {
              Tone.primary => s.accent,
              Tone.quiet => s.raised,
              Tone.outline => null,
            },
            border: tone == Tone.outline ? Border.all(color: s.line, width: 2) : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
              else if (icon != null)
                Icon(icon, size: 21, color: fg),
              if (busy || icon != null) const SizedBox(width: 10),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Type.button.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(18),
    this.label,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsets padding;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.sw.surface,
        borderRadius: BorderRadius.circular(Sw.r),
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, label: label, child: box);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(text, style: Type.title.copyWith(fontSize: 20))),
        ),
        ?trailing,
      ],
    ),
  );
}

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {super.key, required this.label, required this.onTap, this.plain = false});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool plain;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Pressable(
      onTap: onTap,
      label: label,
      child: Container(
        width: 48,
        height: 48,
        decoration: plain ? null : BoxDecoration(color: context.sw.surface, shape: BoxShape.circle),
        child: Icon(icon, size: 23, color: context.sw.ink),
      ),
    ),
  );
}

/// Standard sub-page: back button, title and a scrolling column that stays
/// readable on tablets.
class SwPage extends StatelessWidget {
  const SwPage({super.key, required this.title, required this.children, this.footer, this.trailing});
  final String title;
  final List<Widget> children;
  final Widget? footer, trailing;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                RoundIcon(
                  Icons.arrow_back_rounded,
                  plain: true,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Semantics(header: true, child: Text(title, style: Type.title)),
                ),
                ?trailing,
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Sw.page, 8, Sw.page, 28),
              children: [for (final c in children) Narrow(SizedBox(width: double.infinity, child: c))],
            ),
          ),
          if (footer != null)
            Padding(padding: const EdgeInsets.fromLTRB(Sw.page, 8, Sw.page, 16), child: Narrow(footer!)),
        ],
      ),
    ),
  );
}

class Narrow extends StatelessWidget {
  const Narrow(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: Sw.maxWidth),
      child: child,
    ),
  );
}

void toast(BuildContext c, String text) => ScaffoldMessenger.of(c)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<T?> push<T>(BuildContext c, Widget page) =>
    Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => page));

/// True when the system or the in-app switch asks for less motion.
bool calmMotion(BuildContext c, bool setting) => setting || MediaQuery.disableAnimationsOf(c);
