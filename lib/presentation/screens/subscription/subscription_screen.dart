import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_internet_card.dart';
import 'package:betwise_app/presentation/screens/subscription/change_subscription/widgets/custom_tabbar.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/custom_tabbar.dart';
import 'package:betwise_app/presentation/screens/subscription/widgets/subscription_plan_view.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with SingleTickerProviderStateMixin {
  final controller = GetControllers.instance.getSubscriptionController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        // Making the entire body scrollable
        child: Padding(
          padding: const EdgeInsets.only(top: 24.0, left: 14, right: 14),
          child: Obx(
            () {
              switch (controller.subscription.value) {
                case Status.loading:
                  return Center(
                    child: SpinKitCircle(
                      color: Colors.white,
                      size: 40.0,
                    ),
                  );
                case Status.internetError:
                  return NoInternetCard(
                      onTap: () => controller.getSubscription());
                case Status.noDataFound:
                  return Center(
                      child: NoDataCard(
                          onTap: () => controller.getSubscription()));
                case Status.error:
                  return ErrorCard(onTap: () => controller.getSubscription());

                case Status.completed:
                  final data =
                      controller.typeModel.value.data?.subscriptionPlans;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Heading and description at the top
                      Column(
                        children: [
                          Text(
                            "Choose Your Subscription Plan",
                            style: TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 24),
                            textAlign: TextAlign.center,
                          ),
                          Gap(10),
                          Text(
                            "Get the best features to grow your business!",
                            style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                color: AppColors.secondTextColor),
                            textAlign: TextAlign.center,
                          ),
                          Gap(24),
                          //CustomTabbar(tabController: _tabController),
                          Gap(24),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height /
                            2, // You can adjust the size here
                        child: TabBarView(
                          physics: NeverScrollableScrollPhysics(),
                          controller: _tabController,
                          children: [
                            SubscriptionPlanView(
                              id: data?[0].id ?? "",
                              planName: data?[0].duration ?? "",
                              price: data?[0].price ?? 0,
                              color: Colors.black,
                              containerColor: const Color(0xFFAFF9BA),
                              features: data?[0].features ?? [],
                            ),
                            SubscriptionPlanView(
                              id: data?[1].id ?? "",
                              planName: data?[1].duration ?? "",
                              price: data?[1].price ?? 0,
                              color: Colors.black,
                              containerColor: Color(0xFFAFF9BA),
                              features: data?[1].features ?? [],
                            ),
                            SubscriptionPlanView(
                              planName: data?[2].duration ?? "",
                              price: data?[2].price ?? 0,
                              color: Colors.black,
                              containerColor: Color(0xFFAFF9BA),
                              id: data?[2].id ?? "",
                              features: data?[2].features ?? [],
                            )
                          ],
                        ),
                      )
                    ],
                  );
              }
            },
          ),
        ),
      ),
    );
  }
}
