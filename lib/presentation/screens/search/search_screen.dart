import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/screens/home/model/home_model.dart';
import 'package:betwise_app/presentation/screens/no_internet/error_card.dart';
import 'package:betwise_app/presentation/widget/custom_post_betwise/custom_post_betwise.dart';
import 'package:betwise_app/service/api_url.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:iconsax/iconsax.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'widget/search_drawer.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = GetControllers.instance.getSearchScreenController();
  final _scaffoldState = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        key: _scaffoldState,
        endDrawer: SearchDrawer(),
        body: RefreshIndicator(
          onRefresh: () async {
            controller.pagingController.refresh();
          },
          child: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                floating: true,
                pinned: false,
                delegate: _SearchHeaderDelegate(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: CupertinoSearchTextField(
                              controller: controller.searchController,
                              onSubmitted: (value) {
                                controller.search.value = value;
                                controller.pagingController.refresh();
                              },
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: Icon(Iconsax.search_favorite,
                                    color: AppColors.blackColor),
                              ),
                              placeholder: "Chicago Bulls vs Brooklyn Nets",
                              decoration: BoxDecoration(
                                border:
                                Border.all(color: Colors.black, width: 1),
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                        const Gap(8),
                        GestureDetector(
                          onTap: () {
                             controller.search.value = "";
                            controller.searchController.clear();
                            _scaffoldState.currentState?.openEndDrawer();
                          },
                          child: Container(
                            height: 50,
                            width: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              border:
                              Border.all(color: Colors.black, width: 1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Assets.icons.filltericon.svg(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: PagedSliverList<int, HomePost>(
                  pagingController: controller.pagingController,
                  builderDelegate: PagedChildBuilderDelegate<HomePost>(
                    itemBuilder: (context, item, index) {
                      final time = GetTimeAgo.parse(item.updatedAt ?? DateTime.now());
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16, top: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.greenColor.withValues(alpha: 0.4),
                              width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(1, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: CustomPostWidget(
                            timeAgo: time,
                            matchTitle: item.postTitle??"🏀 Los Angeles Lakers ─vs─ Golden State Warriors.",
                            predictions: item.predictionDescription ?? "",
                            analystLabel:" ${item.targetUser ?? "Gold Analyst"} Analyst",
                            image:"${ ApiUrl.networkImage}${item.postImage ??""}",
                          ),
                        ),
                      );
                    },
                    firstPageErrorIndicatorBuilder: (context) {
                      return Center(
                        child: ErrorCard(
                          onTap: () => controller.pagingController.refresh(),
                          text: controller.pagingController.error,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Delegate class for scrollable search/filter app bar
class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SearchHeaderDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: Colors.white,
      elevation: overlapsContent ? 4 : 0,
      child: child,
    );
  }

  @override
  double get maxExtent => 60;

  @override
  double get minExtent => 60;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
