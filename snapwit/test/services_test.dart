import 'dart:io';

import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:snapwit/app_state.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:snapwit/core/env.dart';
import 'package:snapwit/data/progress.dart';
import 'package:snapwit/data/store.dart';
import 'package:snapwit/games/catalog.dart';
import 'package:snapwit/services/ad_policy.dart';
import 'package:snapwit/services/billing.dart';
import 'package:snapwit/services/remote_params.dart';
import 'package:snapwit/services/telemetry.dart';
import 'package:snapwit/ui/run_plan.dart';
import 'package:snapwit/ui/theme.dart';

import 'support/harness.dart';

Run r(String g, int score, DateTime at, {String mode = 'quick'}) =>
    Run(game: g, mode: mode, score: score, at: at);

class FakeIap implements InAppPurchase {
  final stream = StreamController<List<PurchaseDetails>>.broadcast();
  final completed = <String>[];
  bool available = true;
  @override
  Stream<List<PurchaseDetails>> get purchaseStream => stream.stream;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async => ProductDetailsResponse(
    productDetails: [
      for (final id in ids)
        ProductDetails(
          id: id,
          title: id,
          description: '',
          price: '19,99 zł',
          rawPrice: 19.99,
          currencyCode: 'PLN',
        ),
    ],
    notFoundIDs: [],
  );
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async => true;
  @override
  Future<void> completePurchase(PurchaseDetails p) async {
    completed.add(p.productID);
    p.pendingCompletePurchase = false;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

PurchaseDetails purchase(String sku, PurchaseStatus s) => PurchaseDetails(
  productID: sku,
  status: s,
  transactionDate: '0',
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: '',
    source: 'x',
  ),
)..pendingCompletePurchase = s == PurchaseStatus.purchased;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ad pacing', () {
    final t0 = DateTime(2027);
    AdPolicy policy({int session = 2, Map<String, Object> v = const {}}) =>
        AdPolicy(params: RemoteParams(v), session: session);
    void play(AdPolicy p, int n) => List.generate(n, (_) => p.gameFinished());

