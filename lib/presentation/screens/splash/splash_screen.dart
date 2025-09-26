import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart'; // Make sure this is imported
import 'package:jwt_decoder/jwt_decoder.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final DBHelper dbHelper = serviceLocator<DBHelper>();
  final profileController = GetControllers.instance.getProfileController();
  final subscriptionController = GetControllers.instance.getSubscriptionController();

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    try {
      final token = await dbHelper.getToken() ?? "";
      if (token.isEmpty || JwtDecoder.isExpired(token)) {
        if (!mounted) return;
        context.goNamed(RoutePath.onboardingScreen);
        return;
      }
      await _checkSubscriptionAndNavigate();
    } catch (e) {
      if (!mounted) return;
      context.goNamed(RoutePath.onboardingScreen);
    }
  }

  Future<void> _checkSubscriptionAndNavigate() async {
    try {
      await Future.wait([
        subscriptionController.fetchCustomerInfo(),
        profileController.getProfile(),
      ]);

      final hasRevenueCatSubscription = subscriptionController.hasActiveSubscription;
      final hasApiSubscription = profileController.profile.value.data?.isSubscribed ?? false;

      if (!mounted) return;

      if (hasRevenueCatSubscription || hasApiSubscription) {
        debugPrint("User has active subscription");
        context.goNamed(RoutePath.navigationPage);
      } else {
        debugPrint("User does NOT have subscription");
        context.goNamed(RoutePath.subscriptionScreen);
      }
    } catch (e) {
      debugPrint("Error checking subscription: $e");
      if (!mounted) return;
      context.goNamed(RoutePath.subscriptionScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                child: Assets.images.splashimage.image(width: 230.w),
              ),
              const Gap(12),
            ],
          ),
        ),
      ),
    );
  }
}
