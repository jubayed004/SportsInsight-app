
import 'dart:io' show Platform;
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/helper/toast_message/toast_message.dart';
import 'package:betwise_app/presentation/screens/subscription/model/subscription_model.dart';
import 'package:betwise_app/service/api_service.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

enum SubscriptionStatus {
  loading,
  noSubscription,
  activeRevenueCat,
  activeAPI,
  expired,
  error
}

enum SubscriptionError {
  networkError,
  storeError,
  productNotFound,
  userCancelled,
  paymentInvalid,
  unknown
}

class SubscriptionController extends GetxController {
  final DBHelper dbHelper = serviceLocator<DBHelper>();
  final ApiClient apiClient = serviceLocator();

  // Observable states
  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxBool isRestoring = false.obs;
  final RxBool isInitialized = false.obs;
  final Rx<SubscriptionStatus> status = SubscriptionStatus.loading.obs;
  final Rx<SubscriptionError?> lastError = Rx<SubscriptionError?>(null);
  final RxString errorMessage = ''.obs;

  // RevenueCat data
  final Rx<Map<String, Offering>> allOfferings = Rx<Map<String, Offering>>({});
  final Rx<CustomerInfo?> customer = Rx<CustomerInfo?>(null);

  // API data
  final Rx<Status> subscriptionApiStatus = Status.loading.obs;
  final Rx<SubscriptionModel> typeModel = SubscriptionModel().obs;

  @override
  void onInit() {
    super.onInit();
    _initializeSubscriptionSystem();
  }

  // Getters for subscription status
  bool get hasActiveRevenueCatSubscription =>
      customer.value?.entitlements.active.isNotEmpty ?? false;

  bool get hasActiveSubscription =>
      hasActiveRevenueCatSubscription || hasActiveAPISubscription;

  bool get hasActiveAPISubscription {
    // Check API subscription status from profile or stored data
    return false; // Implement based on your API structure
  }

  EntitlementInfo? get activeEntitlement {
    final entitlements = customer.value?.entitlements.active.values;
    if (entitlements == null || entitlements.isEmpty) return null;
    return entitlements.first;
  }

  List<Package> get availablePackages {
    final List<Package> packages = [];
    for (final offering in allOfferings.value.values) {
      packages.addAll(offering.availablePackages);
    }
    return packages;
  }

  // Initialize the entire subscription system
  Future<void> _initializeSubscriptionSystem() async {
    try {
      isLoading.value = true;
      status.value = SubscriptionStatus.loading;

      await Future.wait([
        _initializeRevenueCat(),
        _fetchAPISubscriptions(),
      ]);

      _updateSubscriptionStatus();
      isInitialized.value = true;

    } catch (e) {
      _handleError(e, SubscriptionError.unknown);
    } finally {
      isLoading.value = false;
    }
  }

  // Initialize RevenueCat
  Future<void> _initializeRevenueCat() async {
    try {
      // Fetch offerings and customer info
      await Future.wait([
        _fetchOfferings(),
        _fetchCustomerInfo(),
      ]);
    } catch (e) {
      debugPrint("RevenueCat initialization error: $e");
      throw e;
    }
  }

  // Fetch RevenueCat offerings
  Future<void> _fetchOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      allOfferings.value = offerings.all;

      if (offerings.all.isEmpty) {
        throw Exception("No subscription offerings available");
      }

