import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/route/route_path.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/helper/dialog/show_custom_animated_dialog.dart';
import 'package:betwise_app/helper/toast_message/toast_message.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/components/custom_text_field/custom_text_field.dart';
import 'package:betwise_app/presentation/screens/other/widget/setting_notification_card.dart';
import 'package:betwise_app/presentation/screens/profile/profile_screen.dart';
import 'package:betwise_app/presentation/screens/profile/widgets/profile_box_card.dart';
import 'package:betwise_app/presentation/widget/align/custom_align_text.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/presentation/widget/text_field/custom_text_field.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final controller = GetControllers.instance.getOtherController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          title: CustomText(
            text: "Account Setting",
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          leading: CustomBackButton(
            onTap: () {
              AppRouter.route.pop();
            },
          )),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            ProfileBoxCard(
              icons: Assets.icons.mysubscip.svg(),
              text: "My Subscription",
              onTap: () => AppRouter.route.pushNamed(RoutePath.subscriptionStatusScreen),
            ),
            ProfileBoxCard(
              icons: Assets.icons.changepass.svg(),
              text: "Change Password",
              onTap: () {
                AppRouter.route.pushNamed(RoutePath.changePasswordScreen);
              },
            ),
            ProfileBoxCard(
              iconColor: Colors.red,
              color: Colors.red,
              icons: Assets.icons.deletedaccount.svg(height: 24, width: 24),
              text: "Delete Account",
              onTap: () {
                // Step 1: Warning Dialog
                showCustomAnimatedDialog(
                  animationSrc: "assets/images/warning.png",
                  context: context,
                  title: "Warning",
                  subtitle: "Are you sure you want to permanently delete your account? This action cannot be undone.",
                  actionButton: [
                    // Cancel Button
                    CustomButton(
                      width: double.infinity,
                      height: 36,
                      fillColor: Colors.white,
                      borderWidth: 1,
                      borderColor: AppColors.greenColor,
                      onTap: () {
                        AppRouter.route.pop();
                      },
                      textColor: AppColors.greenColor,
                      title: "Cancel",
                      isBorder: true,
                      fontSize: 14.sp,
                    ),
                    const SizedBox(height: 12),
                    // Confirm Button -> Open Password Dialog
                    CustomButton(
                      width: double.infinity,
                      height: 36,
                      onTap: () {
                        AppRouter.route.pop(); // Close first dialog

                        final TextEditingController deletePassword = TextEditingController();

                        // Step 2: Password Input Dialog
                        showCustomAnimatedDialog(
                          animationSrc: "assets/images/warning.png",
                          context: context,
                          title: "Warning",
                          subtitle: "Please enter your password to permanently delete your account.",
                          contentWidget: TextField(
                            controller: deletePassword,
                            obscureText: true,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: "Enter your password",
                            ),
                          ),
                          actionButton: [
                            // Cancel
                            CustomButton(
                              width: double.infinity,
                              height: 36,
                              fillColor: Colors.white,
                              borderWidth: 1,
                              borderColor: AppColors.greenColor,
                              onTap: () {
                                AppRouter.route.pop();
                              },
                              textColor: AppColors.greenColor,
                              title: "Cancel",
                              isBorder: true,
                              fontSize: 14.sp,
                            ),
                            const SizedBox(height: 12),
                            // Confirm -> Call deleteAccount()
                            CustomButton(
                              width: double.infinity,
                              height: 36,
                              onTap: () async {
                                if (deletePassword.text.trim().isEmpty) {
                                  toastMessage(message: "Password cannot be empty");
                                  return;
                                }

                                AppRouter.route.pop(); // Close password dialog

                                controller.deletePassword.text = deletePassword.text.trim();
                                await controller.deleteAccount();
                              },
                              title: "Confirm",
                              fontSize: 14.sp,
                            ),
                          ],
                        );
                      },
                      title: "Confirm",
                      fontSize: 14.sp,
                    ),
                  ],
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
