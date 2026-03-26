import 'package:vetbets_app/presentation/components/custom_button/custom_button.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/presentation/widget/custom_text/custom_text.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class NoInternetCard extends StatelessWidget {
  const NoInternetCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Gap(20),
          CustomText(text: "oops_You_re_offline_check_your_connection_and_give_it_another_shot".tr, color: AppColors.whiteColor, maxLines: 3,),
          const Gap(20),
          CustomButton(title: "try_again".tr,onTap: onTap),
        ],
      ),
    );
  }
}
