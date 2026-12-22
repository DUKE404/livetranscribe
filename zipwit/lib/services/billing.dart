import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show PurchaseStateWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../core/env.dart';
import 'native.dart';
import 'telemetry.dart';

enum BillingNotice { none, pending, cancelled, failed, thanks, restored, nothingToRestore, offline }

/// Google Play Billing for the two one-time products.
///
/// Google Play is the source of truth. [owned] is a cache that works offline;
/// every successful [sync] replaces it, which is also how refunds and
/// revoked purchases take effect.
class Billing extends ChangeNotifier {
  Billing({
    required this.telemetry,
    required Set<String> cached,
    required this.onOwnedChanged,
    InAppPurchase? iap,
    this.verifier = verifyWithPlayKey,
    Future<List<PurchaseDetails>?> Function()? queryOwned,
  }) : owned = {...cached},
       _iapOverride = iap,
       _queryOwned = queryOwned ?? _queryPlay;

  static const skus = {Env.premiumSku, Env.removeAdsSku};

  final Telemetry telemetry;
  final void Function(Set<String>) onOwnedChanged;
  final Future<bool> Function(PurchaseDetails) verifier;
  final Future<List<PurchaseDetails>?> Function() _queryOwned;
  final InAppPurchase? _iapOverride;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  Set<String> owned;
  final products = <String, ProductDetails>{};
  final pending = <String>{};
  bool available = false, busy = false;
  BillingNotice notice = BillingNotice.none;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  /// Localised price from Google Play, or null while unknown.
  String? price(String sku) => products[sku]?.price;

  Future<void> init() async {
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) => _say(BillingNotice.failed));
    await refresh();
  }

  Future<void> refresh() async {
    try {
      available = await _iap.isAvailable();
      if (available) {
        final r = await _iap.queryProductDetails(skus);
        for (final p in r.productDetails) {
          products[p.id] = p;
        }
        await sync();
      }
    } catch (e) {
      debugPrint('billing: $e');
      available = false;
    }
    notifyListeners();
  }

  /// Purchases on the account, or null if Play could not be asked.
  static Future<List<PurchaseDetails>?> _queryPlay() async {
    final a = InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final r = await a.queryPastPurchases();
    return r.error == null ? r.pastPurchases : null;
  }

  /// Aligns the cache with Google Play. An error leaves the cache untouched:
  /// a paying user must not lose Premium because the network dropped.
  Future<bool> sync() async {
    final list = await _queryOwned();
    if (list == null) return false;
    final now = <String>{};
    pending.clear();
    for (final p in list) {
      if (p.status == PurchaseStatus.pending || _isPendingOnPlay(p)) {
        pending.add(p.productID);
      } else if (skus.contains(p.productID) && await verifier(p)) {
        now.add(p.productID);
        await _acknowledge(p);
      }
    }
    _setOwned(now);
    return true;
  }

  Future<void> buy(String sku) async {
    final p = products[sku];
    if (p == null || busy) return;
    busy = true;
    notice = BillingNotice.none;
    notifyListeners();
    telemetry.log('purchase_start', {'sku': sku});
    try {
      // The result arrives on the purchase stream.
      if (!await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p))) {
        _say(BillingNotice.failed);
      }
    } catch (_) {
      _say(BillingNotice.failed);
    }
  }

  Future<void> restore() async {
    busy = true;
    notifyListeners();
    var ok = false;
    try {
      ok = await sync();
    } catch (_) {}
    _say(
      !ok ? BillingNotice.offline : (owned.isEmpty ? BillingNotice.nothingToRestore : BillingNotice.restored),
    );
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          pending.add(p.productID);
          _say(BillingNotice.pending);
        case PurchaseStatus.canceled:
          _say(BillingNotice.cancelled);
        case PurchaseStatus.error:
          _say(BillingNotice.failed);
          if (p.pendingCompletePurchase) await _acknowledge(p);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (!skus.contains(p.productID)) continue;
          if (_isPendingOnPlay(p)) {
            pending.add(p.productID);
            _say(BillingNotice.pending);
            continue;
          }
          if (!await verifier(p)) {
            telemetry.log('purchase_rejected', {'sku': p.productID});
            _say(BillingNotice.failed);
            continue;
          }
          pending.remove(p.productID);
          final isNew = !owned.contains(p.productID);
          _setOwned({...owned, p.productID});
          // Play refunds purchases that are not acknowledged within three days.
          await _acknowledge(p);
          if (isNew) telemetry.log('purchase_done', {'sku': p.productID});
          _say(BillingNotice.thanks);
      }
    }
  }

  static bool _isPendingOnPlay(PurchaseDetails p) =>
      p is GooglePlayPurchaseDetails && p.billingClientPurchase.purchaseState == PurchaseStateWrapper.pending;

  Future<void> _acknowledge(PurchaseDetails p) async {
    if (!p.pendingCompletePurchase) return;
    try {
      await _iap.completePurchase(p);
    } catch (e) {
      debugPrint('acknowledge failed, retried on next sync: $e');
    }
  }

  void _setOwned(Set<String> s) {
    if (setEquals(s, owned)) return;
    owned = s;
    onOwnedChanged(s);
    notifyListeners();
  }

  void _say(BillingNotice n) {
    busy = false;
    notice = n;
    notifyListeners();
  }

  /// On-device check of Google's RSA signature. Without a server this stops
  /// casual tampering, not a determined attacker with a modified APK.
  static Future<bool> verifyWithPlayKey(PurchaseDetails p) async {
    if (Env.playLicenseKey.isEmpty) return true; // enforced by tool/release.sh for store builds
    if (p is! GooglePlayPurchaseDetails) return false;
    return Native.verifyPurchase(
      key: Env.playLicenseKey,
      data: p.billingClientPurchase.originalJson,
      signature: p.billingClientPurchase.signature,
    );
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }
}
