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
}