    test('nothing in the first session', () {
      final p = policy(session: 1);
      play(p, 50);
      expect(p.canShowInterstitial(t0, adFree: false), isFalse);
    });
    test('four games and 180 seconds apart', () {
      final p = policy();
      play(p, 3);
      expect(p.canShowInterstitial(t0, adFree: false), isFalse);
      play(p, 1);
      expect(p.canShowInterstitial(t0, adFree: false), isTrue);
      p.fullScreenAdShown(t0);
      play(p, 4);
      expect(p.canShowInterstitial(t0.add(const Duration(seconds: 179)), adFree: false), isFalse);
      expect(p.canShowInterstitial(t0.add(const Duration(seconds: 180)), adFree: false), isTrue);
    });
    test('never for paying players', () {
      final p = policy();
      play(p, 99);
      expect(p.canShowInterstitial(t0, adFree: true), isFalse);
    });
    test('remote switches work and absurd values are clamped', () {
      final off = policy(v: {'interstitial_enabled': false});
      play(off, 99);
      expect(off.canShowInterstitial(t0, adFree: false), isFalse);
      final wild = policy(v: {'interstitial_min_games': 0, 'interstitial_min_seconds': 0});
      play(wild, 1);
      expect(wild.canShowInterstitial(t0, adFree: false), isFalse);
      expect(wild.params.interstitialMinSeconds, 60);
    });
  });

  group('billing', () {
    late FakeIap iap;
    late List<Set<String>> saved;
    Billing make({Set<String> cached = const {}, List<PurchaseDetails>? owned, bool valid = true}) {
      iap = FakeIap();
      saved = [];
      return Billing(
        telemetry: Telemetry(),
        cached: cached,
        onOwnedChanged: saved.add,
        iap: iap,
        verifier: (_) async => valid,
        queryOwned: () async => owned,
      );
    }

    Future<void> send(PurchaseDetails p) async {
      iap.stream.add([p]);
      await pumpEventQueue();
    }

    test('purchase unlocks and is acknowledged; price comes from the store', () async {
      final b = make(owned: []);
      await b.init();
      expect(b.price(Env.premiumSku), '19,99 zł');
      await b.buy(Env.premiumSku);
      expect(b.busy, isTrue);
      await send(purchase(Env.premiumSku, PurchaseStatus.purchased));
      expect(b.owned, {Env.premiumSku});
      expect(iap.completed, [Env.premiumSku]);
      expect(b.notice, BillingNotice.thanks);
      expect(saved.last, {Env.premiumSku});
    });
    test('pending does not unlock, completion later does', () async {
      final b = make(owned: []);
      await b.init();
      await send(purchase(Env.premiumSku, PurchaseStatus.pending));
      expect(b.owned, isEmpty);
      expect(b.pending, {Env.premiumSku});
      expect(iap.completed, isEmpty);
      await send(purchase(Env.premiumSku, PurchaseStatus.purchased));
      expect(b.owned, {Env.premiumSku});
      expect(b.pending, isEmpty);
    });
    test('cancel and error leave everything locked', () async {
      final b = make(owned: []);
      await b.init();
      await send(purchase(Env.premiumSku, PurchaseStatus.canceled));
      expect((b.owned.length, b.notice, b.busy), (0, BillingNotice.cancelled, false));
      await send(purchase(Env.premiumSku, PurchaseStatus.error));
      expect((b.owned.length, b.notice), (0, BillingNotice.failed));
    });
    test('bad signature is rejected and not acknowledged', () async {
      final b = make(owned: [], valid: false);
      await b.init();
      await send(purchase(Env.premiumSku, PurchaseStatus.purchased));
      expect(b.owned, isEmpty);
      expect(iap.completed, isEmpty);
    });
    test('refund: gone from Play means gone from the app', () async {
      final b = make(cached: {Env.premiumSku}, owned: []);
      expect(b.owned, {Env.premiumSku});
      await b.init();
      expect(b.owned, isEmpty);
      expect(saved.last, isEmpty);
    });
    test('store error or offline keeps a paid unlock', () async {
      final b = make(cached: {Env.premiumSku}, owned: null);
      await b.init();
      expect(b.owned, {Env.premiumSku});
      await b.restore();
      expect(b.notice, BillingNotice.offline);
      iap.available = false;
      await b.refresh();
      expect(b.owned, {Env.premiumSku});
    });
    test('restore on a new phone', () async {
      final b = make(owned: [purchase(Env.removeAdsSku, PurchaseStatus.purchased)]);
      await b.restore();
      expect((b.owned.single, b.notice), (Env.removeAdsSku, BillingNotice.restored));
    });
  });

  group('entitlements and rewards', () {
    test('timed pass expires, attempts are per day, skins stay', () async {
      final s = await makeServices();
      var now = DateTime(2027, 1, 1, 12);
      withClock(Clock(() => now), () {
        expect((s.premium, s.adFree, s.attemptsLeft), (false, false, 3));
        s.grant(Reward.pass);
        expect((s.premium, s.adFree), (true, true));
        now = now.add(const Duration(minutes: 61));
        expect(s.premium, isFalse);
        for (var i = 0; i < 3; i++) {
          s.useAttempt();
        }
        expect(s.attemptsLeft, 0);
        s.grant(Reward.attempt);
        expect(s.attemptsLeft, 1);
        s.grant(Reward.bonusDaily);
        expect(s.bonusUnlocked, isTrue);
        s.grant(Reward.skin, skin: 'reef');
        now = now.add(const Duration(days: 1));
        expect((s.attemptsLeft, s.bonusUnlocked), (3, false));
        expect(
          (s.skinUnlocked(Skin.reef), s.skinUnlocked(Skin.rose), s.skinUnlocked(Skin.sun)),
          (true, false, true),
        );
      });
    });
    test('remove ads is not premium', () async {
      final s = await makeServices(
        kv: {
          'owned': [Env.removeAdsSku],
        },
      );
      expect((s.adFree, s.premium), (true, false));
    });
    test('analytics needs TCF purposes 1 and 8 where the form applies', () {
      expect(Services.analyticsAllowed(true, null, resolved: true), isTrue);
      expect(Services.analyticsAllowed(false, null, resolved: true), isFalse);
      expect(Services.analyticsAllowed(true, '', resolved: true), isFalse);
      expect(Services.analyticsAllowed(true, '10000001', resolved: true), isTrue);
      expect(Services.analyticsAllowed(true, '10000000', resolved: true), isFalse);
      expect(Services.analyticsAllowed(true, '01111111', resolved: true), isFalse);
      // Offline on first launch: we do not know yet, so nothing is sent.
      expect(Services.analyticsAllowed(true, null, resolved: false), isFalse);
    });
  });

  group('progress', () {
    final now = DateTime(2027, 3, 29, 9);
    test('streak survives a day not played yet, breaks after a gap', () {
      final runs = [
        for (final d in [26, 27, 28]) r('reaction', 500, DateTime(2027, 3, d, 23, 30)),
      ];
      expect(Progress(runs, now: now).streak, 3);
      expect(Progress(runs, now: DateTime(2027, 3, 30, 1)).streak, 0);
      expect(Progress(runs, now: now).longestStreak, 3);
      expect(Progress(const [], now: now).streak, 0);
    });
    test('brain score: bounded, one lucky run does not dominate', () {
      final all = [
        for (final g in GameId.values)
          for (var i = 0; i < 3; i++) r(g.name, 1000, now),
      ];
      expect(Progress(all, now: now).brainScore, 1000);
      expect(Progress(const []).brainScore, 0);
      final mixed = [
        for (final s in [300, 300, 900]) r('reaction', s, now),
      ];
      expect(Progress(mixed, now: now).form[GameId.reaction], 500);
    });
    test('suggests unplayed games first', () {
      final p = Progress([r('reaction', 900, now)], now: now);
      expect(p.suggest(), GameId.visualMemory);
      expect(p.suggest(not: GameId.visualMemory), GameId.numberMemory);
    });
    test('achievements are reported once; a mix counts as one game for ads', () async {
      final s = await makeServices();
      final c = ProviderContainer(overrides: [servicesProvider.overrideWithValue(s)]);
      final n = c.read(progressProvider.notifier);
      expect(n.add(r('reaction', 820, now)), containsAll([Achievement.firstGame, Achievement.score800]));
      expect(n.add(r('mix', 500, now), parts: [r('rhythm', 1, now), r('spatial', 1, now)]), isEmpty);
      expect(s.ads.policy.gamesSinceAd, 2);
      expect(c.read(progressProvider).runs.length, 4);
    });
  });

  test('data survives a restart', () async {
    sqfliteFfiInit();
    final dir = Directory.systemTemp.createTempSync();
    final file = '${dir.path}/snapwit.db';
    var store = await Store.open(file, factory: databaseFactoryFfi);
    await store.addRun(r('reaction', 700, DateTime(2027)));
    await store.set('settings', const Settings(sound: false, skin: Skin.rose).toJson());
    await store.close();

    store = await Store.open(file, factory: databaseFactoryFfi);
    expect(store.runs.single.score, 700);
    expect(Settings.fromJson(store.get('settings', {})).skin, Skin.rose);
    await store.close();
    dir.deleteSync(recursive: true);
  });

  test('settings written by another app version are read safely', () {
    final odd = Settings.fromJson({'skin': 'gone', 'theme': 3, 'future': true});
    expect((odd.skin, odd.sound), (Skin.sun, true));
  });

  test('plans: "again" on a challenge never repeats known rounds', () {
    final p = RunPlan.quick(GameId.pattern);
    expect(p.fair, isTrue);
    expect(p.again().single, GameId.pattern);
    expect(RunPlan.training(GameId.pattern).fair, isFalse);
  });
}
