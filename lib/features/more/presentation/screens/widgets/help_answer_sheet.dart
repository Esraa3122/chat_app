import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/data/models/help_question_model.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpAnswerSheet extends StatelessWidget {
  const HelpAnswerSheet({super.key, required this.model});
  final HelpQuestionModel model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CustomTextWidget(
                text: 'help_answer'.tr(context: context),
                textStyle: TextStyle(
                  color: context.color.textColor,
                  fontSize: FontDetails.fontSizeM,
                  fontWeight: FontDetails.boldFontWeight,
                ),
              ),
            ),
            SizedBox(height: 22.h),
            Text(
              model.question.tr(context: context),
              style: TextStyle(
                color: context.color.textColor,
                fontSize: FontDetails.fontSizeM,
                fontWeight: FontDetails.boldFontWeight,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              model.answer.tr(context: context),
              style: TextStyle(
                color: context.color.textColor,
                fontSize: FontDetails.fontSizeS,
                height: 1.7,
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
