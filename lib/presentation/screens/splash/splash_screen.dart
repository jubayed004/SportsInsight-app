import 'package:vetbets_app/controller/get_controllers.dart';
import 'package:vetbets_app/core/custom_assets/assets.gen.dart';
import 'package:vetbets_app/core/dependency/get_it_injection.dart';
import 'package:vetbets_app/core/route/route_path.dart';
import 'package:vetbets_app/core/route/routes.dart';
import 'package:vetbets_app/helper/local_db/local_db.dart';
import 'package:vetbets_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../profile/controller/profile_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final DBHelper dbHelper = serviceLocator<DBHelper>();
  late final SubscriptionController subscriptionController;
  late final ProfileController profileController;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    subscriptionController = GetControllers.instance.getSubscriptionController();
    profileController = GetControllers.instance.getProfileController();
    _setupAnimations();
    _startSplashSequence();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.2, 0.8, curve: Curves.easeIn)),
    );
  }

  Future<void> _startSplashSequence() async {
    _animationController.forward();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    await _handleNavigationFlow();
  }

  Future<void> _handleNavigationFlow() async {
    if (_isNavigating) return;
    _isNavigating = true;

    try {
      final token = await dbHelper.getToken() ?? "";
      if (token.isEmpty || JwtDecoder.isExpired(token)) {
        AppRouter.route.goNamed(RoutePath.onboardingScreen);
        return;
      }

      await profileController.getProfile().then((value){
        if(value){
          AppRouter.route.goNamed(RoutePath.navigationPage);
        }else {
          AppRouter.route.goNamed(RoutePath.subscriptionScreen);
        }
      });

    } catch (e) {
      AppRouter.route.goNamed(RoutePath.onboardingScreen);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) => Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                      ),
                      child: Assets.images.splashimage.image(width: 230.w),
                    ),
                    const Gap(24),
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
                    Text(
                      "Loading...",
                      style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
