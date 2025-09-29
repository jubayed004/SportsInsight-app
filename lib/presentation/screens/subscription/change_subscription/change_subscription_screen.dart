import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/subscription_plan_view.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../model/subscription_model.dart';

class ChangeSubscriptionScreen extends StatefulWidget {
  const ChangeSubscriptionScreen({super.key});

  @override
  State<ChangeSubscriptionScreen> createState() => _ChangeSubscriptionScreenState();
}

class _ChangeSubscriptionScreenState extends State<ChangeSubscriptionScreen> {
  late final SubscriptionController controller;

  @override
  void initState() {
    super.initState();
    controller = GetControllers.instance.getSubscriptionController();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await controller.refreshSubscriptionData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const CustomText(
          text: "Change Subscription",
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        leading: CustomBackButton(
          onTap: () => AppRouter.route.pop(),
        ),
      ),
      body: Obx(() => _buildBody()),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value) {
      return _buildLoadingView();
    }

    // Show current subscription info if user has RevenueCat subscription
    if (controller.hasActiveRevenueCatSubscription) {
      return _buildCurrentSubscriptionView();
    }

    // Handle different status states
    switch (controller.status.value) {
      case SubscriptionStatus.error:
        return _buildErrorView();
      case SubscriptionStatus.noSubscription:
      case SubscriptionStatus.activeAPI:
        return _buildSubscriptionPlansView();
      default:
        return _buildSubscriptionPlansView();
    }
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpinKitCircle(
            color: AppColors.primaryColor,
            size: 40.0,
          ),
          const Gap(16),
          const Text(
            "Loading subscription options...",
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: ErrorCard(
        onTap: _initializeData,
        text: controller.errorMessage.value.isNotEmpty
            ? controller.errorMessage.value
            : "Unable to load subscription plans",
      ),
    );
  }

  Widget _buildCurrentSubscriptionView() {
    final entitlement = controller.activeEntitlement;
    final daysRemaining = controller.getDaysRemaining();
    final expirationDate = controller.getFormattedExpirationDate();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Current subscription card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.primaryColor.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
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
                  controller.getSubscriptionType(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Gap(8),
                Text(
                  daysRemaining,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const Gap(4),
                Text(
                  "Renews: $expirationDate",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const Gap(32),

          // Information card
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
                Icon(Icons.info_outline, color: Colors.blue[700], size: 28),
                const Gap(12),
                Text(
                  "Subscription Management",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const Gap(8),
                Text(
                  "Your subscription is managed through the app store. To change your plan, "
                      "you can cancel your current subscription and purchase a new one, or upgrade "
                      "directly through the store.",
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

          // Action buttons
          Column(
            children: [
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
                  onPressed: () => AppRouter.route.pushNamed(RoutePath.subscriptionScreen),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text("View Available Plans"),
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

              const Gap(16),

              // Restore purchases
              Obx(() => SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: controller.isRestoring.value
                      ? null
                      : () => _restorePurchases(),
                  icon: controller.isRestoring.value
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.refresh),
                  label: Text(
                      controller.isRestoring.value
                          ? "Restoring..."
                          : "Restore Purchases"
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPlansView() {
    final plans = controller.typeModel.value.data?.subscriptionPlans ?? [];
    final packages = controller.availablePackages;

    if (plans.isEmpty && packages.isEmpty) {
      return Center(
        child: NoDataCard(
          onTap: _initializeData,
          text: "No subscription plans available",
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header
          const Text(
            "Choose Your New Plan",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),

          const Gap(8),

          Text(
            "Upgrade or change your subscription plan",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),

          const Gap(32),

          // Current plan indicator (if user has API subscription)
          if (controller.hasActiveAPISubscription) ...[
            _buildCurrentPlanIndicator(),
            const Gap(24),
          ],

          // Subscription plans
          if (plans.isNotEmpty)
            _buildAPIPlans(plans)
          else
            _buildRevenueCatPlans(packages),

          const Gap(32),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Column(
              children: [
                Icon(Icons.warning_amber, color: Colors.amber[700]),
                const Gap(8),
                Text(
                  "Important Notice",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[700],
                  ),
                ),
                const Gap(4),
                Text(
                  "When you change your subscription, your new plan will take effect immediately. "
                      "Your previous subscription will be canceled and you'll be charged for the new plan.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.amber[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlanIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green[600]),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Current Plan",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
                const Gap(2),
                Text(
                  "API Subscription - Active",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAPIPlans(List<SubscriptionPlanItem> plans) {
    return Column(
      children: plans.asMap().entries.map((entry) {
        final index = entry.key;
        final plan = entry.value;
        final package = controller.findMatchingPackage(plan.subscriptionType ?? "");

        return Container(
          margin: EdgeInsets.only(bottom: index < plans.length - 1 ? 16 : 0),
          child: SubscriptionPlanCard(
            plan: plan,
            package: package,
            controller: controller,
            isPopular: index == 1,
            onPurchase: () => _handlePlanChange(package, plan),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRevenueCatPlans(List<Package> packages) {
    return Column(
      children: packages.asMap().entries.map((entry) {
        final index = entry.key;
        final package = entry.value;

        return Container(
          margin: EdgeInsets.only(bottom: index < packages.length - 1 ? 16 : 0),
          child: SubscriptionPlanCard(
            package: package,
            controller: controller,
            isPopular: index == 1,
            onPurchase: () => _handlePlanChange(package, null),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _handlePlanChange(Package? package, SubscriptionPlanItem? plan) async {
    if (package == null) {
      _showError("This plan is currently unavailable");
      return;
    }

    final confirmed = await _showChangeConfirmationDialog(package);
    if (!confirmed) return;

    final success = await controller.purchasePackage(package);
    if (success && mounted) {
      _showSuccessDialog();
    }
  }

  Future<bool> _showChangeConfirmationDialog(Package package) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Subscription"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Are you sure you want to change your subscription?"),
            const Gap(12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "New Plan: ${package.storeProduct.title}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text("Price: ${package.storeProduct.priceString}"),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: const Text(
              "Continue",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showAvailablePlans() {
    // Navigate to subscription screen to show available plans
    AppRouter.route.pushNamed(RoutePath.subscriptionScreen);
  }

  Future<void> _restorePurchases() async {
    final success = await controller.restorePurchases();
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Purchases restored successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green[600]),
            const Gap(8),
            const Text("Success!"),
          ],
        ),
        content: const Text(
            "Your subscription has been changed successfully. "
                "You now have access to all features of your new plan."
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AppRouter.route.goNamed(RoutePath.navigationPage);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: const Text(
              "Continue",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}