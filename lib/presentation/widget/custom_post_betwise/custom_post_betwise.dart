import 'package:vetbets_app/core/custom_assets/assets.gen.dart';
import 'package:vetbets_app/presentation/components/custom_netwrok_image/custom_network_image.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class CustomPostWidget extends StatelessWidget {
  final String timeAgo;
  final String matchTitle;
  final String predictions;
  final String analystLabel;
  final String? image;

  const CustomPostWidget({
    super.key,
    required this.timeAgo,
    required this.matchTitle,
    required this.predictions,
    required this.analystLabel,
    this.image, // fixed ✅ (removed required)
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CustomHeader(timeAgo: timeAgo),
          Gap(16.h),
          if (image != null && image!.isNotEmpty)
            CustomNetworkImage(
              imageUrl: image!,
              height: 200.h,
              width: double.infinity,
              borderRadius: BorderRadius.circular(8.r),

            ),
          Gap(16.h),
          _PredictionSection(
            predictions: predictions,
            analystLabel: analystLabel,
            matchTitle: matchTitle,
          ),
        ],
      ),
    );
  }
}

class _CustomHeader extends StatelessWidget {
  final String timeAgo;

  const _CustomHeader({required this.timeAgo});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Assets.images.bitwisepicksimage.image(height: 36.h),
        CustomText(
          text: timeAgo,
          color: AppColors.secondTextColor,
          fontSize: 12.sp,
        ),
      ],
    );
  }
}

class _PredictionSection extends StatelessWidget {
  final String predictions;
  final String analystLabel;
  final String matchTitle;

  const _PredictionSection({
    required this.predictions,
    required this.analystLabel,
    required this.matchTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MatchRow(matchTitle: matchTitle),
        Gap(16.h),
        _PredictionDetails(predictions: predictions),
        Gap(16.h),
        _GoldAnalystRow(analystLabel: analystLabel),
      ],
    );
  }
}

class _MatchRow extends StatelessWidget {
  final String matchTitle;

  const _MatchRow({required this.matchTitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Assets.icons.vs.svg(height: 20.h, width: 20.w),
        Gap(6.w),
        Expanded(
          child: CustomText(
            text: matchTitle,
            maxLines: 2,
            fontSize: 14.sp,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}

class _PredictionDetails extends StatelessWidget {
  final String predictions;

  const _PredictionDetails({required this.predictions});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Assets.icons.prediction.svg(height: 20.h, width: 20.w),
        Gap(6.w),
        Expanded(
          child: CustomText(
            textAlign: TextAlign.start,
            text: predictions,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }
}

class _GoldAnalystRow extends StatelessWidget {
  final String analystLabel;

  const _GoldAnalystRow({required this.analystLabel});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Assets.icons.statsBadges.svg(height: 20.h, width: 20.w),
        Gap(6.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(text: "Stats & Badges", fontSize: 14.sp),
            Gap(10.h),
            _GoldAnalyst(analystLabel: analystLabel),
          ],
        ),
      ],
    );
  }
}

class _GoldAnalyst extends StatelessWidget {
  final String analystLabel;

  const _GoldAnalyst({required this.analystLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.r),
        color: const Color(0xffFEF3C7),
        border: Border.all(
          color: const Color(0xffF59E0B),
          width: 1.w,
        ),
      ),
      child: CustomText(
        text: analystLabel,
        color: const Color(0xffF59E0B),
        fontSize: 12.sp,
      ),
    );
  }
}
