import 'package:vetbets_app/presentation/screens/auth/controller/auth_controller.dart';
import 'package:vetbets_app/presentation/screens/analyst_details/controller/analyst_controller.dart';
import 'package:vetbets_app/presentation/screens/faq/controller/faq_controller.dart';
import 'package:vetbets_app/presentation/screens/home/controller/home_controller.dart';
import 'package:vetbets_app/presentation/screens/nav/controller/navigation_controller.dart';
import 'package:vetbets_app/presentation/screens/notify/controller/notify_controller.dart';
import 'package:vetbets_app/presentation/screens/onboarding/controller/onboarding_controller.dart';
import 'package:vetbets_app/presentation/screens/other/controller/other_controller.dart';
import 'package:vetbets_app/presentation/screens/profile/controller/profile_controller.dart';
import 'package:vetbets_app/presentation/screens/search/controller/search_screen_controller.dart';
import 'package:vetbets_app/presentation/screens/subscription/controller/subscription_controller.dart';
import 'package:get/get.dart';



class GetControllers {
  static final GetControllers _singleton = GetControllers._internal();

  GetControllers._internal();

  static GetControllers get instance => _singleton;

/*
  LanguageController getLanguageController() {
    if (!Get.isRegistered<LanguageController>()) {
      Get.put(LanguageController(),permanent: true);
    }
    return Get.find<LanguageController>();
  }*/

  AuthController getAuthController() {
    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController());
    }
    return Get.find<AuthController>();
  }
/*
  GlobalController getGlobalController() {
    if (!Get.isRegistered<GlobalController>()) {
      Get.put(GlobalController());
    }
    return Get.find<GlobalController>();
  }*/

  OnboardingController getOnboardingController() {
    if (!Get.isRegistered<OnboardingController>()) {
      Get.put(OnboardingController());
    }
    return Get.find<OnboardingController>();
  }
  NavigationControllerMain getNavigationControllerMain() {
    if (!Get.isRegistered<NavigationControllerMain>()) {
      Get.put(NavigationControllerMain());
    }
    return Get.find<NavigationControllerMain>();
  }

  OtherController getOtherController() {
    if (!Get.isRegistered<OtherController>()) {
      Get.put(OtherController());
    }
    return Get.find<OtherController>();
  }

  FaqController getFaqController() {
    if (!Get.isRegistered<FaqController>()) {
      Get.put(FaqController());
    }
    return Get.find<FaqController>();
  }


  ProfileController getProfileController() {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController());
    }
    return Get.find<ProfileController>();
  }

  HomeController getHomeController() {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController());
    }
    return Get.find<HomeController>();
  }

  SearchScreenController getSearchScreenController() {
    if (!Get.isRegistered<SearchScreenController>()) {
      Get.put(SearchScreenController());
    }
    return Get.find<SearchScreenController>();
  }


  NotifyController getNotifyController() {
    if (!Get.isRegistered<NotifyController>()) {
      Get.put(NotifyController());
    }
    return Get.find<NotifyController>();
  }

  SubscriptionController getSubscriptionController() {
    if (!Get.isRegistered<SubscriptionController>()) {
      Get.put(SubscriptionController());
    }
    return Get.find<SubscriptionController>();
  }

  AnalystController getAnalystController() {
    if (!Get.isRegistered<AnalystController>()) {
      Get.put(AnalystController());
    }
    return Get.find<AnalystController>();
  }
}
