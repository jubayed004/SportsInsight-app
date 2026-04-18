import 'package:vetbets_app/core/dependency/get_it_injection.dart';
import 'package:vetbets_app/core/route/route_path.dart';
import 'package:vetbets_app/core/route/routes.dart';
import 'package:vetbets_app/helper/local_db/local_db.dart';
import 'package:vetbets_app/helper/toast_message/toast_message.dart';
import 'package:vetbets_app/presentation/screens/subscription/model/subscription_model.dart';
import 'package:vetbets_app/service/api_service.dart';
import 'package:vetbets_app/service/api_url.dart';
import 'package:vetbets_app/utils/app_const/app_const.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionController extends GetxController {
  final DBHelper dbHelper = serviceLocator<DBHelper>();
  final ApiClient apiClient = serviceLocator<ApiClient>();

  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxBool isRestoring = false.obs;
  final Rx<Map<String, Offering>> allOfferings = Rx<Map<String, Offering>>({});
  final Rx<CustomerInfo?> customer = Rx<CustomerInfo?>(null);
  final Rx<String?> offeringsError = Rx<String?>(null);

  // API Subscription
  final Rx<Status> subscriptionApiStatus = Status.loading.obs;
  final Rx<SubscriptionModel?> typeModel = Rx<SubscriptionModel?>(null);

  bool get hasActiveRevenueCatSubscription => customer.value?.entitlements.active.isNotEmpty ?? false;

  bool get hasActiveSubscription => hasActiveRevenueCatSubscription;

  EntitlementInfo? get activeEntitlement {
    final entitlements = customer.value?.entitlements.active.values;
    if (entitlements == null || entitlements.isEmpty) return null;
    return entitlements.first;
  }

  @override
  void onInit() {
    super.onInit();
    initializeSubscription();
  }

  Future<void> initializeSubscription() async {
    await fetchCustomerInfo();
    await fetchSubscription();
    await fetchAPISubscriptions();
  }

  Future<void> fetchAPISubscriptions() async {
    try {
      subscriptionApiStatus.value = Status.loading;
      final response = await apiClient.get(url: ApiUrl.getSubscription(monthly: 'monthly'));
      if (response.statusCode == 200) {
        typeModel.value = SubscriptionModel.fromJson(response.body);
        subscriptionApiStatus.value = Status.completed;
      } else {
        subscriptionApiStatus.value = Status.error;
      }
    } catch (e) {
      subscriptionApiStatus.value = Status.error;
      debugPrint("API subscription fetch error: $e");
    }
  }

  Future<void> _updateBackendSubscriptionStatus(String? packageType) async {
    try {
      final body = {
        "isSubscribed": hasActiveRevenueCatSubscription,
        "packageType": packageType,
        "subscriptionType": "monthly"
      };

      print(body);
      final response = await apiClient.patch(
          url: ApiUrl.subcriptionStatus(),
          body: body,
      );
      if (response.statusCode == 200) {
        debugPrint("Backend subscription status updated successfully");
      } else {
        debugPrint("Failed to update backend: ${response.body?['message']}");
      }
    } catch (e) {
      debugPrint("Error updating backend subscription status: $e");
    }
  }

  String _determinePackageType(Package package) {
    final identifier = package.identifier.toLowerCase();

    print(package.toString());
    if (identifier.contains('bronze')) return 'bronze';
    if (identifier.contains('silver')) return 'silver';
    if (identifier.contains('gold')) return 'gold';
    return 'unknown';
  }

  String _determinePackageTypeFromCustomerInfo(CustomerInfo customerInfo) {
    try {
      // Try 1️⃣: Extract from activeSubscriptions (most reliable)
      if (customerInfo.activeSubscriptions.isNotEmpty) {
        final productId = customerInfo.activeSubscriptions.first.toLowerCase();
        debugPrint("🟢 Found in activeSubscriptions: $productId");

        if (productId.contains('bronze')) return 'bronze';
        if (productId.contains('silver')) return 'silver';
        if (productId.contains('gold')) return 'gold';
      }

      // Try 2️⃣: Extract from entitlements (secondary fallback)
      final entitlements = customerInfo.entitlements.active;
      if (entitlements.isNotEmpty) {
        final entitlement = entitlements.values.first;
        final productIdentifier = entitlement.productIdentifier.toLowerCase();

        debugPrint("🟢 Found in entitlement: productIdentifier=$productIdentifier");

        if (productIdentifier.contains('bronze')) return 'bronze';
        if (productIdentifier.contains('silver')) return 'silver';
        if (productIdentifier.contains('gold')) return 'gold';
      }

      // If still not found
      return 'unknown';
    } catch (e) {
      debugPrint("Error extracting package type: $e");
      return 'unknown';
    }
  }



  Future<void> fetchSubscription({int retryCount = 0}) async {
    isLoading.value = true;
    offeringsError.value = null;
    try {
      final offerings = await Purchases.getOfferings();
      allOfferings.value = offerings.all;
      offeringsError.value = null;

      if (offerings.all.isEmpty) {
        debugPrint("⚠️ RevenueCat: Offerings list is empty. Check RevenueCat dashboard configuration.");
      } else {
        offerings.all.forEach((key, offering) {
          debugPrint("✅ Offering key: $key");
          for (final pkg in offering.availablePackages) {
            debugPrint("  📦 Package identifier: ${pkg.identifier}");
            debugPrint("  🛍️  Product identifier: ${pkg.storeProduct.identifier}");
            debugPrint("  💰 Price: ${pkg.storeProduct.priceString}");
          }
        });
      }
    } on PlatformException catch (e) {
      final code = int.tryParse(e.code) ?? -1;
      if (code == 23) {
        // CONFIGURATION_ERROR — products not available on store yet
        debugPrint("❌ RevenueCat CONFIGURATION_ERROR (23): Products could not be fetched from the store.");
        debugPrint("   ➡ Ensure products are configured in RevenueCat dashboard AND approved in Play Store / App Store Connect.");
        debugPrint("   ➡ For Android: products must be in 'Active' state in Google Play Console.");
        debugPrint("   ➡ Underlying error: ${e.details?['underlyingErrorMessage']}");
        offeringsError.value = "configuration_error";
        // Retry up to 3 times with 2-second delay for transient issues
        if (retryCount < 3) {
          debugPrint("   🔁 Retrying offerings fetch (attempt ${retryCount + 1}/3)...");
          await Future.delayed(const Duration(seconds: 2));
          isLoading.value = false;
          return fetchSubscription(retryCount: retryCount + 1);
        }
      } else {
        debugPrint("❌ Error fetching subscription (code ${e.code}): ${e.message}");
        offeringsError.value = "network_error";
        toastMessage(message: "Failed to load subscription plans. Please try again.");
      }
    } catch (e) {
      debugPrint("❌ Unexpected error fetching subscription: $e");
      offeringsError.value = "network_error";
      toastMessage(message: "Failed to load subscription plans");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeSubscription(Package newPackage, String oldProductIdentifier) async {
    if (customer.value == null || !hasActiveSubscription) {
      toastMessage(message: "No active subscription to change.");
      return;
    }

    isPurchasing.value = true;

    try {
      final PurchaseResult result = await Purchases.purchase(
        PurchaseParams.package(
          newPackage,
          googleProductChangeInfo: GoogleProductChangeInfo(
            oldProductIdentifier,
            prorationMode: GoogleProrationMode.immediateWithTimeProration,
          ),
        ),
      );

      customer.value = result.customerInfo;
      await _updateBackendSubscriptionStatus(_determinePackageType(newPackage));

      AppRouter.route.goNamed(RoutePath.navigationPage);
      toastMessage(
        message: "Subscription changed successfully to ${newPackage.storeProduct.title}!",
      );
      debugPrint("Active Entitlements: ${result.customerInfo.entitlements.active.keys.join(", ")}");
    } on PlatformException catch (e) {
      debugPrint("PlatformException: ${e.code} - ${e.message}");
      _handlePurchaseError(e);
    } catch (e) {
      debugPrint("Error changing subscription: $e");
      toastMessage(message: "Subscription change failed. Please try again.");
    } finally {
      isPurchasing.value = false;
    }
  }

  Future<bool> fetchCustomerInfo() async {
    try {
      final info = await Purchases.getCustomerInfo();
      customer.value = info;

      debugPrint("Customer Info fetched on init");
      debugPrint("Active entitlements: ${info.entitlements.active.keys.join(", ")}");

      return info.entitlements.active.isNotEmpty;
    } catch (e) {
      debugPrint("Error fetching customer info: $e");
      return false;
    }
  }

  Future<void> purchasePackage(Package package) async {
    isPurchasing.value = true;

    try {
      final PurchaseResult purchaseResult = await Purchases.purchasePackage(package);
      customer.value = purchaseResult.customerInfo;

      final packageType = _determinePackageType(package);
      await _updateBackendSubscriptionStatus(packageType);

      // ✅ Cache subscription locally so app works as paywall
      await dbHelper.saveMembership(isAlreadySubscribe: true);

      AppRouter.route.goNamed(RoutePath.navigationPage);
      debugPrint("Purchase successful!");
      debugPrint(
          "Active Entitlements: ${purchaseResult.customerInfo.entitlements.active.keys.join(", ")}");

      toastMessage(message: "Subscription purchased successfully!");
    } on PlatformException catch (e) {
      _handlePurchaseError(e);
    } on PurchasesErrorCode catch (e) {
      debugPrint("Purchase error: ${e.toString()}");
      toastMessage(message: "Purchase failed. Please try again.");
    } catch (e) {
      debugPrint("Error: ${e.toString()}");
      toastMessage(message: "Purchase failed. Please try again.");
    } finally {
      isPurchasing.value = false;
    }
  }

  void _handlePurchaseError(PlatformException e) {
    final errorCode = e.code;
    String message;

    switch (errorCode) {
      case '1':
        message = "Purchase cancelled";
        break;
      case '2':
        message = "Store connection failed. Please try again.";
        break;
      case '3':
        message = "Purchase not allowed on this device";
        break;
      case '4':
        message = "Invalid purchase. Please contact support.";
        break;
      case '5':
        message = "Product not available. Please try again later.";
        break;
      case '6':
        message = "You already own this subscription";
        break;
      case '7':
        message = "Purchase verification failed. Please contact support.";
        break;
      case '8':
        message = "Purchase failed due to missing information";
        break;
      default:
        message = "Purchase failed: ${e.message ?? 'Unknown error'}";
    }

    toastMessage(message: message);
  }

  Future<void> restorePurchases() async {
    isRestoring.value = true;

    try {
      final CustomerInfo customerInfo = await Purchases.restorePurchases();
      customer.value = customerInfo;

      if (customerInfo.entitlements.active.isNotEmpty) {
        print(customer.value.toString());
        final packageType = _determinePackageTypeFromCustomerInfo(customerInfo);
        debugPrint('Restored package type: $packageType');

        await _updateBackendSubscriptionStatus(packageType);

        // ✅ Cache subscription locally on restore
        await dbHelper.saveMembership(isAlreadySubscribe: true);

        AppRouter.route.goNamed(RoutePath.navigationPage);
        toastMessage(message: "Purchases restored successfully!");
      } else {
        toastMessage(message: "No active purchases found to restore.");
      }
    } on PlatformException catch (e) {
      debugPrint("Restore error: ${e.code} - ${e.message}");
      toastMessage(message: "Failed to restore purchases. Please try again.");
    } catch (e) {
      debugPrint("Error restoring purchases: $e");
      toastMessage(message: "Failed to restore purchases. Please try again.");
    } finally {
      isRestoring.value = false;
    }
  }

  String getDaysRemaining() {
    final entitlement = activeEntitlement;
    if (entitlement?.expirationDate == null) return "Unknown";

    final expirationDate = DateTime.parse(entitlement!.expirationDate!);
    final now = DateTime.now();
    final difference = expirationDate.difference(now).inDays;

    if (difference < 0) return "Expired";
    if (difference == 0) return "Expires today";
    return "$difference days remaining";
  }

  String getFormattedDate(String? dateString) {
    if (dateString == null) return "Unknown";
    try {
      final date = DateTime.parse(dateString);
      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return "Invalid date";
    }
  }

  String getCurrentSubscriptionType() {
    final entitlement = activeEntitlement;
    if (entitlement == null) return "None";
    return entitlement.identifier;
  }

  Package? getPackageByIdentifier(String identifier) {
    for (var offering in allOfferings.value.values) {
      for (var package in offering.availablePackages) {
        if (package.identifier == identifier) {
          return package;
        }
      }
    }
    return null;
  }
}