      // Debug logging
      _logAvailableOfferings();

    } catch (e) {
      debugPrint("Error fetching offerings: $e");
      throw SubscriptionError.productNotFound;
    }
  }

  // Fetch customer info from RevenueCat
  Future<void> _fetchCustomerInfo() async {
    try {
      final info = await Purchases.getCustomerInfo();
      customer.value = info;

      debugPrint("Customer Info: Active entitlements: ${info.entitlements.active.keys.join(", ")}");
    } catch (e) {
      debugPrint("Error fetching customer info: $e");
      throw SubscriptionError.storeError;
    }
  }

  // Fetch API subscriptions
  Future<void> _fetchAPISubscriptions() async {
    try {
      subscriptionApiStatus.value = Status.loading;
      final response = await apiClient.get(url: ApiUrl.getSubscription(monthly: 'monthly'));

      if (response.statusCode == 200) {
        typeModel.value = SubscriptionModel.fromJson(response.body);
        subscriptionApiStatus.value = Status.completed;
      } else {
        subscriptionApiStatus.value = Status.error;
        throw SubscriptionError.networkError;
      }
    } catch (e) {
      subscriptionApiStatus.value = Status.error;
      debugPrint("API subscription fetch error: $e");
      throw SubscriptionError.networkError;
    }
  }

  // Update overall subscription status
  void _updateSubscriptionStatus() {
    if (hasActiveRevenueCatSubscription) {
      status.value = SubscriptionStatus.activeRevenueCat;
    } else if (hasActiveAPISubscription) {
      status.value = SubscriptionStatus.activeAPI;
    } else {
      status.value = SubscriptionStatus.noSubscription;
    }
  }

  // Purchase a package
  Future<bool> purchasePackage(Package package) async {
    if (isPurchasing.value) return false;

    isPurchasing.value = true;
    lastError.value = null;

    try {
      final purchaseResult = await Purchases.purchasePackage(package);
      customer.value = purchaseResult.customerInfo;

      // Update backend subscription status
      await _updateBackendSubscriptionStatus(package);

      _updateSubscriptionStatus();

      toastMessage(message: "Subscription activated successfully!");
      return true;

    } on PlatformException catch (e) {
      _handlePurchaseError(e);
      return false;
    } catch (e) {
      _handleError(e, SubscriptionError.unknown);
      return false;
    } finally {
      isPurchasing.value = false;
    }
  }

  // Restore purchases
  Future<bool> restorePurchases() async {
    if (isRestoring.value) return false;

    isRestoring.value = true;
    lastError.value = null;

    try {
      final customerInfo = await Purchases.restorePurchases();
      customer.value = customerInfo;

      if (customerInfo.entitlements.active.isNotEmpty) {
        await _updateBackendSubscriptionStatus();
        _updateSubscriptionStatus();
        toastMessage(message: "Purchases restored successfully!");
        return true;
      } else {
        toastMessage(message: "No active purchases found to restore.");
        return false;
      }
    } catch (e) {
      _handleError(e, SubscriptionError.storeError);
      return false;
    } finally {
      isRestoring.value = false;
    }
  }

  // Launch store subscription management
  Future<void> launchManageSubscriptions() async {
    try {
      final uri = Platform.isAndroid
          ? Uri.parse('https://play.google.com/store/account/subscriptions')
          : Uri.parse('https://apps.apple.com/account/subscriptions');

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception("Cannot open subscription management");
      }
    } catch (e) {
      _handleError(e, SubscriptionError.unknown);
    }
  }

  // Update backend subscription status
  Future<void> _updateBackendSubscriptionStatus([Package? package]) async {
    try {
      final packageType = package != null
          ? _determinePackageType(package)
          : _determinePackageTypeFromEntitlement();

      final body = {
        "isSubscribed": hasActiveRevenueCatSubscription,
        "packageType": packageType,
        "subscriptionType": "monthly"
      };

      final response = await apiClient.patch(url: ApiUrl.subcriptionStatus(), body: body);

      if (response.statusCode == 200) {
        debugPrint("Backend subscription status updated successfully");
      } else {
        debugPrint("Failed to update backend: ${response.body?['message']}");
      }
    } catch (e) {
      debugPrint("Error updating backend subscription status: $e");
    }
  }

  // Find matching package by plan ID
  Package? findMatchingPackage(String planId) {
    if (planId.isEmpty) return null;

    final lowercasePlanId = planId.toLowerCase();

    // Try exact matches first
    for (final offering in allOfferings.value.values) {
      for (final package in offering.availablePackages) {
        if (package.identifier.toLowerCase() == lowercasePlanId ||
            package.storeProduct.identifier.toLowerCase() == lowercasePlanId) {
          return package;
        }
      }
    }

    // Try partial matches
    for (final offering in allOfferings.value.values) {
      for (final package in offering.availablePackages) {
        if (package.identifier.toLowerCase().contains(lowercasePlanId) ||
            package.storeProduct.identifier.toLowerCase().contains(lowercasePlanId)) {
          return package;
        }
      }
    }

    debugPrint("No package found for planId: $planId");
    return null;
  }

  // Get subscription details
  String getDaysRemaining() {
    final entitlement = activeEntitlement;
    if (entitlement?.expirationDate == null) return "Unknown";

    final expirationDate = DateTime.parse(entitlement!.expirationDate!);
    final now = DateTime.now();
    final difference = expirationDate.difference(now).inDays;

    if (difference < 0) return "Expired";
    if (difference == 0) return "Expires today";
    if (difference == 1) return "1 day remaining";
    return "$difference days remaining";
  }

  String getFormattedExpirationDate() {
    final entitlement = activeEntitlement;
    if (entitlement?.expirationDate == null) return "Unknown";

    try {
      final date = DateTime.parse(entitlement!.expirationDate!);
      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return "Invalid date";
    }
  }

  String getSubscriptionType() {
    if (hasActiveRevenueCatSubscription) {
      final entitlement = activeEntitlement;
      return entitlement?.productIdentifier ?? "Premium";
    }
    return "No active subscription";
  }

  // Refresh subscription data
  Future<void> refreshSubscriptionData() async {
    await _initializeSubscriptionSystem();
  }

  // Private helper methods
  String _determinePackageType(Package package) {
    final identifier = package.storeProduct.identifier.toLowerCase();
    final packageId = package.identifier.toLowerCase();

    if (identifier.contains("basic") || identifier.contains("bronze") ||
        packageId.contains("basic") || packageId.contains("bronze")) {
      return "bronze";
    } else if (identifier.contains("standard") || identifier.contains("silver") ||
        packageId.contains("standard") || packageId.contains("silver")) {
      return "silver";
    } else if (identifier.contains("premium") || identifier.contains("gold") ||
        identifier.contains("pro") || packageId.contains("premium") ||
        packageId.contains("gold") || packageId.contains("pro")) {
      return "gold";
    }

    return "gold"; // Default to gold
  }

  String _determinePackageTypeFromEntitlement() {
    final entitlement = activeEntitlement;
    if (entitlement == null) return "gold";

    return _determinePackageTypeFromIdentifier(entitlement.productIdentifier);
  }

  String _determinePackageTypeFromIdentifier(String identifier) {
    final lowerId = identifier.toLowerCase();

    if (lowerId.contains("bronze") || lowerId.contains("basic")) {
      return "bronze";
    } else if (lowerId.contains("silver") || lowerId.contains("standard")) {
      return "silver";
    }

    return "gold";
  }

  void _handlePurchaseError(PlatformException e) {
    switch (e.code) {
      case '1': // User cancelled
        lastError.value = SubscriptionError.userCancelled;
        errorMessage.value = "Purchase was cancelled";
        break;
      case '2': // Store problem
        lastError.value = SubscriptionError.storeError;
        errorMessage.value = "Store connection problem. Please try again.";
        toastMessage(message: "Store connection problem. Please try again.");
        break;
      case '3': // Product not available
        lastError.value = SubscriptionError.productNotFound;
        errorMessage.value = "Product not available for purchase";
        toastMessage(message: "Product not available for purchase");
        break;
      case '4': // Purchase not allowed
        lastError.value = SubscriptionError.paymentInvalid;
        errorMessage.value = "Purchase not allowed on this device";
        toastMessage(message: "Purchase not allowed on this device");
        break;
      case '5': // Product identifier invalid
        lastError.value = SubscriptionError.productNotFound;
        errorMessage.value = "Product not found. Please check your configuration.";
        toastMessage(message: "Product not found. Please check your configuration.");
        break;
      default:
        lastError.value = SubscriptionError.unknown;
        errorMessage.value = "Purchase failed: ${e.message}";
        toastMessage(message: "Purchase failed. Please try again.");
    }

    debugPrint("Purchase error [${e.code}]: ${e.message}");
  }

  void _handleError(dynamic error, SubscriptionError errorType) {
    lastError.value = errorType;
    status.value = SubscriptionStatus.error;

    switch (errorType) {
      case SubscriptionError.networkError:
        errorMessage.value = "Network error. Please check your connection.";
        break;
      case SubscriptionError.storeError:
        errorMessage.value = "Store connection error. Please try again.";
        break;
      case SubscriptionError.productNotFound:
        errorMessage.value = "Subscription products not available.";
        break;
      default:
        errorMessage.value = "An unexpected error occurred.";
    }

    debugPrint("Subscription error [$errorType]: $error");
  }

  void _logAvailableOfferings() {
    debugPrint("=== Available Offerings ===");
    allOfferings.value.forEach((key, offering) {
      debugPrint("Offering: $key");
      for (final package in offering.availablePackages) {
        debugPrint("  - Package: ${package.identifier}");
        debugPrint("    Product: ${package.storeProduct.identifier}");
        debugPrint("    Price: ${package.storeProduct.priceString}");
      }
    });
    debugPrint("========================");
  }

  // Clear errors
  void clearError() {
    lastError.value = null;
    errorMessage.value = '';
  }

  @override
  void onClose() {
    super.onClose();
  }
}


