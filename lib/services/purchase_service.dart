import 'package:in_app_purchase/in_app_purchase.dart';
import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants.dart';

class PurchaseService {
  static final PurchaseService _instance = PurchaseService._();
  factory PurchaseService() => _instance;
  PurchaseService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool _isPro = false;

  bool get isPro => _isPro;

  Future<void> initialize() async {
    final box = await Hive.openBox(AppConstants.settingsBox);
    _isPro = box.get('is_pro', defaultValue: false);

    final available = await _iap.isAvailable();
    if (!available) return;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (error) {},
    );
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (purchase.productID == AppConstants.proProductId) {
          await _setProStatus(true);
        }
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
      }
    }
  }

  Future<void> buyPro() async {
    final available = await _iap.isAvailable();
    if (!available) return;

    final response = await _iap.queryProductDetails({AppConstants.proProductId});
    if (response.productDetails.isEmpty) return;

    final product = response.productDetails.first;
    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restore() async {
    await _iap.restorePurchases();
  }

  Future<void> _setProStatus(bool value) async {
    _isPro = value;
    final box = await Hive.openBox(AppConstants.settingsBox);
    await box.put('is_pro', value);
  }

  void dispose() {
    _subscription?.cancel();
  }
}
