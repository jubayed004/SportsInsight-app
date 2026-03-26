import 'package:vetbets_app/controller/get_controllers.dart';
import 'package:vetbets_app/core/custom_assets/assets.gen.dart';
import 'package:vetbets_app/presentation/components/custom_button/custom_button.dart';
import 'package:vetbets_app/presentation/components/custom_image/custom_image.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/presentation/screens/notify/model/notify_model.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class NotifyScreen extends StatefulWidget {
  const NotifyScreen({super.key});

  @override
  State<NotifyScreen> createState() => _NotifyScreenState();
}

class _NotifyScreenState extends State<NotifyScreen> {
  final controller = GetControllers.instance.getNotifyController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          title: CustomText(text: "Notification",fontWeight: FontWeight.w500,fontSize: 16,),
      ),
      body:

      RefreshIndicator(
        onRefresh: () async{
          controller.pagingController.refresh();
        },
        child:PagedListView<int, NotificationItem>(
          pagingController: controller.pagingController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          builderDelegate: PagedChildBuilderDelegate<NotificationItem>(
            itemBuilder: (context, item, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(1, 1),
                    )
                  ],
                ),
                child: ListTile(
                  title: CustomText(
                    text: item.title ?? "",
                    maxLines: 2,
                    color: AppColors.blackColor,
                    textAlign: TextAlign.start,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  subtitle: CustomText(
                    text: item.message ??
                        "Your subscription to Gold Analyst – Mark Jensen has been updated successfully.",
                    maxLines: 4,
                    color: AppColors.blackColor,
                    textAlign: TextAlign.start,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: GestureDetector(
                    onTap: () {
                      if (item.id != null) {
                        controller.deleteNotification(item.id ?? "");
                      }
                    },
                    child: Assets.icons.remove.svg(
                      height: 26,
                      width: 26,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF6B7280),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: Colors.black.withAlpha(40),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 24,
                          offset: const Offset(1, 1),
                        )
                      ],
                    ),
                    child: const CustomImage(imageSrc: "assets/icons/bwpicon.svg"),
                  ),
                ),
              );
            },

            // 👇 Error & Empty States
            firstPageErrorIndicatorBuilder: (context) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
              Icon(
                Icons.wifi_off,
                size: 64,
                color: Colors.orange[400],
              ),
              Gap(16),
              CustomText(
                text: "No Internet Connection",
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.orange[600],
              ),
              Gap(8),
              CustomText(
                text: "Please check your connection and try again",
                fontSize: 14,
                color: Colors.grey[600],
                textAlign: TextAlign.center,
              ),
              Gap(24),
              CustomButton(
                width: 120,
                height: 40,
                onTap:() => controller.pagingController.refresh(),
                title: "Retry",
                fontSize: 14,
              )
                ],
              ),
            ),

            newPageErrorIndicatorBuilder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => controller.pagingController.retryLastFailedRequest(),
                child: const Text("Retry"),
              ),
            ),

            noItemsFoundIndicatorBuilder: (context) => const Center(
              child: CustomText(
                text: "No notifications found",
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
        )

      ),
    );
  }
}
