import 'package:betwise_app/presentation/components/custom_text/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAlignText extends StatelessWidget {
  const CustomAlignText({
    super.key,
    this.alignment = Alignment.centerLeft,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.color,
  });

  final Alignment alignment;
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: CustomText(
          text: text,
          color: color,
          fontSize: fontSize ?? 16.sp,
          fontWeight: fontWeight ?? FontWeight.w400,
          maxLines: 1,
      ),
    );
  }
}
