import 'package:betwise_app/presentation/screens/subscription/model/subscription_model.dart';
import 'package:betwise_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionPlanCard extends StatelessWidget {
  final SubscriptionPlanItem? plan;
  final Package? package;
  final SubscriptionController controller;
  final bool isPopular;
  final VoidCallback onPurchase;

  const SubscriptionPlanCard({
    super.key,
    this.plan,
    this.package,
    required this.controller,
    this.isPopular = false,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    final title = plan?.subscriptionType ?? _getPackageTitle();
    final price = package?.storeProduct.priceString ?? "\${plan?.price ?? 0}";
    final duration = plan?.duration ?? _getPackageDuration();
    final features = plan?.features ?? _getPackageFeatures();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPopular ? AppColors.primaryColor : Colors.grey[300]!,
          width: isPopular ? 2 : 1,
        ),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Popular badge
          if (isPopular)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: const Text(
                  "MOST POPULAR",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

          // Main content
          Padding(
            padding: EdgeInsets.only(
              top: isPopular ? 40 : 24,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plan title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isPopular ? AppColors.primaryColor : Colors.black87,
                  ),
                ),

                const Gap(8),

                // Price and duration
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Gap(4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        "/ $duration",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),

                const Gap(20),

                // Features
                ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),

                const Gap(24),

                // Purchase button
                Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isPurchasing.value ? null : onPurchase,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPopular
                          ? AppColors.primaryColor
                          : Colors.white,
                      foregroundColor: isPopular
                          ? Colors.white
                          : AppColors.primaryColor,
                      side: isPopular
                          ? null
                          : BorderSide(color: AppColors.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: isPopular ? 2 : 0,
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
                      "Subscribe Now",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isPopular ? Colors.white : AppColors.primaryColor,
                      ),
                    ),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPackageTitle() {
    if (package == null) return "Premium Plan";

    final identifier = package!.identifier.toLowerCase();
    if (identifier.contains('bronze') || identifier.contains('basic')) {
      return "Bronze Plan";
    } else if (identifier.contains('silver') || identifier.contains('standard')) {
      return "Silver Plan";
    } else if (identifier.contains('gold') || identifier.contains('premium')) {
      return "Gold Plan";
    }

    return "Premium Plan";
  }

  String _getPackageDuration() {
    if (package == null) return "month";

    final identifier = package!.storeProduct.identifier.toLowerCase();
    if (identifier.contains('annual') || identifier.contains('year')) {
      return "year";
    }

    return "month";
  }

  List<String> _getPackageFeatures() {
    if (package == null) return ["Access to all features"];

    final identifier = package!.identifier.toLowerCase();

    if (identifier.contains('bronze') || identifier.contains('basic')) {
      return [
        "Basic predictions",
        "Email support",
        "Daily tips",
      ];
    } else if (identifier.contains('silver') || identifier.contains('standard')) {
      return [
        "Advanced predictions",
        "Priority support",
        "Daily tips & analysis",
        "Custom notifications",
      ];
    } else {
      return [
        "Premium predictions",
        "24/7 priority support",
        "Advanced analytics",
        "Custom notifications",
        "Expert insights",
        "Ad-free experience",
      ];
    }
  }}