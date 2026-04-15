import 'dart:ui';
import 'package:vetbets_app/core/custom_assets/assets.gen.dart';
import 'package:vetbets_app/presentation/components/custom_netwrok_image/custom_network_image.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';

class CustomPostWidget extends StatelessWidget {
  final String date;
  final String matchTitle;
  final String sportType;
  final String predictionType;
  final String? image;
  final bool isBlur;
  final bool isFree;
  final VoidCallback? onViewDetails;
  final VoidCallback? onGetGoldAccess;

  const CustomPostWidget({
    super.key,
    required this.date,
    required this.matchTitle,
    required this.sportType,
    required this.predictionType,
    this.image,
    this.isBlur = false,
    this.isFree = true,
    this.onViewDetails,
    this.onGetGoldAccess,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            CustomNetworkImage(
              imageUrl: image ?? '',
              height: 200.h,
              width: double.infinity,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.r),
                topRight: Radius.circular(10.r),
              ),
            ),
            if (!isFree)
              Positioned(
                top: 12.h,
                right: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.amberColor, width: 1.w),
                  ),
                  child: CustomText(
                    text: "Gold Content",
                    color: AppColors.amberColor,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: matchTitle,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                maxLines: 2,
                textAlign: TextAlign.start,
              ),
              Gap(8.h),
              Row(
                children: [
                  Icon(Iconsax.calendar_1, size: 16.r, color: AppColors.secondTextColor),
                  Gap(6.w),
                  CustomText(
                    text: date,
                    color: AppColors.secondTextColor,
                    fontSize: 12.sp,
                  ),
                ],
              ),
              Gap(12.h),
              const Divider(color: Color(0xFFE5E7EB)),
              Gap(12.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Sport Type",
                          fontWeight: FontWeight.w700,
                          fontSize: 13.sp,
                        ),
                        Gap(4.h),
                        CustomText(
                          text: sportType,
                          color: AppColors.secondTextColor,
                          fontSize: 12.sp,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Prediction Type",
                          fontWeight: FontWeight.w700,
                          fontSize: 13.sp,
                        ),
                        Gap(4.h),
                        CustomText(
                          text: predictionType,
                          color: AppColors.secondTextColor,
                          fontSize: 12.sp,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Gap(12.h),
              const Divider(color: Color(0xFFE5E7EB)),
              Gap(12.h),
              ElevatedButton(
                onPressed: onViewDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  minimumSize: Size(130.w, 40.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: CustomText(
                  text: "View Details",
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          cardContent,
          if (isBlur)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                  child: Container(
                    color: Colors.black.withOpacity(0.1),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.scan_barcode, color: Colors.white, size: 40.r),
                        Gap(12.h),
                        CustomText(
                          text: "Gold Members Only",
                          color: AppColors.amberColor,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                        Gap(8.h),
                        CustomText(
                          text: "Unlock expert predictions and analysis.",
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                        Gap(20.h),
                        ElevatedButton(
                          onPressed: onGetGoldAccess,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.amberColor,
                            minimumSize: Size(200.w, 45.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.r),
                            ),
                          ),
                          child: CustomText(
                            text: "Get GOLD Access",
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
