import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/services/animate_do.dart';
import 'package:chat_app/core/utils/app_images.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/more_info_app_bar.dart';
import 'package:chat_app/shared_widgets/app_version_text.dart';
import 'package:chat_app/shared_widgets/buttons/custom_linear_btn.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color.onbordingWaveColor1,
      appBar: moreInfoAppBar(context, 'about_app'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomFadeInDown(
                      duration: 400,
                      child: Padding(
                        padding: EdgeInsets.only(top: 48.h, bottom: 32.h),
                        child: Image.asset(AppImages.appLogoImg, width: 158.r),
                      ),
                    ),
                    Column(
                      children: [
                        CustomTextWidget(
                          text: 'app_name'.tr(context: context),
                          textStyle: TextStyle(
                            fontSize: 34.sp,
                            color: context.color.textSplashColor,
                            fontWeight: FontDetails.blackFontWeight,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        const AppVersionText(),
                        SizedBox(height: 20.h),
                        CustomTextWidget(
                          text: 'about_description'.tr(context: context),
                          textAlign: TextAlign.center,
                          maxLines: 5,
                          textStyle: TextStyle(
                            color: context.color.textColor,
                            height: 1.6,
                            fontSize: FontDetails.fontSizeS,
                          ),
                        ),
                      ],
                    ),
                    CustomFadeInUp(
                      duration: 400,
                      child: Padding(
                        padding: EdgeInsets.only(top: 36.h, bottom: 44.h),
                        child: CustomLinearButton(
                          onPressed: () {
                            GoRouter.of(context).push(AppRoutes.helpCenter);
                          },
                          width: double.infinity,
                          height: 54.h.clamp(48.0, 64.0),
                          child: CustomTextWidget(
                            text: 'help_center'.tr(context: context),
                            textStyle: TextStyle(
                              fontWeight: FontDetails.boldFontWeight,
                              color: Colors.white,
                              fontSize: FontDetails.fontSizeM,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
