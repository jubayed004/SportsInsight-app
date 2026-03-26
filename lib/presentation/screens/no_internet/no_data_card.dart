import 'package:vetbets_app/presentation/components/custom_button/custom_button.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/presentation/widget/custom_text/custom_text.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class NoDataCard extends StatelessWidget {
  const NoDataCard({super.key, required this.onTap, this.text});
  final VoidCallback onTap;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          const Gap(24),
          text != null ? CustomText(text: text ?? "", fontWeight: FontWeight.w600, fontSize: 16.sp):
          Column(
            children: [
              CustomText(text: "no_items_found", fontWeight: FontWeight.w600, fontSize: 22.sp),
              const Gap(12),
              CustomText(text: "the_list_is_currently_empty",maxLines: 2,),
              const Gap(24),
            ],
          ),
          CustomButton(title: "try_again",onTap: onTap),
        ],
      ),
    );
  }
}
