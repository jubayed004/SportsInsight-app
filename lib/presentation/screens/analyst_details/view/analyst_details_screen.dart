import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vetbets_app/controller/get_controllers.dart';
import 'package:vetbets_app/presentation/components/custom_netwrok_image/custom_network_image.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/presentation/screens/no_internet/error_card.dart';
import 'package:vetbets_app/service/api_url.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:vetbets_app/utils/app_const/app_const.dart';

class AnalystDetailsScreen extends StatefulWidget {
  final String id;
  const AnalystDetailsScreen({super.key, required this.id});

  @override
  State<AnalystDetailsScreen> createState() => _AnalystDetailsScreenState();
}

class _AnalystDetailsScreenState extends State<AnalystDetailsScreen> {
  final analystController = GetControllers.instance.getAnalystController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      analystController.getAnalyst(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => context.pop(),
          ),
        ),
        title: CustomText(
          text: "Analyst Details",
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.blackColor,
        ),
      ),
      body: Obx(() {
        if (analystController.loading.value == Status.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (analystController.loading.value == Status.internetError ||
            analystController.loading.value == Status.error) {
          return Center(
            child: ErrorCard(
              onTap: () => analystController.getAnalyst(widget.id),
            ),
          );
        }

        if (analystController.loading.value == Status.noDataFound ||
            analystController.analystData.value.data == null) {
          return const Center(
            child: Text("No Data Found"),
          );
        }

        final data = analystController.analystData.value.data!;
        final bool isFree = data.isFree ?? true;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Stack(
                children: [
                  CustomNetworkImage(
                    imageUrl: "${ApiUrl.networkImage}${data.postImage ?? ""}",
                    height: 220.h,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  if (!isFree)
                    Positioned(
                      top: 12.h,
                      right: 12.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                              color: AppColors.amberColor, width: 1.w),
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
              Gap(16.h),

              // Title
              CustomText(
                text: data.postTitle ??
                    "Los Angeles Lakers —vs— Golden State Warriors.",
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                maxLines: 3,
                textAlign: TextAlign.start,
                color: AppColors.blackColor,
              ),
              Gap(20.h),

              // Detail Info Boxes
              _buildInfoBox("Sport Type", data.sportType ?? "Unknown"),
              Gap(12.h),
              _buildInfoBox(
                  "Prediction Type", data.predictionType ?? "Unknown"),
              Gap(12.h),
              _buildInfoBox("Win Rate", "${data.winRate ?? 0} %"),
              Gap(12.h),
              _buildInfoBox("Odds Range", data.oddsRange ?? "0.00"),
              Gap(12.h),
              _buildInfoBox(
                  "Posted On",
                  data.createdAt != null
                      ? DateFormat('dd MMMM yyyy').format(data.createdAt!)
                      : "Unknown"),
              Gap(32.h),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoBox(String title, String value) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            color: AppColors.secondTextColor.withOpacity(0.7),
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
          Gap(4.h),
          CustomText(
            text: value,
            color: AppColors.blackColor,
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}
