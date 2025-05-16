// import 'package:flutter/material.dart';
// import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
//
// import '../../../controller/get_controllers.dart';
// import '../../../core/custom_assets/assets.gen.dart';
// import '../../../utils/app_colors/app_colors.dart';
// import '../../components/custom_image/custom_image.dart';
// import '../../components/custom_text/custom_text.dart';
// import 'model/notify_model.dart';
//
// class CheckNotify extends StatefulWidget {
//    CheckNotify({super.key});
//
//   @override
//   State<CheckNotify> createState() => _CheckNotifyState();
// }
//
// class _CheckNotifyState extends State<CheckNotify> {
//   final controller = GetControllers.instance.getNotifyController();
//
//
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//         appBar: AppBar(title: Text('data')),
//         body:
//         PagedListView<int, Result>(
//           pagingController: controller.pagingController,
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//           builderDelegate: PagedChildBuilderDelegate<Result>(
//             itemBuilder: (context, item, index){
//               return
//
//                 Container(
//                     margin: EdgeInsets.only(bottom: 8),
//                     decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(8),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.2),
//                             blurRadius: 24,
//                             offset: Offset(1, 1),
//                           )
//                         ]
//                     ),
//                     child: ListTile(
//                       title: CustomText(text:  item.title ?? "", maxLines: 2, color: AppColors.blackColor,textAlign: TextAlign.start,fontSize: 14,fontWeight: FontWeight.w500,),
//                       subtitle:   CustomText(text: item.message?? "Your subscription to Gold Analyst – Mark Jensen has been updated successfully.",
//                         maxLines: 4,
//                         color: AppColors.blackColor,
//                         textAlign: TextAlign.start,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       trailing:  Assets.icons.remove.svg(
//                         height: 26,
//                         width: 26,
//                         colorFilter: const ColorFilter.mode(
//                           Color(0xFF6B7280),
//                           BlendMode.srcIn,
//                         ),
//                       ),
//                       leading: Container(
//                         padding: EdgeInsets.only(left: 4,right: 4,top: 12,bottom: 12),
//                         decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(60),
//                             border: Border.all(color: Colors.black.withAlpha(40),width: 1),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withValues(alpha: 0.2),
//                                 blurRadius: 24,
//                                 offset: Offset(1, 1),
//                               )
//                             ]
//                         ),
//                         child: CustomImage(imageSrc: "assets/icons/bwpicon.svg",),
//                       ),
//                     )
//                 );
//             },
//           ),
//
//         ),
//         // ListView.builder(
//         //     itemCount: 4,
//         //     itemBuilder: (context, index) {
//         //   return Container(
//         //       margin: EdgeInsets.only(bottom: 8),
//         //       decoration: BoxDecoration(
//         //           color: Colors.white,
//         //           borderRadius: BorderRadius.circular(8),
//         //           boxShadow: [
//         //             BoxShadow(
//         //               color: Colors.black.withValues(alpha: 0.2),
//         //               blurRadius: 24,
//         //               offset: Offset(1, 1),
//         //             )
//         //           ]),
//         //       child: ListTile(
//         //         title: CustomText(
//         //           text: "",
//         //           maxLines: 2,
//         //           color: AppColors.blackColor,
//         //           textAlign: TextAlign.start,
//         //           fontSize: 14,
//         //           fontWeight: FontWeight.w500,
//         //         ),
//         //         subtitle: CustomText(
//         //           text:
//         //               "Your subscription to Gold Analyst – Mark Jensen has been updated successfully.",
//         //           maxLines: 4,
//         //           color: AppColors.blackColor,
//         //           textAlign: TextAlign.start,
//         //           overflow: TextOverflow.ellipsis,
//         //         ),
//         //         trailing: Assets.icons.remove.svg(
//         //           height: 26,
//         //           width: 26,
//         //           colorFilter: const ColorFilter.mode(
//         //             Color(0xFF6B7280),
//         //             BlendMode.srcIn,
//         //           ),
//         //         ),
//         //         leading: Container(
//         //           padding:
//         //               EdgeInsets.only(left: 4, right: 4, top: 12, bottom: 12),
//         //           decoration: BoxDecoration(
//         //               color: Colors.white,
//         //               borderRadius: BorderRadius.circular(60),
//         //               border: Border.all(
//         //                   color: Colors.black.withAlpha(40), width: 1),
//         //               boxShadow: [
//         //                 BoxShadow(
//         //                   color: Colors.black.withValues(alpha: 0.2),
//         //                   blurRadius: 24,
//         //                   offset: Offset(1, 1),
//         //                 )
//         //               ]),
//         //           child: CustomImage(
//         //             imageSrc: "assets/icons/bwpicon.svg",
//         //           ),
//         //         ),
//         //       ));
//         // })
//
//     );
//   }
// }
