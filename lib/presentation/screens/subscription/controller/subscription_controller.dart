import 'package:betwise_app/core/dependency/get_it_injection.dart';
import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:betwise_app/presentation/screens/subscription/model/subscription_model.dart';
import 'package:betwise_app/service/api_service.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:get/get.dart';

class SubscriptionController extends GetxController{
  final ApiClient apiClient = serviceLocator();
  final DBHelper dbHelper = serviceLocator();

  Rx<Status> subscription   = Status.loading.obs;
  Rx<SubscriptionModel> typeModel = SubscriptionModel().obs;

  void getSubscription() async {
    try {
      subscription(Status.loading);
      var response = await apiClient.get(url: ApiUrl.getSubscription());
      if (response.statusCode == 200) {
        typeModel.value = SubscriptionModel.fromJson(response.body);
        subscription(Status.completed);
      } else {
        subscription(Status.error);
      }
    } catch (err) {
      subscription(Status.error);
    }
  }

}