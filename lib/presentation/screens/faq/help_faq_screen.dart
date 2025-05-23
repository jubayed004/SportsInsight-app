import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_faq/flutter_easy_faq.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  final controller = GetControllers.instance.getFaqController();

  // প্লাস ছাড়া ফোন নম্বর
  final String phoneNumber = '12124567890';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        title: CustomText(
          text: "Help / Support",
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        leading: CustomBackButton(
          onTap: () {
            AppRouter.route.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Obx(() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.builder(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: controller.faqData.value.data?.length ?? 0,
                itemBuilder: (context, index) {
                  var faqItem = controller.faqData.value.data?[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: EasyFaq(
                      backgroundColor: Colors.white,
                      question: faqItem?.question ?? "No Question",
                      answer: faqItem?.description ?? "No Answer",
                      anserTextStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xff2A2A2A),
                      ),
                    ),
                  );
                },
              ),
              Gap(20),
              CustomText(
                text: "Need More Help?",
                fontWeight: FontWeight.w500,
                fontSize: 16,
                textAlign: TextAlign.start,
              ),
              Gap(16),
              Card(
                color: Colors.white,
                child: InkWell(
                  onTap: () => _openDialScreen(context, phoneNumber),
                  child: ListTile(
                    leading: Assets.icons.callus.svg(),
                    title: Text("Call Us (+1-212-456-7890)"),
                    subtitle: Text("Our help line service is active: 24/7"),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _openDialScreen(BuildContext context, String phoneNumber) async {
    final Uri dialUri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      if (await canLaunchUrl(dialUri)) {
        bool launched = await launchUrl(dialUri, mode: LaunchMode.externalApplication);
        if (!launched) {
          _showErrorDialog(context, "Dialer app found but failed to open.");
        }
      } else {
        // এখানে আপনি ইউজারকে নম্বর কপি করার অপশন দিতে পারেন
        _showErrorDialog(context, "No dialer app found on this device.");
      }
    } catch (e) {
      _showErrorDialog(context, "Error: ${e.toString()}");
    }
  }


  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          )
        ],
      ),
    );
  }
}
