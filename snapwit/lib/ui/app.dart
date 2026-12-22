import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_state.dart';
import '../core/challenge_code.dart';
import '../core/env.dart';
import '../games/catalog.dart';
import '../l10n/app_localizations.dart';
import 'run_plan.dart';
import 'screens/game_screen.dart';
import 'screens/games_screen.dart';
import 'screens/home_screen.dart';
import 'screens/stats_screen.dart';
import 'theme.dart';
import 'widgets/kit.dart';
import 'widgets/marks.dart';

class SnapwitApp extends ConsumerWidget {
  const SnapwitApp({super.key, this.home, this.navigatorKey});

  /// Replaces the shell in tests and in the media renderer.
  final Widget? home;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(settingsProvider);
    return MaterialApp(
      title: 'Snapwit',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Sw.make(dark: false, skin: v.skin)),
      darkTheme: buildTheme(Sw.make(dark: true, skin: v.skin)),
      themeMode: v.theme,
      themeAnimationDuration: Duration.zero,
      locale: v.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
          child: MediaQuery.withClampedTextScaling(
            // Text grows up to 160%; boards and keypads use their own fixed scale.
            maxScaleFactor: 1.6,
            child: child!,
          ),
        );
      },
      home: home ?? const Shell(),
    );
  }
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key, this.tab = 0});
  final int tab;
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> with WidgetsBindingObserver {
  late int tab = widget.tab;
  StreamSubscription<Uri>? _links;
  DateTime? _left;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterStart());
  }

  void _afterStart() {
    try {
      _links = AppLinks().uriLinkStream.listen(_openLink, onError: (_) {});
    } catch (_) {}
    _privacy();
  }

  void _privacy() => unawaited(ref.read(servicesProvider).startPrivacySensitive(ref.read(settingsProvider)));

  void _openLink(Uri u) {
    if (!mounted || !(u.scheme == 'snapwit' || u.host == Env.siteHost)) return;
    final c = ChallengeCode.fromUri(u);
    if (c == null) {
      if (u.pathSegments.contains('c') || u.host == 'c') toast(context, context.l.badCode);
      return;
    }
    ref.read(servicesProvider).telemetry.log('challenge_opened', {
      'game': c.game?.name ?? 'mix',
      'via': 'link',
    });
    Navigator.of(context).popUntil((r) => r.isFirst);
    unawaited(push<void>(context, GameScreen(RunPlan.challenge(c))));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) _left = clock.now();
    if (s == AppLifecycleState.resumed) {
      final sv = ref.read(servicesProvider);
      ref.read(progressProvider.notifier).refresh();
      if (_left case final t? when clock.now().difference(t).inMinutes >= 30) {
        final n = sv.store.get('session', 1) + 1;
        unawaited(sv.store.set('session', n));
        sv.ads.policy.session = n;
        sv.ads.preload();
      }
      // Picks up refunds, and purchases approved while the app was away.
      if (sv.billing.available) unawaited(sv.billing.refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_links?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider);
    final first = ref.watch(progressProvider).runs.isEmpty;
    // Consent waits for the first finished game, then shows on return to home.
    ref.listen(
      progressProvider,
      (_, _) => WidgetsBinding.instance.addPostFrameCallback((_) => _whenVisible()),
    );
    if (first) return const Scaffold(body: SafeArea(child: _Welcome()));
    final l = context.l, s = context.sw;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (tab) {
          0 => const HomeScreen(),
          1 => const GamesScreen(),
          _ => const StatsScreen(),
        },
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: s.surface,
          border: Border(top: BorderSide(color: s.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (final (i, icon, text) in [
                  (0, Icons.play_circle_outline_rounded, l.play),
                  (1, Icons.grid_view_rounded, l.training),
                  (2, Icons.bar_chart_rounded, l.stats),
                ])
                  Expanded(
                    child: Pressable(
                      label: text,
                      selected: tab == i,
                      onTap: () => setState(() => tab = i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
                            decoration: BoxDecoration(
                              color: tab == i ? s.accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(icon, size: 24, color: tab == i ? Sw.onAccent : s.muted),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            text,
                            maxLines: 1,
                            textScaler: TextScaler.noScaling,
                            style: Type.label.copyWith(fontSize: 12, color: tab == i ? s.ink : s.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Never put a consent form on top of a running game or a result.
  void _whenVisible() {
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      _privacy();
    } else {
      unawaited(Future<void>.delayed(const Duration(seconds: 1), _whenVisible));
    }
  }
}

/// First launch: one sentence, one button, straight into a game.
class _Welcome extends StatelessWidget {
  const _Welcome();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Narrow(
        LayoutBuilder(
          builder: (_, b) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: b.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Halves(size: 24, align: .4),
                      const SizedBox(width: 4),
                      Text('Snapwit', style: Type.title),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        const _Breathing(),
                        const SizedBox(height: 44),
                        Text(
                          l.welcomeTitle,
                          textAlign: TextAlign.center,
                          style: Type.display.copyWith(fontSize: 38),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l.hReaction,
                          textAlign: TextAlign.center,
                          style: Type.body.copyWith(fontSize: 17, color: context.sw.muted),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: SwButton(
                      l.start,
                      icon: Icons.play_arrow_rounded,
                      onTap: () =>
                          push<void>(context, GameScreen(RunPlan.quick(GameId.reaction), skipIntro: true)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mark sliding apart and snapping together: the first game in miniature.
class _Breathing extends StatefulWidget {
  const _Breathing();
  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      c.value = .3;
    } else if (!c.isAnimating) {
      unawaited(c.repeat());
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, _) => Halves(
      size: 190,
      align: c.value < .55
          ? 0
          : (c.value < .6 ? (c.value - .55) / .05 : (c.value < .9 ? 1 : (1 - c.value) * 10)),
    ),
  );
}
