import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// The one product Carnet sells: a non-consumable that unlocks Romanian
/// Mode for good. Create it with this id in Play Console and App Store
/// Connect.
const plusProductId = 'carnet_plus';

/// What the store said about Carnet Plus.
enum BillingEvent { owned, pending, canceled, failed }

/// The store, as far as Carnet Plus needs it. Tests use a fake.
abstract class Billing {
  /// False where there is no store to buy through (web, Linux, Windows).
  bool get hasStore;

  /// [restore] shows no UI here, so it can run unasked at launch.
  bool get restoresSilently;

  /// Purchases and restores, as the store reports them.
  Stream<BillingEvent> get events;

  /// The store's localised price, or null if the product can't be loaded.
  Future<String?> price();

  /// Starts the store's purchase flow. The result arrives on [events].
  Future<void> buy();

  /// Asks the store to replay past purchases onto [events].
  Future<void> restore();

  void dispose();

  /// Google Play and the App Store where the plugin supports them.
  factory Billing.platform() {
    if (_demoStore) return DemoBilling();
    if (kIsWeb) return const NoStoreBilling();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS =>
        StoreBilling(InAppPurchase.instance),
      _ => const NoStoreBilling(),
    };
  }
}

/// `--dart-define=CARNET_DEMO_STORE=true`: a pretend store, for captures
/// of the Plus sheet (store review asks for one). Never in a release.
const _demoStore = bool.fromEnvironment('CARNET_DEMO_STORE');

/// A store that sells Plus at a fixed price and confirms after a beat.
class DemoBilling implements Billing {
  final _events = StreamController<BillingEvent>.broadcast();

  @override
  bool get hasStore => true;
  @override
  bool get restoresSilently => false;
  @override
  Stream<BillingEvent> get events => _events.stream;
  @override
  Future<String?> price() async => '14,99 lei';
  @override
  Future<void> buy() =>
      Future<void>.delayed(const Duration(milliseconds: 900),
          () => _events.add(BillingEvent.owned));
  @override
  Future<void> restore() async {}
  @override
  void dispose() => _events.close();
}

/// Platforms with no store. Nothing to sell there, so Plus counts as owned
/// (the web build is a demo and capture target, not a shop).
class NoStoreBilling implements Billing {
  const NoStoreBilling();

  @override
  bool get hasStore => false;
  @override
  bool get restoresSilently => false;
  @override
  Stream<BillingEvent> get events => const Stream.empty();
  @override
  Future<String?> price() async => null;
  @override
  Future<void> buy() async {}
  @override
  Future<void> restore() async {}
  @override
  void dispose() {}
}

/// Google Play Billing / StoreKit through `in_app_purchase`.
class StoreBilling implements Billing {
  StoreBilling(this._iap) {
    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (_) {
      _events.add(BillingEvent.failed);
    });
  }

  final InAppPurchase _iap;
  final _events = StreamController<BillingEvent>.broadcast();
  late final StreamSubscription<List<PurchaseDetails>> _sub;
  ProductDetails? _product;

  @override
  bool get hasStore => true;

  @override
  bool get restoresSilently => defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<BillingEvent> get events => _events.stream;

  Future<ProductDetails?> _load() async {
    if (_product != null) return _product;
    if (!await _iap.isAvailable()) return null;
    final r = await _iap.queryProductDetails({plusProductId});
    _product = r.productDetails.isEmpty ? null : r.productDetails.first;
    return _product;
  }

  @override
  Future<String?> price() async => (await _load())?.price;

  @override
  Future<void> buy() async {
    final p = await _load();
    if (p == null) {
      _events.add(BillingEvent.failed);
      return;
    }
    final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p));
    if (!started) _events.add(BillingEvent.failed);
  }

  @override
  Future<void> restore() async {
    if (!await _iap.isAvailable()) {
      _events.add(BillingEvent.failed);
      return;
    }
    await _iap.restorePurchases();
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID != plusProductId) continue;
      _events.add(switch (p.status) {
        PurchaseStatus.purchased || PurchaseStatus.restored =>
          BillingEvent.owned,
        PurchaseStatus.pending => BillingEvent.pending,
        PurchaseStatus.canceled => BillingEvent.canceled,
        PurchaseStatus.error => BillingEvent.failed,
      });
      // Acknowledges the purchase: Play refunds unacknowledged ones after
      // three days, StoreKit keeps replaying unfinished ones.
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    _events.close();
  }
}
