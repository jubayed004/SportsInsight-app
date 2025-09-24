import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/presentation/screens/home/model/home_model.dart';
import 'package:betwise_app/presentation/screens/search/model/search_unique_model.dart';
import 'package:betwise_app/presentation/widget/custom_post_betwise/custom_post_betwise.dart';
import 'package:betwise_app/service/api_service.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class SearchScreenController extends GetxController{
  final ApiClient apiClient = serviceLocator<ApiClient>();
  final TextEditingController searchController = TextEditingController();
  final PagingController<int, HomePost> pagingController = PagingController(firstPageKey: 1);
  final RxString search = "".obs;
  RxString short = "".obs;
  RxString sports = "".obs;
  RxString prediction = "".obs;
  RxString target = "".obs;

  @override
  void onInit() {
    super.onInit();
    pagingController.addPageRequestListener((pageKey) {
      getAllSearch( pageKey: pageKey, yes: 'yes');
    });
  }

  RxBool isLoadingMove = false.obs;
  Future<void> getAllSearch({required int pageKey, required String yes}) async {
    if (isLoadingMove.value) return;
    isLoadingMove.value = true;

    try {
      final response = await apiClient.get(url: ApiUrl.getAllSearch(
        pageKey: pageKey,
        search: search.value,
        sort: short.value,
        sport: sports.value,
        prediction: prediction.value,
        target: target.value, yes: yes,
      ));

      if (response.statusCode == 200) {
        final homeModel = HomeModel.fromJson(response.body);
        final newItems = homeModel.data?.posts ?? [];

        if (newItems.isNotEmpty) {
          pagingController.appendLastPage(newItems);
        } else {
          pagingController.appendPage(newItems, pageKey + 1);
        }
      } else {
        pagingController.error = 'You are not allowed to see this content';
      }
    } catch (e) {
      pagingController.error = 'Something went wrong';
    } finally {
      isLoadingMove.value = false;
    }
  }

  Rx<Status> countryCity = Status.loading.obs;
  Rx<SearchUniqueModel> typeModel = SearchUniqueModel().obs;

  void getAllType() async {
    try {
      countryCity(Status.loading);
      var response = await apiClient.get(url: ApiUrl.getAllType());
      if (response.statusCode == 200) {
        typeModel.value = SearchUniqueModel.fromJson(response.body);
        countryCity(Status.completed);
      } else {
        countryCity(Status.error);
      }
    } catch (err) {
      countryCity(Status.error);
    }
  }



  @override
  void onReady() {
    super.onReady();
    getAllType();
  }
}
