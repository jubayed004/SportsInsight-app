import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_internet_card.dart';
import 'package:betwise_app/presentation/screens/subscription/change_subscription/widgets/custom_tabbar.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'model/subscription_model.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> with TickerProviderStateMixin {
  final controller = GetControllers.instance.getSubscriptionController();
  late TabController _tabController;
  late TabController _tabController1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController1 = TabController(length: 1, vsync: this);

    _initializeRevenueCat();
  }

  void _initializeRevenueCat() async {
    await Future.wait([
      controller.getSubscription(monthly: 'monthly'),
      controller.fetchSubscription(),
      controller.fetchCustomerInfo(),
    ]);

    // Check if user already has active subscription after initialization
    if (mounted && controller.hasActiveSubscription) {
      AppRouter.route.goNamed(RoutePath.navigationPage);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tabController1.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 54.0, left: 14, right: 14),
            child: Obx(() {
              if (controller.subscription.value == Status.loading || controller.isLoading.value) {
                return SizedBox(
                  height: MediaQuery.of(context).size.height - 100,
                  child: Center(
                    child: SpinKitCircle(
                      color: AppColors.primaryColor,
                      size: 40.0,
                    ),
                  ),
                );
              }

              if (controller.hasActiveSubscription) {
                return _buildActiveSubscriptionView();
              }

              switch (controller.subscription.value) {
                case Status.internetError:
                  return SizedBox(
                    height: MediaQuery.of(context).size.height - 100,
                    child: NoInternetCard(onTap: () => controller.getSubscription(monthly: 'monthly')),
                  );
                case Status.noDataFound:
                  return SizedBox(
                    height: MediaQuery.of(context).size.height - 100,
                    child: Center(
                        child: NoDataCard(onTap: () => controller.getSubscription(monthly: 'monthly'))),
                  );
                case Status.error:
                  return SizedBox(
                    height: MediaQuery.of(context).size.height - 100,
                    child: ErrorCard(onTap: () => controller.getSubscription(monthly: 'monthly')),
                  );
                case Status.completed:
                  return _buildSubscriptionPlansView();
                default:
                  return _buildSubscriptionPlansView();
              }
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveSubscriptionView() {
    final entitlement = controller.activeEntitlement;
    final daysRemaining = controller.getDaysRemaining();
    final expirationDate = controller.getFormattedDate(entitlement?.expirationDate);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor, AppColors.primaryColor.withOpacity(0.8)],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified,
              size: 64,
              color: Colors.white,
            ),
          ),
          const Gap(24),
          const Text(
            "Premium Active!",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const Gap(16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryColor.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Status:", style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(
                      daysRemaining,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Gap(8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Renewal Date:", style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(expirationDate, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          const Gap(24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => controller.launchManageSubscriptions(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("Manage Subscription", style: TextStyle(color: Colors.white)),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Obx(() => OutlinedButton(
                  onPressed: controller.isRestoring.value
                      ? null
                      : () => controller.restorePurchases(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: controller.isRestoring.value
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text("Restore"),
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPlansView() {
    final List<SubscriptionPlanItem> data = controller.typeModel.value.data?.subscriptionPlans ?? [];

    // Check if we have enough data
    if (data.length < 3) {
      return const Center(
        child: Text("Insufficient subscription data available"),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 24.0, left: 14, right: 14),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomTabbar(
                    tabController: _tabController1,
                    tabLabels: ["Monthly"],
                  ),
                  const Gap(40),
                  const Text(
                    "Choose Your Plan",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 24),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(10),
                  Text(
                    "Smart Picks. Smarter Bets.",
                    style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        color: AppColors.secondTextColor),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              SizedBox(
                height: (MediaQuery.of(context).size.height / 2) + 100,
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: _tabController1,
                  children: [
                    SizedBox(
                      height: (MediaQuery.of(context).size.height / 2) + 100,
                      child: Column(
                        children: [
                          const Gap(24),
                          CustomTabbar(
                            tabController: _tabController,
                            tabLabels: [
                              (data[0].subscriptionType ?? "Plan 1"),
                              (data[1].subscriptionType ?? "Plan 2"),
                              (data[2].subscriptionType ?? "Plan 3"),
                            ],
                          ),
                          const Gap(24),
                          SizedBox(
                            height: MediaQuery.of(context).size.height / 2,
                            child: TabBarView(
                              physics: const NeverScrollableScrollPhysics(),
                              controller: _tabController,
                              children: [
                                _buildRevenueCatPlanView(data[0]),
                                _buildRevenueCatPlanView(data[1]),
                                _buildRevenueCatPlanView(data[2]), // Fixed index
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevenueCatPlanView(SubscriptionPlanItem? planData) {
    if (planData == null) return const SizedBox();

    // Try to find matching package using subscription type
    final package = _findMatchingPackage(planData.subscriptionType ?? "");

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFFAFF9BA),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        children: [
          Text(
            planData.duration ?? "",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const Gap(8),
          Text(
            package?.storeProduct.priceString ?? "\$${planData.price ?? 0}",
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const Gap(16),
          Expanded(
            child: ListView.builder(
              itemCount: planData.features?.length ?? 0,
              itemBuilder: (context, index) {
                final feature = planData.features?[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check, color: AppColors.primaryColor, size: 16),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          feature ?? "",
                          style: const TextStyle(fontSize: 14, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Gap(16),
          Obx(() => SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isPurchasing.value
                  ? null
                  : () => _handlePurchase(package, planData),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: controller.isPurchasing.value
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text(
                "Subscribe Now",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  void _handlePurchase(Package? package, SubscriptionPlanItem planData) {
    if (package != null) {
      // Use RevenueCat package
      controller.purchasePackage(package);
    } else {
      // Show error message or try to find any available package
      debugPrint("No package found for plan: ${planData.subscriptionType}");

      // Try to use any available package as fallback
      final offerings = controller.allOfferings.value;
      Package? fallbackPackage;

      for (final offering in offerings.values) {
        if (offering.availablePackages.isNotEmpty) {
          fallbackPackage = offering.availablePackages.first;
          break;
        }
      }

      if (fallbackPackage != null) {
        controller.purchasePackage(fallbackPackage);
      } else {
        // Show error message
        Get.snackbar(
          "Error",
          "No subscription packages available. Please try again later.",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Package? _findMatchingPackage(String planId) {
    final offerings = controller.allOfferings.value;

    // Debug: Print available packages
    debugPrint("Looking for planId: $planId");
    debugPrint("Available offerings: ${offerings.keys.join(", ")}");

    for (final offering in offerings.values) {
      debugPrint("Checking offering: ${offering.identifier}");
      for (final package in offering.availablePackages) {
        debugPrint("  Package ID: ${package.identifier}");
        debugPrint("  Product ID: ${package.storeProduct.identifier}");

        // Try multiple matching strategies
        if (package.storeProduct.identifier.contains(planId.toLowerCase()) ||
            package.identifier.contains(planId.toLowerCase()) ||
            package.storeProduct.identifier.toLowerCase() == planId.toLowerCase() ||
            package.identifier.toLowerCase() == planId.toLowerCase() ||
            package.storeProduct.identifier.toLowerCase().contains(planId.toLowerCase()) ||
            package.identifier.toLowerCase().contains(planId.toLowerCase())) {
          debugPrint("  ✓ Match found!");
          return package;
        }
      }
    }

    // If no exact match, try to get any available package as fallback
    debugPrint("No exact match found, trying fallback...");
    for (final offering in offerings.values) {
      if (offering.availablePackages.isNotEmpty) {
        final package = offering.availablePackages.first;
        debugPrint("Using fallback package: ${package.identifier}");
        return package;
      }
    }

    debugPrint("No packages found at all!");
    return null;
  }}