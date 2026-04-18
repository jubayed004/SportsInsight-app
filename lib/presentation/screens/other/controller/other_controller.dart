import 'package:vetbets_app/core/dependency/get_it_injection.dart';
import 'package:vetbets_app/core/route/route_path.dart';
import 'package:vetbets_app/core/route/routes.dart';
import 'package:vetbets_app/helper/local_db/local_db.dart';
import 'package:vetbets_app/helper/toast_message/toast_message.dart';
import 'package:vetbets_app/presentation/screens/other/model/other_model.dart';
import 'package:vetbets_app/service/api_service.dart';
import 'package:vetbets_app/service/api_url.dart';

import 'package:vetbets_app/utils/app_const/app_const.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtherController extends GetxController{
  final ApiClient apiClient = serviceLocator();
  final DBHelper dbHelper = serviceLocator();

  final bool isSubscription = false;
  /// ============================= GET Terms Condition =====================================
  final Rx<OtherModel> termsData = OtherModel().obs;
  var termsLoading = Status.completed.obs;
  termsLoadingMethod(Status status) => termsLoading.value = status;

  Future<void> getTermsCondition() async {
    try{
      termsLoadingMethod(Status.loading);
      var response = await apiClient.get(url: ApiUrl.getTerms());
      if (response.statusCode == 200) {
        termsData.value = OtherModel.fromJson(response.body);
        termsLoadingMethod(Status.completed);
      } else {
        if (response.statusCode == 503) {
          termsLoadingMethod(Status.internetError);
        } else if (response.statusCode == 404) {
          termsLoadingMethod(Status.noDataFound);
        } else {
          termsLoadingMethod(Status.error);
        }
      }
    }catch(e){
      termsLoadingMethod(Status.error);
    }

  }

  /// ============================= GET Privacy Policy =====================================

  final Rx<OtherModel> privacyData = OtherModel().obs;
  var privacyLoading = Status.completed.obs;
  privacyLoadingMethod(Status status) => privacyLoading.value = status;

  Future<void> getPrivacyPolicy() async {
    try{
      privacyLoadingMethod(Status.loading);
      var response = await apiClient.get(url: ApiUrl.privacyPolicy());
      if (response.statusCode == 200) {
        privacyData.value = OtherModel.fromJson(response.body);
        privacyLoadingMethod(Status.completed);
      } else {
        if (response.statusCode == 503) {
          privacyLoadingMethod(Status.internetError);
        } else if (response.statusCode == 404) {
          privacyLoadingMethod(Status.noDataFound);
        } else {
          privacyLoadingMethod(Status.error);
        }
      }
    }catch(e){
      privacyLoadingMethod(Status.error);
    }

  }

  /// ============================= POST Change Password =====================================
  var changePasswordLoading = false.obs;
  changePasswordLoadingMethod(bool loading) => changePasswordLoading.value = loading;
  final password = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();

  Future<void> changePassword() async {
    try{
      changePasswordLoadingMethod(true);

      final body = {
        "oldPassword": password.text,
        "newPassword": newPassword.text,
        "confirmPassword": confirmPassword.text
      };

      var response = await apiClient.patch(url: ApiUrl.changePassword(),body: body);
      if (response.statusCode == 200) {
        changePasswordLoadingMethod(false);
        toastMessage(message: response.body?['message']?.toString());
        AppRouter.route.pop();
      } else {
        toastMessage(message: response.body?['message']?.toString());
        changePasswordLoadingMethod(false);
      }
    }catch(e){
      toastMessage();
      changePasswordLoadingMethod(false);
    }

  }

  /// ============================= DELETE Delete Account =====================================
  RxBool deleteLoading = false.obs;
  deleteMethod(bool status) => deleteLoading.value = status;
  final deletePassword = TextEditingController();

  Future<void> deleteAccount() async {
    try {
      deleteMethod(true);


      final userEmail = await dbHelper.getUserEmail();

      final body = {
        "email": userEmail,
        "password": deletePassword.text.trim(), // <-- UI থেকে ইনপুট পাসওয়ার্ড নেবে
      };

      var response = await apiClient.delete(
        body: body,
        url: ApiUrl.deleteUser(),
      );

      if (response.statusCode == 200) {
        deleteMethod(false);
        toastMessage(message: response.body?['message']?.toString() ?? "Account deleted successfully");
        await dbHelper.logOut(showToast: false);
        AppRouter.route.go(RoutePath.signInScreen);
      } else {
        deleteMethod(false);
        toastMessage(message: response.body?['message']?.toString() ?? "Something went wrong");
      }
    } catch (err) {
      deleteMethod(false);
      toastMessage(message: "Failed to delete account");
    }
  }

  @override
  void onReady() {
    getPrivacyPolicy();
    getTermsCondition();
    super.onReady();
  }

}

