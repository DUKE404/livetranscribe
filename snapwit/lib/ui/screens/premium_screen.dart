import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_state.dart';
import '../../core/env.dart';
import '../../services/billing.dart';
import '../theme.dart';
import '../widgets/kit.dart';
import '../widgets/marks.dart';
import 'home_screen.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});
  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  late final Services sv = ref.read(servicesProvider);
  late final Billing b = sv.billing;

  @override
  void initState() {
    super.initState();
    sv.telemetry.log('premium_viewed');
    b.notice = BillingNotice.none;
    if (b.products.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => b.refresh());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([b, sv.ads]),
    builder: (context, _) {
      final l = context.l, s = context.sw;
      final owned = sv.premiumOwned, noAds = b.owned.contains(Env.removeAdsSku);
      final note = switch (b.notice) {
        BillingNotice.none => null,
        BillingNotice.pending => l.buyPending,
        BillingNotice.cancelled => l.buyCancelled,
        BillingNotice.failed => l.buyFailed,
        BillingNotice.thanks => l.buyThanks,
        BillingNotice.restored => l.restored,
        BillingNotice.nothingToRestore => l.nothingToRestore,
        BillingNotice.offline => l.storeOffline,
      };
      Widget perk(IconData i, String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(i, size: 23),
            const SizedBox(width: 14),
            Expanded(child: Text(t, style: Type.body.copyWith(fontSize: 16))),
          ],
        ),
      );
      final price = b.price(Env.premiumSku), adsPrice = b.price(Env.removeAdsSku);
      return SwPage(
        title: l.premium,
        children: [
          const SizedBox(height: 12),
          Center(child: Halves(size: 104, align: owned ? 1 : .55)),
          const SizedBox(height: 22),
          Text(owned ? l.premiumActive : l.premiumTitle, textAlign: TextAlign.center, style: Type.display),
          const SizedBox(height: 18),
          Panel(
            child: Column(
              children: [
                perk(Icons.block_rounded, l.perkNoAds),
                perk(Icons.all_inclusive_rounded, l.perkModes),
                perk(Icons.insights_rounded, l.perkStats),
                perk(Icons.palette_outlined, l.perkColors),
                perk(Icons.history_rounded, l.perkHistory),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Semantics(
                liveRegion: true,
                child: Text(note, textAlign: TextAlign.center, style: Type.heading),
              ),
            ),
          if (!owned) ...[
            if (b.pending.contains(Env.premiumSku))
              SwButton(l.buyPending, tone: Tone.quiet, onTap: null)
            else
              SwButton(
                price == null ? l.premiumForever : '${l.premiumForever} · $price',
                busy: b.busy,
                onTap: price == null ? null : () => b.buy(Env.premiumSku),
              ),
            const SizedBox(height: 8),
            Text(
              price == null ? l.storeOffline : l.oneTime,
              textAlign: TextAlign.center,
              style: Type.label.copyWith(color: s.muted),
            ),
            const SizedBox(height: 14),
            if (!noAds)
              SwButton(
                adsPrice == null ? l.removeAds : '${l.removeAds} · $adsPrice',
                tone: Tone.outline,
                onTap: adsPrice == null || b.busy ? null : () => b.buy(Env.removeAdsSku),
              ),
            if (!noAds) const SizedBox(height: 10),
            if (sv.passActive)
              Text(
                l.passUntil(
                  MaterialLocalizations.of(context).formatTimeOfDay(
                    TimeOfDay.fromDateTime(sv.passUntil),
                    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                  ),
                ),
                textAlign: TextAlign.center,
                style: Type.heading,
              )
            else
              SwButton(
                l.tryPremium(sv.params.rewardPremiumMinutes),
                tone: Tone.quiet,
                icon: Icons.smart_display_outlined,
                onTap: () async {
                  if (await watchForReward(context, ref, Reward.pass) && mounted) setState(() {});
                },
              ),
            const SizedBox(height: 10),
          ],
          Center(
            child: TextButton(
              onPressed: b.busy ? null : b.restore,
              child: Text(
                l.restore,
                style: Type.label.copyWith(color: s.ink, decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      );
    },
  );
}
