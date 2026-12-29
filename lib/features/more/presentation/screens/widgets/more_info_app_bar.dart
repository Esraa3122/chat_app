import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

AppBar moreInfoAppBar(BuildContext context, String title) {
  return AppBar(
    backgroundColor: context.color.mainColor,
    foregroundColor: context.color.textColor,
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    elevation: 0,
    leading: BackButton(color: context.color.textColor),
    title: CustomTextWidget(
      text: title.tr(context: context),
      textStyle: TextStyle(
        color: context.color.textColor,
        fontSize: 18.sp,
        fontWeight: FontDetails.boldFontWeight,
      ),
    ),
  );
}
