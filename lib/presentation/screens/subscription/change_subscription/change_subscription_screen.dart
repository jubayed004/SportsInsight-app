import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_internet_card.dart';
import 'package:betwise_app/presentation/screens/subscription/change_subscription/widgets/custom_tabbar.dart';
import 'package:betwise_app/presentation/screens/subscription/change_subscription/widgets/subscription_plan_view.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../profile/model/profile_model.dart';
import '../model/subscription_model.dart';

class ChangeSubscriptionScreen extends StatefulWidget {
  const ChangeSubscriptionScreen({super.key});

  @override
  _ChangeSubscriptionScreenState createState() => _ChangeSubscriptionScreenState();
}

class _ChangeSubscriptionScreenState extends State<ChangeSubscriptionScreen> with TickerProviderStateMixin {
  final controller = GetControllers.instance.getSubscriptionController();
  late TabController _tabController;
  late TabController _tabController1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController1 = TabController(length: 1, vsync: this); // Only Monthly

    // Initialize RevenueCat data
    _initializeRevenueCat();
  }

  void _initializeRevenueCat() async {
    await Future.wait([
      controller.getSubscription(monthly: 'monthly'),
      controller.fetchSubscription(),
      controller.fetchCustomerInfo(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tabController1.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          centerTitle: true,
          title: CustomText(
            text: "Change Subscription",
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          leading: CustomBackButton(
            onTap: () {
              AppRouter.route.pop();
            },
          )),
      backgroundColor: Colors.white,
      body: Obx(() {
        // Show loading if either API or RevenueCat is loading
        if (controller.subscription.value == Status.loading ||
            controller.isLoading.value) {
          return Center(
            child: SpinKitCircle(
              color: AppColors.primaryColor,
              size: 40.0,
            ),
          );
        }

        // Show current subscription info if user has RevenueCat subscription
        if (controller.hasActiveSubscription) {
          return _buildCurrentSubscriptionInfo();
        }

        // Handle API subscription status for non-RevenueCat users
        switch (controller.subscription.value) {
          case Status.internetError:
            return NoInternetCard(onTap: () => controller.getSubscription(monthly: ''));
          case Status.noDataFound:
            return Center(
                child: NoDataCard(onTap: () => controller.getSubscription(monthly: '')));
          case Status.error:
            return ErrorCard(onTap: () => controller.getSubscription(monthly: ''));
          case Status.completed:
            return _buildSubscriptionPlansView();
          default:
            return _buildSubscriptionPlansView();
        }
      }),
    );
  }

  Widget _buildCurrentSubscriptionInfo() {
    final entitlement = controller.activeEntitlement;
    final daysRemaining = controller.getDaysRemaining();
    final expirationDate = controller.getFormattedDate(entitlement?.expirationDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Current Subscription Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor, AppColors.primaryColor.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(Icons.verified, size: 48, color: Colors.white),
                const Gap(16),
                const Text(
                  "Current Subscription",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Gap(8),
                Text(
                  daysRemaining,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const Gap(8),
                Text(
                  "Expires: $expirationDate",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const Gap(24),

          // Information Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 32),
                const Gap(12),
                Text(
                  "Subscription Management",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const Gap(8),
                Text(
                  "Your subscription is managed through the app store. To change or cancel your subscription, please use the store settings.",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[600],
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const Gap(24),

          // Action Buttons
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.launchManageSubscriptions(),
              icon: const Icon(Icons.settings),
              label: const Text("Manage in App Store"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const Gap(12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                // Show available subscription options
                AppRouter.route.pushNamed(RoutePath.subscriptionScreen);
              },
              icon: const Icon(Icons.swap_horiz),
              label: const Text("View Other Plans"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                side: BorderSide(color: AppColors.primaryColor),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const Gap(12),

          Obx(() => SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: controller.isRestoring.value
                  ? null
                  : () => controller.restorePurchases(),
              icon: controller.isRestoring.value
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.refresh),
              label: Text(controller.isRestoring.value ? "Restoring..." : "Restore Purchases"),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPlansView() {
    final List<SubscriptionPlanItem> data = controller.typeModel.value.data?.subscriptionPlans ?? [];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 24.0, left: 14, right: 14),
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
                            (data[0].subscriptionType ?? ""),
                            (data[1].subscriptionType ?? ""),
                            (data[2].subscriptionType ?? ""),
                          ],
                        ),
                        const Gap(24),
                        SizedBox(
                          height: MediaQuery.of(context).size.height / 2,
                          child: TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: _tabController,
                            children: [
                              _buildRevenueCatPlanView(data[0] ?? SubscriptionPlanItem()),
                              _buildRevenueCatPlanView(data[1] ?? SubscriptionPlanItem()),
                              _buildRevenueCatPlanView(data[2] ?? SubscriptionPlanItem()),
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
    );
  }

  Widget _buildRevenueCatPlanView(SubscriptionPlanItem planData) {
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
                  : () => _handleSubscriptionChange(package, planData),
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
                  : Text(
                package == null ? "Not Available" : "Change to This Plan",
                style: const TextStyle(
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

  void _handleSubscriptionChange(Package? package, dynamic planData) async {
    if (package != null) {
      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Change Subscription"),
          content: const Text("This will start a new subscription. Your current subscription will continue until it expires, then the new one will take effect."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Continue"),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await controller.purchasePackage(package);
      }
    } else {
      Get.snackbar(
        "Error",
        "This subscription plan is not available through RevenueCat.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Package? _findMatchingPackage(String planId) {
    final offerings = controller.allOfferings.value;

    for (final offering in offerings.values) {
      for (final package in offering.availablePackages) {
        if (package.storeProduct.identifier.contains(planId) ||
            package.identifier.contains(planId) ||
            package.storeProduct.identifier == planId ||
            package.identifier == planId) {
          return package;
        }
      }
    }
    return null;
  }
}