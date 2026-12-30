import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AppVersionText extends StatelessWidget {
  const AppVersionText({super.key});

  static const String version = '1.3.1';

  @override
  Widget build(BuildContext context) {
    return CustomTextWidget(
      text: "${'about_version'.tr(context: context)} $version",
      textStyle: TextStyle(
        fontSize: FontDetails.fontSizeXS,
        color: context.color.textSplashColor,
        fontWeight: FontDetails.mediumFontWeight,
      ),
    );
  }
}
