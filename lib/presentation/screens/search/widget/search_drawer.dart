import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_data_card.dart';
import 'package:betwise_app/presentation/screens/no_internet/no_internet_card.dart';
import 'package:betwise_app/presentation/widget/align/custom_align_text.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:betwise_app/utils/app_const/app_const.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SearchDrawer extends StatefulWidget {
  const SearchDrawer({super.key});

  @override
  State<SearchDrawer> createState() => _SearchDrawerState();
}

class _SearchDrawerState extends State<SearchDrawer> {
  final controller = GetControllers.instance.getSearchScreenController();

  final List<String> shortByList = ["Latest First", "Oldest First"];

  final List<String> analystType = [
    "All Analysts",
    "Gold Analyst",
    "Silver Analyst",
    "Bronze Analyst",
    "Quick Hit Analyst",
    "Triple Threat Analyst",
    "Jackpot Chase Analyst"
  ];

  @override
  void dispose() {
    controller.search.value = "";
    controller.sports.value = "";
    controller.short.value = "";
    controller.prediction.value = "";
    controller.target.value = "";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      backgroundColor: Color(0xFFF0FDF4),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Obx(() {
            switch (controller.countryCity.value) {
              case Status.loading:
                return Center(child: CircularProgressIndicator());
              case Status.error:
                return Center(
                    child: ErrorCard(onTap: () => controller.getAllType()));
              case Status.noDataFound:
                return Center(
                    child:
                        NoDataCard(onTap: () => controller.getAllType()));
              case Status.internetError:
                return Center(
                    child: NoInternetCard(
                        onTap: () => controller.getAllType()));
              case Status.completed:
                return Column(
                  children: [
                    Gap(44),
                    CustomAlignText(text: "Sort By"),
                    Gap(8.0),
                    DropdownButtonFormField2<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          fillColor: Colors.white,
                          filled: true,
                          hintStyle: TextStyle(color: AppColors.blackColor)),
                      hint: CustomText(
                          text: "Select One ",
                          color: AppColors.blackColor,
                          fontSize: 16),
                      items: shortByList.map((item) => DropdownMenuItem<String>(
                                value: item,
                                child: CustomText(text: item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          if(value == "Oldest First"){
                            controller.short.value = "-1";
                          }
                        }
                      },
                      style: TextStyle(color: AppColors.blackColor),
                      buttonStyleData: const ButtonStyleData(
                        padding: EdgeInsets.only(right: 8),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(Icons.arrow_downward_rounded,
                            color: AppColors.blackColor),
                        iconSize: 24,
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: AppColors.whiteColor),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                    Gap(12),
                    CustomAlignText(text: "Sport Type"),
                    Gap(8.0),
                    DropdownButtonFormField2<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          fillColor: Colors.white,
                          filled: true,
                          hintStyle: TextStyle(color: AppColors.blackColor)),
                      hint: CustomText(
                        text: "Select One ",
                        color: AppColors.blackColor,
                        fontSize: 16,
                      ),
                      items: controller.typeModel.value.data?.sportTypes?.map((item) => DropdownMenuItem<String>(
                                value: item,
                                child: CustomText(text: item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if(value != null){
                          controller.sports.value = value;
                        }
                      },
                      style: TextStyle(color: AppColors.blackColor),
                      buttonStyleData: const ButtonStyleData(
                        padding: EdgeInsets.only(right: 8),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(Icons.arrow_downward_rounded,
                            color: AppColors.blackColor),
                        iconSize: 24,
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: AppColors.whiteColor),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                    Gap(12),
                    CustomAlignText(text: "Prediction Type".tr),
                    Gap(8.0),
                    DropdownButtonFormField2<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          fillColor: Colors.white,
                          filled: true,
                          hintStyle: TextStyle(color: AppColors.blackColor)),
                      hint: CustomText(
                        text: "Select One ",
                        color: AppColors.blackColor,
                        fontSize: 16,
                      ),
                      items: controller.typeModel.value.data?.predictionTypes?.map((item) => DropdownMenuItem<String>(
                                value: item,
                                child: CustomText(text: item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.prediction.value = value;
                        }
                      },
                      style: TextStyle(color: AppColors.blackColor),
                      buttonStyleData: const ButtonStyleData(
                        padding: EdgeInsets.only(right: 8),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(Icons.arrow_downward_rounded,
                            color: AppColors.blackColor),
                        iconSize: 24,
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: AppColors.whiteColor),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                    Gap(12),
                    CustomAlignText(text: "Analyst Type"),
                    Gap(8.0),
                    DropdownButtonFormField2<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          fillColor: Colors.white,
                          filled: true,
                          hintStyle: TextStyle(color: AppColors.blackColor)),
                      hint: CustomText(
                        text: "Select One ",
                        color: AppColors.blackColor,
                        fontSize: 16,
                      ),
                      items: analystType.map((item) => DropdownMenuItem<String>(
                                value: item,
                                child: CustomText(text: item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          if(value == 'Gold Analyst'){
                            controller.target.value = "gold";
                          }else if(value == 'Silver Analyst'){
                            controller.target.value = "silver";
                          }else if(value == 'Bronze Analyst'){
                            controller.target.value = "bronze";
                          }else if(value == "Quick Hit Analyst"){
                            controller.target.value = "quick_hit";
                          }else if(value == "Triple Threat Analyst"){
                            controller.target.value = "triple_threat";
                          }else if(value == "Jackpot Chase Analyst"){
                            controller.target.value = "jackpot_chase";
                          }
                        }
                      },
                      style: TextStyle(color: AppColors.blackColor),
                      buttonStyleData: const ButtonStyleData(
                        padding: EdgeInsets.only(right: 8),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(Icons.arrow_downward_rounded,
                            color: AppColors.blackColor),
                        iconSize: 24,
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            color: AppColors.whiteColor),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                    Gap(24),
                    CustomButton(
                      title: " Apply filter",
                      onTap: () {
                        controller.pagingController.refresh();
                        AppRouter.route.pop();
                      },
                    ),
                    Gap(20),
                    CustomButton(
                      fillColor: Colors.white,
                      borderColor: AppColors.greenColor,
                      onTap: () {
                        AppRouter.route.pop();
                      },
                      textColor: AppColors.greenColor,
                      title: "Close",
                      isBorder: true,
                    ),
                  ],
                );
            }
          }),
        ),
      ),
    );
  }
}
