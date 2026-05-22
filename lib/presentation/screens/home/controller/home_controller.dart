import 'package:vetbets_app/core/custom_assets/assets.gen.dart';
import 'package:vetbets_app/core/dependency/get_it_injection.dart';
import 'package:vetbets_app/presentation/screens/home/model/home_model.dart';
import 'package:vetbets_app/presentation/widget/custom_post_betwise/custom_post_betwise.dart';
import 'package:vetbets_app/service/api_service.dart';
import 'package:vetbets_app/service/api_url.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';


import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class HomeController extends GetxController {
  final PagingController<int, HomePost> pagingController =
  PagingController(firstPageKey: 1);
  final TextEditingController searchController = TextEditingController();
  final ApiClient apiClient = serviceLocator();
  RxBool isLoadingMove = false.obs;

  Future<void> getProject({required int pageKey, required String yes}) async {
    if (isLoadingMove.value) return;
    isLoadingMove.value = true;

    try {
      final response = await apiClient.get(
        url: ApiUrl.getAllPost(pageKey: pageKey),
      );

      if (response.statusCode == 200) {
        final rawBody = response.body;
        // Debug: print first post raw data to check post_image field
        if (rawBody['data'] != null && rawBody['data']['posts'] != null && (rawBody['data']['posts'] as List).isNotEmpty) {
          print("=====RAW FIRST POST DATA===== ${rawBody['data']['posts'][0]}");
        }
        final userServiceAll = HomeModel.fromJson(response.body);
        final newItems = userServiceAll.data?.posts ?? [];

        if (newItems.isEmpty) {
          pagingController.appendLastPage(newItems);
        } else {
          pagingController.appendPage(newItems, pageKey + 1);
        }
      } else {
        /// Meaningful error messages based on status code
        switch (response.statusCode) {
          case 400:
            pagingController.error =
            'Bad request. Please try again later.';
            break;
          case 401:
            pagingController.error =
            'Unauthorized. Please log in again.';
            break;
          case 403:
            pagingController.error =
            'Access forbidden. You don’t have permission.';
            break;
          case 404:
            pagingController.error = 'No posts found.';
            break;
          case 408:
            pagingController.error = 'Request timed out. Please try again.';
            break;
          case 500:
            pagingController.error =
            'Server error. Please try again later.';
            break;
          case 503:
            pagingController.error =
            'Service unavailable. Please try again later.';
            break;
          default:
            pagingController.error =
            'Unexpected error (Code: ${response.statusCode}).';
        }
      }
    } catch (e) {
      pagingController.error = 'Something went wrong: ${e.toString()}';
    } finally {
      isLoadingMove.value = false;
    }
  }

  @override
  void onInit() {
    pagingController.addPageRequestListener((pageKey) {
      getProject(pageKey: pageKey, yes: "yes");
    });
    super.onInit();
  }
}

