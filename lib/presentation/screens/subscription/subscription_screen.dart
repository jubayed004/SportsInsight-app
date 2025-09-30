import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_internet_card.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/active_subcription_view.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/subcription_header.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/subscription_plan_view.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'model/subscription_model.dart';
import 'controller/subscription_controller.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with SingleTickerProviderStateMixin {
  late final SubscriptionController controller;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    controller = GetControllers.instance.getSubscriptionController();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _initializeScreen();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeScreen() async {
    // Defer initialization until after the current build phase
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Refresh subscription data
      await controller.refreshSubscriptionData();

      if (!mounted) return;

      // Check if user already has active subscription after refresh
      if (controller.hasActiveSubscription) {
        _navigateToMain();
        return;
      }

      if (mounted) {
        _animationController.forward();
      }
    });
  }

  void _navigateToMain() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppRouter.route.goNamed(RoutePath.navigationPage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: controller.hasActiveSubscription
            ? IconButton(
          icon: const Icon(Icons.close, color: Colors.black54),
          onPressed: () => AppRouter.route.pop(),
        )
            : null,
        actions: [
          if (!controller.hasActiveSubscription)
            TextButton(
              onPressed: _showRestorePurchasesDialog,
              child: Text(
                "Restore",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: Obx(() => _buildBody()),
    );
  }

  Widget _buildBody() {
    // Handle loading state
    if (controller.isLoading.value && !controller.isInitialized.value) {
      return _buildLoadingView();
    }

    // Handle active subscription
    if (controller.hasActiveSubscription) {
      return ActiveSubscriptionView(controller: controller);
    }

    // Handle different status states
    switch (controller.status.value) {
      case SubscriptionStatus.error:
        return _buildErrorView();
      case SubscriptionStatus.noSubscription:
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
            size: 50.0,
          ),
          const Gap(16),
          const Text(
            "Loading subscription plans...",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    if (controller.lastError.value == SubscriptionError.networkError) {
      return Center(
        child: NoInternetCard(
          onTap: () => controller.refreshSubscriptionData(),
        ),
      );
    }

    return Center(
      child: ErrorCard(
        onTap: () => controller.refreshSubscriptionData(),
        text: controller.errorMessage.value.isNotEmpty
            ? controller.errorMessage.value
            : "Something went wrong. Please try again.",
      ),
    );
  }

  Widget _buildSubscriptionPlansView() {
    final plans = controller.typeModel.value.data?.subscriptionPlans ?? [];
    final packages = controller.availablePackages;

    if (plans.isEmpty && packages.isEmpty) {
      return Center(
        child: NoDataCard(
          onTap: () => controller.refreshSubscriptionData(),
          text: "No subscription plans available",
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // Header
            const SubscriptionHeader(),
            const Gap(32),

            // Subscription Plans
            if (plans.isNotEmpty)
              _buildAPIPlans(plans)
            else
              _buildRevenueCatPlans(packages),

            const Gap(24),

            // Footer
            _buildFooter(),
          ],
        ),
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
            isPopular: index == 1, // Make middle plan popular
            onPurchase: () => _handlePurchase(package, plan),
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
            isPopular: index == 1, // Make middle plan popular
            onPurchase: () => _handlePurchase(package, null),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        // Terms and Privacy
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            const Text(
              "By subscribing, you agree to our ",
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            GestureDetector(
              onTap: _openTermsOfService,
              child: Text(
                "Terms of Service",
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const Text(
              " and ",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            GestureDetector(
              onTap: _openPrivacyPolicy,
              child: Text(
                "Privacy Policy",
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const Gap(16),

        // Subscription info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      "Subscription will auto-renew unless cancelled 24 hours before renewal.",
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
              const Gap(4),
              Row(
                children: [
                  Icon(Icons.cancel_outlined, size: 16, color: Colors.grey[600]),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      "Cancel anytime in your device's subscription settings.",
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handlePurchase(Package? package, SubscriptionPlanItem? plan) async {
    if (package == null) {
      _showError("This plan is currently unavailable. Please try again later.");
      return;
    }

    final success = await controller.purchasePackage(package);
    if (success && mounted) {
      _navigateToMain();
    }
  }

  void _showRestorePurchasesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Restore Purchases"),
        content: const Text(
            "This will restore any previous purchases you made with this Apple ID or Google account. "
                "Make sure you're signed in with the same account you used for the original purchase."
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          Obx(() => ElevatedButton(
            onPressed: controller.isRestoring.value
                ? null
                : () async {
              Navigator.pop(context);
              final success = await controller.restorePurchases();
              if (success && mounted) {
                _navigateToMain();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: controller.isRestoring.value
                ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Text("Restore", style: TextStyle(color: Colors.white)),
          )),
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

  void _openTermsOfService() {
    // Implement terms of service link
    debugPrint("Open Terms of Service");
  }

  void _openPrivacyPolicy() {
    // Implement privacy policy link
    debugPrint("Open Privacy Policy");
  }
}