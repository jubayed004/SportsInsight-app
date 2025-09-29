import 'dart:io';

import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/service/api_service.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

class GlobalController extends GetxController{
  final ApiClient apiClient = serviceLocator();
  final Rx<bool> isActive = false.obs;

/*  Future<bool> getSubscription() async {
    try {
      var response = await apiClient.get(url: ApiUrl.checkActive());
      if (response.statusCode == 200) {
        final checkModel = CheckActive.fromJson(response.body);
        isActive.value = checkModel.data?.isVisible ?? false;
        if (kDebugMode) {
          print(isActive.value);
        }
        return checkModel.data?.isVisible ?? false;
      }else{
        return false;
      }
    } catch (err) {
      return false;
    }
  }

  Future<bool> check() async {
    try {
      var response = await apiClient.get(url: ApiUrl.checkActive());
      if (response.statusCode == 200) {
        final checkModel = CheckActive.fromJson(response.body);
        isActive.value = checkModel.data?.isVisible ?? false;
        return checkModel.data?.isVisible ?? false;
      }else{
        return false;
      }
    } catch (err) {
      return false;
    }
  }*/

/*  @override
  void onReady() {
    getSubscription();
    super.onReady();
  }*/
}
Future<void> _configureSDK() async {
  await Purchases.setLogLevel(LogLevel.debug);

  PurchasesConfiguration? configuration;

  if (Platform.isAndroid) {
    // configure for Google Play store
  } else if (Platform.isIOS) {
    configuration = PurchasesConfiguration("app1_aabXtFgRNkZHRozEDBIpbOpCTy");
  }

  if (configuration != null) {
    await Purchases.configure(configuration);
  }

  final paywallResult = await RevenueCatUI.presentPaywallIfNeeded("Pro");
  log('Paywall result: $paywallResult');
}

class CheckActive {
  final int? statusCode;
  final bool? success;
  final String? message;
  final Data? data;

  CheckActive({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory CheckActive.fromJson(Map<String, dynamic> json) => CheckActive(
    statusCode: json["statusCode"],
    success: json["success"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  final String? id;
  final bool? isVisible;
  final DateTime? updatedAt;

  Data({
    this.id,
    this.isVisible,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["_id"],
    isVisible: json["isVisible"],
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "isVisible": isVisible,
    "updatedAt": updatedAt?.toIso8601String(),
  };
}
