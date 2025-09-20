/*
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatService {
  static const String offeringId    = 'monthly_plans';
  static const String entitlementId = 'premium';

  Offerings? _offerings;
  final Map<String, Package> _pkgById = {}; // gold/silver/bronze

  Future<void> refreshOfferings() async {
    _offerings = await Purchases.getOfferings();
    final off = _offerings?.all[offeringId];
    if (off == null) {
      throw Exception('Offering "$offeringId" not found in RevenueCat.');
    }
    _pkgById
      ..clear()
      ..addEntries(off.availablePackages.map((p) => MapEntry(p.identifier, p)));
    for (final id in const ['gold', 'silver', 'bronze']) {
      if (!_pkgById.containsKey(id)) {
        throw Exception('Package "$id" missing in offering "$offeringId".');
      }
    }
  }

  Package? packageById(String id) => _pkgById[id];
  String? priceString(String id) => _pkgById[id]?.storeProduct.priceString;

  Future<bool> purchaseById(String id) async {
    final pkg = _pkgById[id];
    if (pkg == null) throw Exception('Package "$id" not loaded yet.');
    final info = await Purchases.purchasePackage(pkg);
    return info.entitlements.all[entitlementId]?.isActive ?? false;
  }

  Future<bool> isPremium() async {
    final info = await Purchases.getCustomerInfo();
    return info.entitlements.all[entitlementId]?.isActive ?? false;
  }

  Future<void> restore() => Purchases.restorePurchases();
}
*/
