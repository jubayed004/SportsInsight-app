import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_button/custom_button.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:betwise_app/presentation/widget/text_field/otp_text_field.dart';
import 'package:betwise_app/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key, required this.email, required this.isSignUp});

  final String email;
  final bool isSignUp;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _authController = GetControllers.instance.getAuthController();
  final _formKey = GlobalKey<FormState>();
  final accountVerifyOtp = TextEditingController();

  @override
  void dispose() {
    accountVerifyOtp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: CustomBackButton(
          onTap: () {
            AppRouter.route.pop();
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: "6-digit code",
                    fontWeight: FontWeight.w600,

                    fontSize: 30),
                Gap(8),
                CustomText(
                  text: "${"Please enter the code we've sent to"} ${widget.email}",
                  color: AppColors.secondTextColor,
                  maxLines: 2,
                  textAlign: TextAlign.start,),
                const Gap(24),

                ///==================== PIN Put input Field =======================
                Align(
                  alignment: Alignment.center,
                  child: OtpTextField(
                    controller: accountVerifyOtp,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Obx(() =>
                        TextButton(
                          onPressed: () {
                            if (widget.isSignUp) {
                              if (_authController.resendActiveLoading.value ==
                                  false) {
                                _authController.resendActiveOTP(email: widget.email);
                              }
                            } else {
                              if (_authController.resendOTPLoading.value ==
                                  false) {
                                _authController.resendOTP(email: widget.email);
                              }
                            }
                          },
                          child: widget.isSignUp ? Text(
                            _authController.resendActiveLoading.value
                                ? "loading"
                                : "resend otp",
                            style: const TextStyle(
                                decoration: TextDecoration.underline),
                          ) : Text(
                            _authController.resendOTPLoading.value ? "loading"
                                : "resend otp",
                            style: const TextStyle(
                                decoration: TextDecoration.underline),
                          ),
                        ),
                    ),
                  ],
                ),
                Gap(24),

                Obx(() {
                  return CustomButton(
                    isLoading: widget.isSignUp
                        ? _authController.activeLoading.value
                        : _authController.otpLoading.value,
                    title: "Confirm",
                    onTap: () {
                      if (widget.isSignUp) {
                        _authController.activeAccount(
                            email: widget.email, otp: accountVerifyOtp.text);
                      } else {
                        _authController.otpVerify(
                            email: widget.email, otp: accountVerifyOtp.text);
                      }
                    },
                  );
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
