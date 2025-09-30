import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SubscriptionStatusScreen extends StatefulWidget {
  const SubscriptionStatusScreen({super.key});

  @override
  State<SubscriptionStatusScreen> createState() => _SubscriptionStatusScreenState();
}

class _SubscriptionStatusScreenState extends State<SubscriptionStatusScreen> {
  late final SubscriptionController controller;
  final profileController = GetControllers.instance.getProfileController();

  @override
  void initState() {
    super.initState();
    controller = GetControllers.instance.getSubscriptionController();
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Defer to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        controller.refreshSubscriptionData(),
        //profileController.getProfile(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const CustomText(
          text: "Subscription Status",
          fontWeight: FontWeight.w600,
          fontSize: 18,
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
      return Center(
        child: SpinKitCircle(
          color: AppColors.primaryColor,
          size: 40.0,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _initializeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(),
            const Gap(24),
            _buildSubscriptionDetails(),
            const Gap(24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final hasRevenueCatSub = controller.hasActiveRevenueCatSubscription;
    final hasApiSub = controller.hasActiveAPISubscription;
    final hasAnySubscription = hasRevenueCatSub || hasApiSub;

    final entitlement = controller.activeEntitlement;
    final subscriptionEndDate = hasRevenueCatSub && entitlement?.expirationDate != null
        ? DateTime.parse(entitlement!.expirationDate!)
        : profileController.profile.value.data?.subscriptionEndDate ?? DateTime.now();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: hasAnySubscription
              ? [Colors.green[400]!, Colors.green[600]!]
              : [Colors.grey[400]!, Colors.grey[600]!],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (hasAnySubscription ? Colors.green : Colors.grey)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasAnySubscription ? Icons.verified : Icons.info_outline,
              size: 32,
              color: hasAnySubscription ? Colors.green[600] : Colors.grey[600],
            ),
          ),

          const Gap(16),

          Text(
            hasAnySubscription
                ? "Subscription Active"
                : "No Active Subscription",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const Gap(8),

          if (hasAnySubscription) ...[
            Text(
              hasRevenueCatSub
                  ? controller.getDaysRemaining()
                  : "Active until ${DateFormat('MMM dd, yyyy').format(subscriptionEndDate)}",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Gap(4),

            Text(
              "Expires: ${DateFormat('MMMM dd, yyyy').format(subscriptionEndDate)}",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ] else ...[
            Text(
              "Subscribe to unlock premium features",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetails() {
    final hasRevenueCatSub = controller.hasActiveRevenueCatSubscription;
    final hasApiSub = controller.hasActiveAPISubscription;
    final entitlement = controller.activeEntitlement;

    final subscriptionType = hasRevenueCatSub
        ? controller.getSubscriptionType()
        : profileController.profile.value.data?.packageType ?? "No subscription";

    final subscriptionStartDate = hasRevenueCatSub && entitlement?.originalPurchaseDate != null
        ? DateTime.parse(entitlement!.originalPurchaseDate)
        : profileController.profile.value.data?.subscriptionStartDate ?? DateTime.now();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Subscription Details",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const Gap(16),

          _buildDetailCard("Subscription Type", subscriptionType),
          const Gap(12),
          _buildDetailCard("Status", hasRevenueCatSub || hasApiSub ? "Active" : "Inactive"),
          const Gap(12),
          _buildDetailCard("Platform", hasRevenueCatSub ? "App Store" : "API"),
          const Gap(12),
          _buildDetailCard(
              "Purchase Date",
              DateFormat('MMMM dd, yyyy').format(subscriptionStartDate)
          ),

          if (hasRevenueCatSub && entitlement != null) ...[
            const Gap(12),
            _buildDetailCard("Product ID", entitlement.productIdentifier),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            maxLines: 2,
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final hasRevenueCatSub = controller.hasActiveRevenueCatSubscription;
    final hasApiSub = controller.hasActiveAPISubscription;
    final hasAnySubscription = hasRevenueCatSub || hasApiSub;

    return Column(
      children: [
        // Primary action button
        if (hasAnySubscription) ...[
          CustomButton(
            onTap: () => _showManageSubscriptionDialog(),
            title: "Manage Subscription",
            fillColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
          const Gap(12),
          CustomButton(
            onTap: () => _showChangeSubscriptionDialog(),
            title: "Change Plan",
            fillColor: Colors.white,
            textColor: AppColors.primaryColor,
            isBorder: true,
            borderColor: AppColors.primaryColor,
          ),
        ] else ...[
          CustomButton(
            onTap: () => AppRouter.route.pushNamed(RoutePath.subscriptionScreen),
            title: "Subscribe Now",
            fillColor: AppColors.primaryColor,
            textColor: Colors.white,
          ),
        ],

        const Gap(16),

        // Restore purchases button (always show for RevenueCat users)
        Obx(() => CustomButton(
          onTap: controller.isRestoring.value
              ? (){}
              : () => _showRestorePurchasesDialog(),
          title: controller.isRestoring.value
              ? "Restoring..."
              : "Restore Purchases",
          fillColor: Colors.grey[100],
          textColor: Colors.black54,
          isBorder: true,
          borderColor: Colors.grey[300],
        )),
      ],
    );
  }

  void _showManageSubscriptionDialog() {
    final hasRevenueCatSub = controller.hasActiveRevenueCatSubscription;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Manage Subscription"),
        content: Text(
            hasRevenueCatSub
                ? "Your subscription is managed through the app store. You can cancel, modify, or view billing history in your store settings."
                : "Your subscription is managed through our system. Contact support for assistance with changes or cancellation."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (hasRevenueCatSub) {
                controller.launchManageSubscriptions();
              } else {
                // Open support or API management
                _openSupport();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: Text(
              hasRevenueCatSub ? "Open Store" : "Contact Support",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangeSubscriptionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Subscription Plan"),
        content: const Text(
            "You can upgrade or downgrade your subscription plan. Changes will take effect at your next billing cycle."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              AppRouter.route.pushNamed(RoutePath.changeSubscriptionScreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: const Text(
              "View Plans",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showRestorePurchasesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Restore Purchases"),
        content: const Text(
            "This will restore any previous purchases made with your account. "
                "Make sure you're signed in with the same account used for the original purchase."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await controller.restorePurchases();
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Purchases restored successfully!"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: const Text(
              "Restore",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _openSupport() {
    // Implement support contact functionality
    // This could open email, in-app chat, etc.
    debugPrint("Opening support...");
  }
}