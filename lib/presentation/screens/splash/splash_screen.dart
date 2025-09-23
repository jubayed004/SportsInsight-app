import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/presentation/components/custom_image/custom_image.dart';
import 'package:betwise_app/presentation/widget/custom_text/custom_text.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final DBHelper dbHelper = serviceLocator();
  final globalController = GetControllers.instance.getGlobalController();
  final profileController = GetControllers.instance.getProfileController();
  final subscriptionController = GetControllers.instance.getSubscriptionController();

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
    GetControllers.instance.getGlobalController();
  }

  Future<void> checkLoginStatus() async {
    final token = await dbHelper.getToken();

    await Future.delayed(const Duration(seconds: 2));

    try {
      if (token.isNotEmpty && !(JwtDecoder.isExpired(token))) {
        // User is logged in, check subscription status
        await _checkSubscriptionAndNavigate();
      } else {
        // User is not logged in
        AppRouter.route.goNamed(RoutePath.onboardingScreen);
      }
    } catch (e) {
      debugPrint("Error in splash screen: $e");
      // Fallback to onboarding on error
      AppRouter.route.goNamed(RoutePath.onboardingScreen);
    }
  }

  Future<void> _checkSubscriptionAndNavigate() async {
    try {
      // Initialize RevenueCat and get customer info
      await Future.wait([
        subscriptionController.fetchSubscription(),
        subscriptionController.fetchCustomerInfo(),
      ]);

      // Check RevenueCat subscription status first
      if (subscriptionController.hasActiveSubscription) {
        // User has active RevenueCat subscription
        debugPrint("User has active RevenueCat subscription");
        AppRouter.route.goNamed(RoutePath.navigationPage);
        return;
      }

      // If no RevenueCat subscription, check API subscription as fallback
      if (subscriptionController.hasActiveSubscription) {
        await profileController.getProfile();
        if (profileController.profile.value.data?.isSubscribed ?? false) {
          // User has API subscription but not RevenueCat
          debugPrint("User has API subscription");
          AppRouter.route.goNamed(RoutePath.navigationPage);
        } else {
          // User has no subscription
          debugPrint("User has no subscription");
          AppRouter.route.goNamed(RoutePath.subscriptionScreen);
        }
      } else {
        // API call failed, but user is logged in - go to main app
        debugPrint("API call failed, navigating to main app");
        AppRouter.route.goNamed(RoutePath.navigationPage);
      }
    } catch (e) {
      debugPrint("Error checking subscription: $e");
      // On error, default to navigation page for logged in users
      AppRouter.route.goNamed(RoutePath.navigationPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                  alignment: Alignment.center,
                  child: Assets.images.splashimage.image(width: 230.w)
              ),
              const Gap(12),
            ],
          ),
        ),
      ),
    );
  }
}