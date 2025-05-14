import 'package:betwise_app/controller/get_controllers.dart';
import 'package:betwise_app/core/custom_assets/assets.gen.dart';
import 'package:betwise_app/core/route/routes.dart';
import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:betwise_app/presentation/widget/back_button/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_faq/flutter_easy_faq.dart';
import 'package:gap/gap.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get.dart';

class HelpFaqScreen extends StatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  State<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<HelpFaqScreen> {
  final controller = GetControllers.instance.getFaqController();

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
                  print(faqItem);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: EasyFaq(
                      backgroundColor: Colors.white,
                      question: faqItem?.question ?? "No Question",  // Handle null value for question
                      answer: faqItem?.description ?? "No Answer",  // Handle null value for answer
                      anserTextStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xff2A2A2A),
                      ),
                    ),
                  );
                },
              ),

              // Help Text

              CustomText(
                text: "Need More Help?",
                fontWeight: FontWeight.w500,
                fontSize: 16,
                textAlign: TextAlign.start,
              ),
              Gap(16),

              // Contact Card with Call Us
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: Assets.icons.callus.svg(),
                  title: Text("Call Us (+1-212-456-7890)"),
                  subtitle: Text("Our help line service is active: 24/7"),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

