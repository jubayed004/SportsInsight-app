import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/components/custom_text_field/custom_text_field.dart';
import 'package:betwise_app/presentation/widget/align/custom_align_text.dart';
import 'package:betwise_app/presentation/widget/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/widget/text_field/custom_text_field.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SetNewPassword extends StatelessWidget {
  SetNewPassword({super.key, required this.email});

  final String email;

  final _authController = GetControllers.instance.getAuthController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomText(text: "Set Your New Password",
                    fontWeight: FontWeight.w800,
                    fontSize: 24),
                CustomText(
                  text: "Create a secure password to protect your account and get started seamlessly!"
                      .tr, color: AppColors.secondTextColor, maxLines: 2,),
                const Gap(24),

                ///=============================== Password text ==================================
                const Gap(12),
                CustomAlignText(text: "New Password"),
                const Gap(8),
                CustomTextField(
                  fillColor: Colors.white,
                  hintText: "enter your new password" ,
                  isPassword: true,
                  keyboardType: TextInputType.text,
                  textEditingController: _authController.resetPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),

                ///=============================== Confirm Password text ==================================
                const Gap(24),
                CustomAlignText(text: "New Confirm password"),
                const Gap(8),
                CustomTextField(
                  fillColor: Colors.white,
                  hintText: "confirm your new password" ,
                  isPassword: true,
                  keyboardType: TextInputType.text,
                  textEditingController: _authController.resetConfirmPassword,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "field can't be empty";
                    } else if (value != _authController.resetPassword.text) {
                      return "password should match";
                    }
                    return null;
                  },
                ),
                Gap(24),
                Obx(() {
                  return CustomButton(
                    isLoading: _authController.resetLoading.value,
                      title: "confirm", onTap: () {
                    if (_formKey.currentState!.validate()) {
                      _authController.reset(email: email);
                    }
                  });
                }),
                Gap(24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