/*
import 'dart:io' show Platform;
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/helper/toast_message/toast_message.dart';
import 'package:betwise_app/presentation/screens/nav/navigation_page.dart';
import 'package:betwise_app/presentation/screens/subscription/model/subscription_model.dart';
import 'package:betwise_app/service/api_service.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionController extends GetxController {
  final DBHelper dbHelper = serviceLocator<DBHelper>();

  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxBool isRestoring = false.obs;
  final Rx<Map<String, Offering>> allOfferings = Rx<Map<String, Offering>>({});
  final Rx<CustomerInfo?> customer = Rx<CustomerInfo?>(null);

  bool get hasActiveSubscription => customer.value?.entitlements.active.isNotEmpty ?? false;

  EntitlementInfo? get activeEntitlement {
    final entitlements = customer.value?.entitlements.active.values;
    if (entitlements == null || entitlements.isEmpty) return null;
    return entitlements.first;
  }

  Future<void> fetchSubscription() async {
    isLoading.value = true;
    try {
      final offerings = await Purchases.getOfferings();
      allOfferings.value = offerings.all;

      offerings.all.forEach((key, offering) {
        debugPrint("Offering key: $key");

        final packages = offering.availablePackages;
        for (final pkg in packages) {
          debugPrint("  Package identifier: ${pkg.identifier}");
          debugPrint("  Product identifier: ${pkg.storeProduct.identifier}");
          debugPrint("  Price: ${pkg.storeProduct.priceString}");
        }
      });

    } catch (e) {
      debugPrint("Error fetching subscription: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCustomerInfo() async {
    try {
      final info = await Purchases.getCustomerInfo();
      customer.value = info;

      debugPrint("Customer Info fetched on init");
      debugPrint("Active entitlements: ${info.entitlements.active.keys.join(", ")}");
    } catch (e) {
      debugPrint("Error fetching customer info: $e");
    }
  }

  Future<void> launchManageSubscriptions() async {
    final uri = Platform.isAndroid
        ? Uri.parse('https://play.google.com/store/account/subscriptions')
        : Uri.parse('https://apps.apple.com/account/subscriptions');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> purchasePackage(Package package) async {
    isPurchasing.value = true;

    try {
      final PurchaseResult purchaseResult = await Purchases.purchasePackage(package);
      customer.value = purchaseResult.customerInfo;

      debugPrint("Purchase successful!");
      debugPrint("Active Entitlements: ${purchaseResult.customerInfo.entitlements.active.keys.join(", ")}");

      toastMessage(message: "Subscription purchased successfully!");

      await subcriptionStatus(package: package);

      AppRouter.route.goNamed(RoutePath.navigationPage);

    } on PlatformException catch (e) {
      if (e.code == '5') {
        toastMessage(message: "Product not available for purchase. Check SKU or testing setup.");
      } else {
        toastMessage(message: "Purchase Failed");
      }
    } on PurchasesErrorCode catch (e) {
      debugPrint("Purchase error: ${e.toString()}");
      toastMessage(message: "Purchase Failed");
    } catch (e) {
      debugPrint("Error: ${e.toString()}");
      toastMessage(message: "Purchase Failed");
    } finally {
      isPurchasing.value = false;
    }
  }

  var subcriptionStatusLoading = false.obs;
  subcriptionStatusLoadingMethod(bool loading) => subcriptionStatusLoading.value = loading;

  Future<void> subcriptionStatus({Package? package}) async {
    try {
      subcriptionStatusLoadingMethod(true);

      String packageType = _determinePackageType(package);

      final body = {
        "isSubscribed": true,
        "packageType": packageType,
        "subscriptionType": "monthly"
      };

      var response = await apiClient.patch(url: ApiUrl.subcriptionStatus(), body: body);
      if (response.statusCode == 200) {
        subcriptionStatusLoadingMethod(false);
        debugPrint("Subscription status updated successfully");
        if (response.body?['message'] != null) {
          debugPrint("API Response: ${response.body?['message']}");
        }
      } else {
        debugPrint("Failed to update subscription status: ${response.body?['message']}");
        subcriptionStatusLoadingMethod(false);
      }
    } catch (e) {
      debugPrint("Error updating subscription status: $e");
      subcriptionStatusLoadingMethod(false);
    }
  }

  String _determinePackageType(Package? package) {
    if (package == null) return "gold";

    final identifier = package.storeProduct.identifier.toLowerCase();
    final packageId = package.identifier.toLowerCase();


    if (identifier.contains("basic") || packageId.contains("basic") ||
        identifier.contains("bronze") || packageId.contains("bronze")) {
      return "bronze";
    } else if (identifier.contains("standard") || packageId.contains("standard") ||
        identifier.contains("silver") || packageId.contains("silver")) {
      return "silver";
    } else if (identifier.contains("premium") || packageId.contains("premium") ||
        identifier.contains("gold") || packageId.contains("gold") ||
        identifier.contains("pro") || packageId.contains("pro")) {
      return "gold";
    }

    return "gold";
  }

  Future<void> restorePurchases() async {
    isRestoring.value = true;

    try {
      final CustomerInfo customerInfo = await Purchases.restorePurchases();
      customer.value = customerInfo;

      if (customerInfo.entitlements.active.isNotEmpty) {
        toastMessage(message: "Purchases restored successfully!");

        // Update subscription status on backend after restore
        await subcriptionStatus();
      } else {
        toastMessage(message: "No active purchases found to restore.");
      }
    } catch (e) {
      debugPrint("Error restoring purchases: $e");
      toastMessage(message: "Failed to restore purchases");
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

  final ApiClient apiClient = serviceLocator();
  Rx<Status> subscription = Status.loading.obs;
  Rx<SubscriptionModel> typeModel = SubscriptionModel().obs;

  Future<void> getSubscription({required String monthly}) async {
    try {
      subscription(Status.loading);
      var response = await apiClient.get(url: ApiUrl.getSubscription(monthly: monthly));
      if (response.statusCode == 200) {
        typeModel.value = SubscriptionModel.fromJson(response.body);
        subscription(Status.completed);
      } else {
        subscription(Status.error);
      }
    } catch (err) {
      subscription(Status.error);
    }
  }
}*/
