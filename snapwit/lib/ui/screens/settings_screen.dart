import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_state.dart';
import '../../core/env.dart';
import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import 'home_screen.dart';
import 'premium_screen.dart';

const _languages = {
  'en': 'English',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'it': 'Italiano',
  'pl': 'Polski',
  'pt': 'Português (Brasil)',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static Future<void> _open(BuildContext c, Uri u) async {
    var ok = false;
    try {
      ok = await launchUrl(u, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && c.mounted) toast(c, c.l.cannotOpen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, s = context.sw;
    final v = ref.watch(settingsProvider), n = ref.read(settingsProvider.notifier);
    final sv = ref.watch(servicesProvider);

    Widget toggle(String t, String? sub, bool on, Settings Function(Settings, bool) f) => MergeSemantics(
      child: InkWell(
        onTap: () => n.update((x) => f(x, !on)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t, style: Type.body),
                    if (sub != null)
                      Text(
                        sub,
                        style: Type.label.copyWith(color: s.muted, fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(value: on, onChanged: (x) => n.update((o) => f(o, x))),
            ],
          ),
        ),
      ),
    );
    Widget link(String t, VoidCallback f, {IconData icon = Icons.chevron_right_rounded}) => Pressable(
      onTap: f,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(child: Text(t, style: Type.body)),
            Icon(icon, size: 21, color: s.muted),
          ],
        ),
      ),
    );

    return SwPage(
      title: l.settings,
      children: [
        if (!sv.premiumOwned)
          Panel(
            color: s.accent,
            label: l.premium,
            onTap: () => push<void>(context, const PremiumScreen()),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.premium, style: Type.title.copyWith(color: Sw.onAccent)),
                      Text(l.premiumSub, style: Type.label.copyWith(color: Sw.onAccent)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Sw.onAccent),
              ],
            ),
          ),
        SectionTitle(l.appearance),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (final (m, t) in [
                    (ThemeMode.system, l.themeSystem),
                    (ThemeMode.light, l.themeLight),
                    (ThemeMode.dark, l.themeDark),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Pressable(
                          label: t,
                          selected: v.theme == m,
                          onTap: () => n.update((x) => x.copy(theme: m)),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.all(6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: v.theme == m ? s.accent : s.raised,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              t,
                              textAlign: TextAlign.center,
                              style: Type.label.copyWith(color: v.theme == m ? Sw.onAccent : s.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(l.accentColor, style: Type.body),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final (i, k) in Skin.values.indexed)
                    Pressable(
                      label: '${l.accentColor} ${i + 1}',
                      selected: v.skin == k,
                      onTap: () async {
                        if (!sv.skinUnlocked(k)) {
                          final watch = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              backgroundColor: s.surface,
                              title: Text(l.unlockColor, style: Type.title),
                              content: Text(l.unlockColorBody, style: Type.body),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c, false),
                                  child: Text(l.premium, style: Type.label.copyWith(color: s.ink)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(c, true),
                                  child: Text(l.watchAd, style: Type.label.copyWith(color: s.ink)),
                                ),
                              ],
                            ),
                          );
                          if (watch == null || !context.mounted) return;
                          if (!watch) return push<void>(context, const PremiumScreen());
                          if (!await watchForReward(context, ref, Reward.skin, skin: k.name)) return;
                        }
                        n.update((x) => x.copy(skin: k));
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: k.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: v.skin == k ? s.ink : k.color, width: 4),
                        ),
                        child: sv.skinUnlocked(k)
                            ? (v.skin == k ? const Icon(Icons.check_rounded, color: Sw.onAccent) : null)
                            : const Icon(Icons.lock_outline_rounded, size: 19, color: Sw.onAccent),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Text(l.language, style: Type.body)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: v.locale?.languageCode ?? '',
                    underline: const SizedBox(),
                    dropdownColor: s.surface,
                    style: Type.label.copyWith(color: s.ink),
                    items: [
                      DropdownMenuItem(value: '', child: Text(l.themeSystem)),
                      for (final e in _languages.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (c) => n.update(
                      (x) => x.copy(
                        locale: () => c == null || c.isEmpty
                            ? null
                            : AppLocalizations.supportedLocales.firstWhere((o) => o.languageCode == c),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionTitle(l.playing),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: [
              toggle(l.sound, null, v.sound, (x, o) => x.copy(sound: o)),
              toggle(l.haptics, null, v.haptics, (x, o) => x.copy(haptics: o)),
              toggle(l.colorSymbols, l.colorSymbolsSub, v.symbols, (x, o) => x.copy(symbols: o)),
              toggle(l.calm, l.calmSub, v.calm, (x, o) => x.copy(calm: o)),
            ],
          ),
        ),
        SectionTitle(l.privacy),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: [
              toggle(l.analytics, l.analyticsSub, v.analytics, (x, o) => x.copy(analytics: o)),
              ListenableBuilder(
                listenable: sv.ads,
                builder: (_, _) => sv.ads.privacyOptionsRequired
                    ? link(l.adChoices, () async {
                        await sv.ads.showPrivacyOptions();
                        await sv.applyAnalytics(ref.read(settingsProvider));
                      })
                    : const SizedBox(),
              ),
              link(
                l.privacyPolicy,
                () => _open(context, Env.page('/privacy')),
                icon: Icons.open_in_new_rounded,
              ),
              link(l.terms, () => _open(context, Env.page('/terms')), icon: Icons.open_in_new_rounded),
            ],
          ),
        ),
        SectionTitle(l.about),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: [
              link(l.restore, () => push<void>(context, const PremiumScreen())),
              link(l.support, () => _open(context, Env.page('/support')), icon: Icons.open_in_new_rounded),
              link(l.licenses, () => showLicensePage(context: context, applicationName: 'Snapwit')),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l.disclaimer,
          textAlign: TextAlign.center,
          style: Type.label.copyWith(color: s.muted, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        FutureBuilder(
          future: PackageInfo.fromPlatform(),
          builder: (_, i) => Text(
            i.hasData ? 'Snapwit ${i.data!.version} (${i.data!.buildNumber})' : '',
            textAlign: TextAlign.center,
            style: Type.label.copyWith(color: s.muted),
          ),
        ),
      ],
    );
  }
}
