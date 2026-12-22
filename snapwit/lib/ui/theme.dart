import 'package:material_ui/material_ui.dart';

import '../games/catalog.dart';

/// Accent color sets. The first is free; the rest come with Premium or can
/// be unlocked one by one with a rewarded ad.
enum Skin {
  sun(Color(0xFFFFC533)),
  ember(Color(0xFFFF7A33)),
  reef(Color(0xFF16C2A3)),
  iris(Color(0xFF9B8CFF)),
  rose(Color(0xFFFF7FAE));

  const Skin(this.color);
  final Color color;
}

/// Six game colors. They differ in lightness as well as hue; the "color
/// symbols" setting adds a shape to each for players who need it.
const kGameColors = [
  Color(0xFFFF6B3D), // orange
  Color(0xFF4F7BFF), // blue
  Color(0xFF14B88F), // green
  Color(0xFFEBA900), // yellow, dark enough to read on white
  Color(0xFFFF7FB8), // pink
  Color(0xFF8C5CE0), // violet
];

extension SkillColor on Skill {
  Color get color => switch (this) {
    Skill.speed => const Color(0xFFFF7A33),
    Skill.memory => const Color(0xFF6C8CFF),
    Skill.focus => const Color(0xFF16C2A3),
    Skill.logic => const Color(0xFFFFC533),
    Skill.precision => const Color(0xFFFF7FAE),
  };
}

/// Design tokens.
@immutable
class Sw extends ThemeExtension<Sw> {
  const Sw({
    required this.bg,
    required this.surface,
    required this.raised,
    required this.cell,
    required this.line,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.good,
    required this.bad,
    required this.dark,
  });

  /// [cell] is an empty, tappable square: it must stand out from [bg].
  final Color bg, surface, raised, cell, line, ink, muted, accent, good, bad;
  final bool dark;

  /// Text and icons on accent or skill colors, in both themes.
  static const onAccent = Color(0xFF131A2A);

  static const r = 20.0, rSmall = 12.0, gap = 16.0, page = 20.0, maxWidth = 560.0;

  static Sw of(BuildContext c) => Theme.of(c).extension<Sw>()!;

  static Sw make({required bool dark, required Skin skin}) => dark
      ? Sw(
          bg: const Color(0xFF0F1523),
          surface: const Color(0xFF1A2236),
          raised: const Color(0xFF2B3652),
          cell: const Color(0xFF34415F),
          line: const Color(0xFF313D5A),
          ink: const Color(0xFFF4F6FB),
          muted: const Color(0xFFA3AEC6),
          accent: skin.color,
          good: const Color(0xFF2FD3A5),
          bad: const Color(0xFFFF6B6B),
          dark: true,
        )
      : Sw(
          bg: const Color(0xFFEDF0F6),
          surface: const Color(0xFFFFFFFF),
          raised: const Color(0xFFDFE5F0),
          cell: const Color(0xFFCFD8E9),
          line: const Color(0xFFCCD4E3),
          ink: const Color(0xFF131A2A),
          muted: const Color(0xFF55607A),
          accent: skin.color,
          good: const Color(0xFF0B8462),
          bad: const Color(0xFFC93434),
          dark: false,
        );

  @override
  Sw copyWith() => this;
  @override
  Sw lerp(Sw? o, double t) => t < .5 || o == null ? this : o;
}

/// One variable family, two voices: wide and heavy for scores and titles,
/// normal width for reading.
abstract final class Type {
  static TextStyle _t(double size, double wght, double wdth, double height, [double spacing = 0]) =>
      TextStyle(
        fontFamily: 'Archivo',
        fontSize: size,
        height: height,
        letterSpacing: spacing,
        fontWeight: FontWeight.values[(wght / 100).round().clamp(1, 9) - 1],
        fontVariations: [FontVariation('wght', wght), FontVariation('wdth', wdth)],
      );

  static final score = _t(72, 850, 118, 1, -2).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  static final display = _t(34, 820, 114, 1.08, -.6);
  static final title = _t(23, 780, 110, 1.15, -.3);
  static final heading = _t(17, 720, 104, 1.25);
  static final body = _t(15.5, 460, 100, 1.45);
  static final label = _t(13.5, 600, 100, 1.3);
  static final button = _t(17, 740, 106, 1.2);
}

ThemeData buildTheme(Sw s) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: s.accent,
        brightness: s.dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: s.accent,
        onPrimary: Sw.onAccent,
        surface: s.surface,
        onSurface: s.ink,
        onSurfaceVariant: s.muted,
        outline: s.line,
        error: s.bad,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: s.bg,
    fontFamily: 'Archivo',
    extensions: [s],
    textTheme: TextTheme(
      bodyLarge: Type.body,
      bodyMedium: Type.body,
      titleMedium: Type.heading,
      labelLarge: Type.button,
    ).apply(bodyColor: s.ink, displayColor: s.ink),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (v) => v.contains(WidgetState.selected) ? Sw.onAccent : s.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (v) => v.contains(WidgetState.selected) ? s.accent : s.raised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (v) => v.contains(WidgetState.selected) ? s.accent : s.muted,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: s.ink,
      contentTextStyle: Type.label.copyWith(color: s.bg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sw.rSmall)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: PredictiveBackPageTransitionsBuilder()},
    ),
  );
}
