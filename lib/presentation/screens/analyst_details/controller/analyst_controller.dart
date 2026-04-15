import 'package:get/get.dart';
import 'package:vetbets_app/core/dependency/get_it_injection.dart';
import 'package:vetbets_app/helper/local_db/local_db.dart';
import 'package:vetbets_app/presentation/screens/analyst_details/model/analyst_model.dart';
import 'package:vetbets_app/service/api_service.dart';
import 'package:vetbets_app/service/api_url.dart';
import 'package:vetbets_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';

class AnalystController extends GetxController {
  final ApiClient apiClient = serviceLocator();
  final DBHelper dbHelper = serviceLocator();

  final Rx<AnalystModel> analystData = AnalystModel().obs;
  var loading = Status.completed.obs;

  loadingMethod(Status status) => loading.value = status;

  Future<void> getAnalyst(String id) async {
    try {
      loadingMethod(Status.loading);
      var response = await apiClient.get(url: ApiUrl.getAnalystPost(id: id));
      int? statusCode = response.statusCode;
      if (statusCode == 200) {
        analystData.value = AnalystModel.fromJson(response.body);
        loadingMethod(Status.completed);
      } else {
        _handleResponseError(statusCode ?? 0);
      }
    } catch (e) {
      loadingMethod(Status.error);
    }
  }

  void _handleResponseError(int statusCode) {
    if (statusCode == 503) {
      loadingMethod(Status.internetError);
    } else if (statusCode == 404) {
      loadingMethod(Status.noDataFound);
    } else {
      loadingMethod(Status.error);
    }
  }
}