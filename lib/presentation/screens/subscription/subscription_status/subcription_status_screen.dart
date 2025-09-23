import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/helper/dialog/show_custom_animated_dialog.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SubscriptionStatusScreen extends StatefulWidget {
  SubscriptionStatusScreen({super.key});

  @override
  State<SubscriptionStatusScreen> createState() => _SubscriptionStatusScreenState();
}

class _SubscriptionStatusScreenState extends State<SubscriptionStatusScreen> {
  final profileController = GetControllers.instance.getProfileController();
  final controller = GetControllers.instance.getSubscriptionController();

  @override
  void initState() {
    super.initState();
    // Initialize RevenueCat data when screen loads
    profileController.getProfile();
    _initializeSubscriptionData();
  }

  void _initializeSubscriptionData() async {
    await Future.wait([
      controller.fetchSubscription(),
      controller.fetchCustomerInfo(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          title: CustomText(
            text: "Subscription status",
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          leading: CustomBackButton(
            onTap: () {
              AppRouter.route.pop();
            },
          )),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Obx(() {
          // Check if user has RevenueCat subscription
          final hasRevenueCatSub = controller.hasActiveSubscription;
          final entitlement = controller.activeEntitlement;

          // Use RevenueCat data if available, otherwise use profile data
          final subscriptionEndDate = hasRevenueCatSub && entitlement?.expirationDate != null
              ? DateTime.parse(entitlement!.expirationDate!)
              : profileController.profile.value.data?.subscriptionEndDate ?? DateTime.now();

          final subscriptionStartDate = hasRevenueCatSub && entitlement?.originalPurchaseDate != null
              ? DateTime.parse(entitlement!.originalPurchaseDate!)
              : profileController.profile.value.data?.subscriptionStartDate ?? DateTime.now();

          final subscriptionType = hasRevenueCatSub
              ? "Premium (RevenueCat)"
              : profileController.profile.value.data?.packageType?? "No subscription";

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 135,
                padding: EdgeInsets.only(left: 10),
                decoration: BoxDecoration(
                    color: hasRevenueCatSub ? Color(0xfffffbeb) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withAlpha(50), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 24,
                        spreadRadius: 0,
                        offset: Offset(4, 4),
                      ),
                    ]),
                child: Stack(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Assets.icons.subtwoicon.svg(),
                        ),
                        Gap(10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomText(
                                text: hasRevenueCatSub
                                    ? "Your premium subscription is active until:"
                                    : "Your subscription is active until:",
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              CustomText(
                                text: DateFormat('MMMM dd, yyyy').format(subscriptionEndDate),
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                              ),
                              if (hasRevenueCatSub) ...[
                                Gap(4),
                                CustomText(
                                  text: controller.getDaysRemaining(),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryColor,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(right: 0, bottom: 0, child: Assets.icons.subicon.svg())
                  ],
                ),
              ),
              Gap(20),
              CustomText(
                text: "Subscription Type",
                fontSize: 14,
                fontWeight: FontWeight.w400,
                bottom: 8,
              ),
              SizedBox(
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide.none, gapPadding: 100),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: CustomText(
                      text: subscriptionType,
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      textAlign: TextAlign.start,
                      color: AppColors.secondTextColor,
                    ),
                  ),
                ),
              ),
              CustomText(
                text: "Last Purchase Date",
                fontSize: 14,
                fontWeight: FontWeight.w400,
                bottom: 8,
                top: 8,
              ),
              SizedBox(
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide.none, gapPadding: 100),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: CustomText(
                      text: DateFormat('MMMM dd, yyyy').format(subscriptionStartDate),
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      textAlign: TextAlign.start,
                      color: AppColors.secondTextColor,
                    ),
                  ),
                ),
              ),
              CustomText(
                text: "Subscription Expiry Date",
                fontSize: 14,
                fontWeight: FontWeight.w400,
                bottom: 8,
                top: 8,
              ),
              SizedBox(
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide.none, gapPadding: 100),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: CustomText(
                      text: DateFormat('MMMM dd, yyyy').format(subscriptionEndDate),
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      textAlign: TextAlign.start,
                      color: AppColors.secondTextColor,
                    ),
                  ),
                ),
              ),
              Gap(20),
              // Renew Subscription Button
              CustomButton(
                onTap: () {
                  showCustomAnimatedDialog(
                    animationSrc: "assets/images/warning.png",
                    context: context,
                    title: "Renew Subscription",
                    subtitle: hasRevenueCatSub
                        ? "Your subscription will renew automatically through the app store. You can manage it in your store settings."
                        : "Would you like to renew your subscription now to avoid interruption?",
                    actionButton: [
                      CustomButton(
                        width: double.infinity,
                        height: 36,
                        fillColor: Colors.white,
                        borderWidth: 1,
                        borderColor: AppColors.greenColor,
                        onTap: () {
                          AppRouter.route.pop();
                        },
                        textColor: AppColors.greenColor,
                        title: "Cancel",
                        isBorder: true,
                        fontSize: 14,
                      ),
                      CustomButton(
                        width: double.infinity,
                        height: 36,
                        onTap: () async {
                          AppRouter.route.pop();

                          if (hasRevenueCatSub) {
                            // For RevenueCat subscriptions, redirect to store management
                            await controller.launchManageSubscriptions();
                          } else {
                            // For API subscriptions, go to subscription screen to purchase new
                            AppRouter.route.pushNamed(RoutePath.subscriptionScreen);
                          }
                        },
                        title: hasRevenueCatSub ? "Manage in Store" : "Renew Now",
                        fontSize: 14,
                      ),
                    ],
                  );
                },
                title: hasRevenueCatSub ? "Manage Subscription" : "Renew Subscription",
              ),
              Gap(20),
              // Change Subscription Button
              CustomButton(
                onTap: () {
                  showCustomAnimatedDialog(
                    animationSrc: "assets/images/warning.png",
                    context: context,
                    title: "Change Subscription",
                    subtitle: hasRevenueCatSub
                        ? "To change your subscription, you can cancel your current one in the store and purchase a new plan."
                        : "Are you sure you want to change your subscription plan?",
                    actionButton: [
                      CustomButton(
                        width: double.infinity,
                        height: 36,
                        fillColor: Colors.white,
                        borderWidth: 1,
                        borderColor: AppColors.greenColor,
                        onTap: () {
                          AppRouter.route.pop();
                        },
                        textColor: AppColors.greenColor,
                        title: "Cancel",
                        isBorder: true,
                        fontSize: 14,
                      ),
                      CustomButton(
                        width: double.infinity,
                        height: 36,
                        onTap: () async {
                          AppRouter.route.pop();

                          if (hasRevenueCatSub) {
                            // For RevenueCat, go to subscription screen to see other options
                            AppRouter.route.pushNamed(RoutePath.subscriptionScreen);
                          } else {
                            // For API subscriptions, go to change subscription screen
                            AppRouter.route.pushNamed(RoutePath.changeSubscriptionScreen);
                          }
                        },
                        title: "Continue",
                        fontSize: 14,
                      ),
                    ],
                  );
                },
                title: "Change Subscription",
                fillColor: Colors.white,
                isBorder: true,
                textColor: AppColors.greenColor,
              ),
              if (hasRevenueCatSub) ...[
                Gap(20),
                // Restore Purchases Button for RevenueCat
                Obx(() => CustomButton(
                  onTap: ()=>controller.isRestoring.value
                      ? null
                      : controller.restorePurchases,
                  title: controller.isRestoring.value
                      ? "Restoring..."
                      : "Restore Purchases",
                  fillColor: Colors.grey[100],
                  textColor: Colors.black54,
                  isBorder: true,
                )),
              ],
            ],
          );
        }),
      ),
    );
  }
}