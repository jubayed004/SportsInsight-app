
import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final DBHelper dbHelper = serviceLocator<DBHelper>();
  final profileController = GetControllers.instance.getProfileController();
  late final SubscriptionController subscriptionController;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    subscriptionController = GetControllers.instance.getSubscriptionController();

    _setupAnimations();
    _startSplashSequence();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeIn),
    ));
  }

  Future<void> _startSplashSequence() async {
    // Start animations
    _animationController.forward();

    // Minimum splash screen time
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    // Check authentication and subscription
    await _checkLoginAndSubscription();
  }

  Future<void> _checkLoginAndSubscription() async {
    if (_isNavigating) return;

    try {
      // Check authentication first
      final token = await dbHelper.getToken() ?? "";
      if (token.isEmpty || JwtDecoder.isExpired(token)) {
        await _navigateToOnboarding();
        return;
      }

      // User is authenticated, now check subscription status
      await _checkSubscriptionAndNavigate();

    } catch (e) {
      debugPrint("Splash screen error: $e");
      await _navigateToOnboarding();
    }
  }

  Future<void> _checkSubscriptionAndNavigate() async {
    try {
      // Initialize subscription system and fetch profile
      await Future.wait([
        subscriptionController.refreshSubscriptionData(),
        profileController.getProfile(),
      ], eagerError: false); // Don't fail if one request fails

      if (!mounted || _isNavigating) return;

      // Check subscription status from multiple sources
      final subscriptionStatus = _determineSubscriptionStatus();

      switch (subscriptionStatus) {
        case UserSubscriptionStatus.activeRevenueCat:
        case UserSubscriptionStatus.activeAPI:
        case UserSubscriptionStatus.activeBoth:
          debugPrint("User has active subscription: $subscriptionStatus");
          await _navigateToMain();
          break;

        case UserSubscriptionStatus.expired:
          debugPrint("User subscription expired");
          await _navigateToSubscription("Your subscription has expired");
          break;

        case UserSubscriptionStatus.none:
          debugPrint("User has no subscription");
          await _navigateToSubscription("Subscribe to access premium features");
          break;

        case UserSubscriptionStatus.error:
        default:
          debugPrint("Error checking subscription status");
          // In case of error, allow access but prompt for subscription
          await _navigateToSubscription("Unable to verify subscription");
          break;
      }

    } catch (e) {
      debugPrint("Error checking subscription: $e");
      // On error, navigate to subscription screen as fallback
      await _navigateToSubscription("Please check your subscription");
    }
  }

  UserSubscriptionStatus _determineSubscriptionStatus() {
    try {
      final hasRevenueCat = subscriptionController.hasActiveRevenueCatSubscription;
      final hasAPI = _checkAPISubscription();

      if (hasRevenueCat && hasAPI) {
        return UserSubscriptionStatus.activeBoth;
      } else if (hasRevenueCat) {
        return UserSubscriptionStatus.activeRevenueCat;
      } else if (hasAPI) {
        return UserSubscriptionStatus.activeAPI;
      } else if (_isSubscriptionExpired()) {
        return UserSubscriptionStatus.expired;
      } else {
        return UserSubscriptionStatus.none;
      }
    } catch (e) {
      debugPrint("Error determining subscription status: $e");
      return UserSubscriptionStatus.error;
    }
  }

  bool _checkAPISubscription() {
    try {
      final profile = profileController.profile.value.data;
      if (profile?.isSubscribed != true) return false;

      // Check if subscription is not expired
      final endDate = profile?.subscriptionEndDate;
      if (endDate == null) return false;

      return endDate.isAfter(DateTime.now());
    } catch (e) {
      debugPrint("Error checking API subscription: $e");
      return false;
    }
  }

  bool _isSubscriptionExpired() {
    try {
      final profile = profileController.profile.value.data;
      final endDate = profile?.subscriptionEndDate;

      // If user had a subscription but it's expired
      return profile?.isSubscribed == true &&
          endDate != null &&
          endDate.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  Future<void> _navigateToOnboarding() async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;

    try {
      context.goNamed(RoutePath.onboardingScreen);
    } catch (e) {
      debugPrint("Navigation error to onboarding: $e");
    }
  }

  Future<void> _navigateToMain() async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;

    try {
      context.goNamed(RoutePath.navigationPage);
    } catch (e) {
      debugPrint("Navigation error to main: $e");
    }
  }

  Future<void> _navigateToSubscription([String? message]) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;

    try {
      // You can pass the message as an extra parameter if needed
      context.goNamed(RoutePath.subscriptionScreen);

      // Show message if provided
      if (message != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: AppColors.primaryColor,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        });
      }
    } catch (e) {
      debugPrint("Navigation error to subscription: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // App logo with animation
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Assets.images.splashimage.image(width: 230.w),
                      ),

                      const Gap(24),

                      // Loading indicator
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 3,
                          backgroundColor: Colors.white.withOpacity(0.3),
                        ),
                      ),

                      const Gap(16),

                      // Loading text
                      Text(
                        "Loading...",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Enum for subscription status
enum UserSubscriptionStatus {
  none,
  activeRevenueCat,
  activeAPI,
  activeBoth,
  expired,
  error,
}


/*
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
*/
