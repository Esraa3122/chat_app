import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/data/models/help_question_model.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/help_answer_sheet.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpQuestionTile extends StatelessWidget {
  const HelpQuestionTile({super.key, required this.model});
  final HelpQuestionModel model;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
      title: CustomTextWidget(
        text: model.question.tr(context: context),
        maxLines: 5,
        textStyle: TextStyle(
          fontSize: FontDetails.fontSizeS,
          fontWeight: FontDetails.semiBoldFontWeight,
          color: context.color.textColor,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios_rounded,
          color: context.color.textColor, size: 16.sp),
      onTap: () {
        FocusScope.of(context).unfocus();
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: context.color.mainColor,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          barrierColor: Colors.black54,
          builder: (context) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: HelpAnswerSheet(model: model),
          ),
        );
      },
    );
  }
}
