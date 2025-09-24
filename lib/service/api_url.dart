class ApiUrl {
  ApiUrl._();
  static String base = "http://3.76.70.78:8001";
  static String networkImage = "http://3.76.70.78:8001/";

  static socketUrl({required String userID}) => '$base?id=$userID';

  ///Create Account
  static register() => '$base/auth/register';
  static activateOtp() => '$base/auth/activate-account';
  static resendActiveOtp() => '$base/auth/activation-code-resend';

  /// Forget Password Flow
  static forget() => '$base/auth/forgot-password';
  static forgotOtp() => '$base/auth/forget-pass-otp-verify';
  static reset() => '$base/auth/reset-password';

  /// Login Flow

  static login() => '$base/auth/login';

  static profile() => '$base/user/profile';
  static changePassword() => '$base/auth/change-password';
  static deleteUser() => '$base/user/delete-account';

  ///=====================================
  static getTerms() => '$base/manage/get-terms-conditions';
  static getFaq() => '$base/manage/get-faq';

  static privacyPolicy() => '$base/manage/get-privacy-policy';

  ///Subscription============
  //static subscription() => '$base/subcription/purchase-subscription';

 // static connectStripe() => '$base/stripe/connect-stripe';



  ///Categories==================
  static getCategories() => '$base/category/all-categories';



  ///Update Profile=============
  static updateProfile() => '$base/user/edit-profile';
  static giveFeedbacks() => '$base/feedback/post-feedback';



  ///User All==================
  static getAllPost({required int pageKey,required String yes}) => '$base/post/get-all-posts?appUser=$yes&limit=10&page=$pageKey';
  static getAllType() => '$base/post/get-all-unique-types';
  static String getAllSearch({required int pageKey,required String search, required String sort, required String target, required String sport, required String prediction, required String yes}){
    return '$base/post/get-all-posts?appUser=$yes&targetUser=$target&sort=$sort&searchTerm=$search&sportType=$sport&predictionType=$prediction&page=$pageKey&limit=10';
  }
  static getNotification({required int pageKey}) => '$base/notification/get-all-notifications?page=$pageKey&limit=20';
  static deleteNotification({required String id}) => '$base/notification/delete-notification?notificationId=$id';



 ///=============================Subscription ==================
  static getSubscription({required String monthly}) => '$base/subscription-plan/get-all-subscriptionPlans?duration=$monthly';
  static paymentUrlGet() => '$base/payment/post-checkout';
  static subcriptionStatus() => '$base/payment/update-subscription-status-for-app-user';


}