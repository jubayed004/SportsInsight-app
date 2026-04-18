import 'dart:ui';
import 'package:vetbets_app/presentation/components/custom_netwrok_image/custom_network_image.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';

/// Tier config helper — maps targetUser string to colors, label, button text
class _TierConfig {
  final Color badgeColor;
  final Color lockIconColor;
  final Color buttonColor;
  final String badgeLabel;
  final String memberLabel;
  final String buttonText;
  final String descText;

  const _TierConfig({
    required this.badgeColor,
    required this.lockIconColor,
    required this.buttonColor,
    required this.badgeLabel,
    required this.memberLabel,
    required this.buttonText,
    required this.descText,
  });
}

_TierConfig _getConfig(String targetUser) {
  switch (targetUser.toLowerCase()) {
    case 'silver':
      return const _TierConfig(
        badgeColor: Color(0xFFB0BEC5),
        lockIconColor: Color(0xFFCFD8DC),
        buttonColor: Color(0xFF78909C),
        badgeLabel: 'Silver Content',
        memberLabel: 'Silver Members Only',
        buttonText: 'Get SILVER Access',
        descText: 'Unlock predictions for Silver subscribers.',
      );
    case 'bronze':
      return const _TierConfig(
        badgeColor: Color(0xFFCD7F32),
        lockIconColor: Color(0xFFE8A87C),
        buttonColor: Color(0xFF8D6333),
        badgeLabel: 'Bronze Content',
        memberLabel: 'Bronze Members Only',
        buttonText: 'Get BRONZE Access',
        descText: 'Unlock predictions for Bronze subscribers.',
      );
    case 'gold':
    default:
      return _TierConfig(
        badgeColor: AppColors.amberColor,
        lockIconColor: AppColors.amberColor,
        buttonColor: AppColors.amberColor,
        badgeLabel: 'Gold Content',
        memberLabel: 'Gold Members Only',
        buttonText: 'Get GOLD Access',
        descText: 'Unlock expert predictions and analysis.',
      );
  }
}

class CustomPostWidget extends StatelessWidget {
  final String date;
  final String matchTitle;
  final String sportType;
  final String predictionType;
  final String? image;
  final bool isBlur;
  final bool isFree;
  final String targetUser; // 'gold' | 'silver' | 'bronze'
  final VoidCallback? onViewDetails;
  final VoidCallback? onGetAccess;

  const CustomPostWidget({
    super.key,
    required this.date,
    required this.matchTitle,
    required this.sportType,
    required this.predictionType,
    this.image,
    this.isBlur = false,
    this.isFree = true,
    this.targetUser = 'gold',
    this.onViewDetails,
    this.onGetAccess,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(targetUser);

    Widget cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Image + badge ───────────────────────────────────────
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
                    border: Border.all(color: config.badgeColor, width: 1.w),
                  ),
                  child: CustomText(
                    text: config.badgeLabel,
                    color: config.badgeColor,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),

        // ─── Card body ────────────────────────────────────────────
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
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.w),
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

          // ─── Blur overlay (for locked content) ────────────────
          if (isBlur)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    color: Colors.black.withOpacity(0.15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Lock icon with tier color
                        Container(
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: config.lockIconColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: config.lockIconColor, width: 1.5.w),
                          ),
                          child: Icon(
                            Iconsax.lock,
                            color: config.lockIconColor,
                            size: 32.r,
                          ),
                        ),
                        Gap(14.h),

                        // Tier label e.g. "Gold Members Only"
                        CustomText(
                          text: config.memberLabel,
                          color: config.badgeColor,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                        Gap(6.h),

                        // Description
                        CustomText(
                          text: config.descText,
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                        Gap(22.h),

                        // CTA button — "Get GOLD / SILVER / BRONZE Access"
                        ElevatedButton(
                          onPressed: onGetAccess,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: config.buttonColor,
                            minimumSize: Size(210.w, 46.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.r),
                            ),
                            elevation: 2,
                          ),
                          child: CustomText(
                            text: config.buttonText,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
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
