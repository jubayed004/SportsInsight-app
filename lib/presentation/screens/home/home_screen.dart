import 'package:vetbets_app/controller/get_controllers.dart';
import 'package:vetbets_app/core/route/route_path.dart';
import 'package:vetbets_app/core/route/routes.dart';
import 'package:vetbets_app/presentation/components/custom_text/custom_text.dart';
import 'package:vetbets_app/presentation/screens/no_internet/error_card.dart';
import 'package:vetbets_app/presentation/widget/custom_post_betwise/custom_post_betwise.dart';
import 'package:vetbets_app/service/api_url.dart';
import 'package:vetbets_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'model/home_model.dart';
import 'package:vetbets_app/helper/image/network_image.dart';
import 'package:vetbets_app/utils/app_const/app_const.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final homeController = GetControllers.instance.getHomeController();
  final controller = GetControllers.instance.getProfileController();
  final navigationController =
      GetControllers.instance.getNavigationControllerMain();

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          homeController.pagingController.refresh();
        },
        child: CustomScrollView(
          slivers: [
            const SliverGap(34),

            /// SliverAppBar (Floating & Snap)
            SliverAppBar(
              floating: false,
              snap: false,
              pinned: false,
              backgroundColor: Colors.white,
              elevation: 0,
              toolbarHeight: 90,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: EdgeInsets.zero,
                centerTitle: false,
                title: Padding(
                  padding:
                      const EdgeInsets.only(left: 16, bottom: 16, right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Container(
                              height: 50.h,
                              width: 50.w,
                              decoration:
                                  const BoxDecoration(shape: BoxShape.circle),
                              child: Obx(() => controller.loading.value ==
                                      Status.completed
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(25.r),
                                      child: CustomNetworkImage(
                                        imageUrl: controller.profile.value.data
                                                ?.profileImage ??
                                            "",
                                      ),
                                    )
                                  : Shimmer.fromColors(
                                      baseColor:
                                          AppColors.whiteColor.withAlpha(50),
                                      highlightColor:
                                          AppColors.whiteColor.withAlpha(100),
                                      child: Container(
                                        height: 50.h,
                                        width: 50.w,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    )),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(() {
                                  print(
                                      "Hello======================= ${controller.profile.value.data?.name ?? ""} ");
                                  return controller.loading.value ==
                                          Status.completed
                                      ? Text(
                                          "Hello ${controller.profile.value.data?.name ?? ""} ",
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        )
                                      : Shimmer.fromColors(
                                          baseColor: AppColors.whiteColor
                                              .withAlpha(50),
                                          highlightColor: AppColors.whiteColor
                                              .withAlpha(100),
                                          child: Container(
                                            height: 10.h,
                                            width: 120.w,
                                            color: AppColors.primaryColor,
                                          ),
                                        );
                                }),
                                Text(
                                  "Welcome to VetBets",
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      GestureDetector(
                        onTap: () {
                          navigationController.selectedNavIndex.value = 1;
                        },
                        child: Container(
                            height: 50.h,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Colors.black.withOpacity(0.3),
                                  width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8.r,
                                  spreadRadius: 1,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              spacing: 12,
                              children: [
                                Icon(Iconsax.search_favorite,
                                    color: AppColors.blackColor),
                                CustomText(
                                  text: "Search here....",
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.sp,
                                )
                              ],
                            )),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            /// Optional Extra UI
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text("Product Categories",
                    style: TextStyle(
                        fontSize: 18.sp, fontWeight: FontWeight.bold)),
              ),
            ),

            /// Paged Sliver List (works properly inside CustomScrollView)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: PagedSliverList<int, HomePost>(
                pagingController: homeController.pagingController,
                builderDelegate: PagedChildBuilderDelegate<HomePost>(
                  itemBuilder: (context, item, index) {
                    final time = DateFormat('dd MMMM yyyy')
                        .format(item.createdAt ?? DateTime.now());
                    final imageUrl =
                        "${ApiUrl.networkImage}${item.postImage ?? ""}";
                    print("=====POST IMAGE RAW===== ${item.postImage}");
                    print("=====POST IMAGE FINAL URL===== $imageUrl");
                    return CustomPostWidget(
                      date: time,
                      matchTitle: item.postTitle ?? "",
                      sportType: item.sportType ?? "Unknown",
                      predictionType: item.predictionType ?? "Unknown",
                      isFree: item.isFree ?? true,
                      isBlur: item.isBlur ?? false,
                      targetUser: item.targetUser ?? 'gold',
                      image: imageUrl,
                      onViewDetails: () {
                        AppRouter.route.pushNamed(
                            RoutePath.analystDetailsScreen,
                            extra: item.id);
                      },
                      onGetAccess: () {
                        AppRouter.route.pushNamed(RoutePath.subscriptionScreen);
                      },
                    );
                  },

                  // 👇 Error state for first load
                  firstPageErrorIndicatorBuilder: (context) => Center(
                    child: ErrorCard(
                      onTap: () => homeController.pagingController.refresh(),
                      text: homeController.pagingController.error.toString(),
                    ),
                  ),

                  // 👇 Error state for loading next page
                  newPageErrorIndicatorBuilder: (context) => Center(
                    child: ElevatedButton(
                      onPressed: () => homeController.pagingController
                          .retryLastFailedRequest(),
                      child: const Text("Retry"),
                    ),
                  ),

                  // 👇 Empty state when no items
                  noItemsFoundIndicatorBuilder: (context) => const Center(
                    child: Text(
                      "No posts found",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),

                  // 👇 Shimmer or loading indicator
                  firstPageProgressIndicatorBuilder: (context) => Column(
                    children: List.generate(
                        5,
                        (index) => Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Shimmer.fromColors(
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                    height: 120,
                                    width: double.infinity,
                                    color: Colors.white),
                              ),
                            )),
                  ),

                  newPageProgressIndicatorBuilder: (context) => const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
