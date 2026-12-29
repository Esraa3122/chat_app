import 'package:chat_app/core/utils/font_details.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/services/animate_do.dart';
import 'package:chat_app/features/splash/data/onboarding_model.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingPageContent extends StatelessWidget {
  final OnboardingModel model;

  const OnboardingPageContent({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: CustomFadeInDown(
              duration: 400,
              child: Image.asset(
                model.imagePath,
                height: 140.h,
                width: 290.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: 40.h),
          CustomFadeInUp(
            duration: 400,
            child: CustomTextWidget(
              text: model.title,
              textAlign: TextAlign.center,
              textStyle: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontDetails.boldFontWeight,
                color: context.color.textSplashColor,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          CustomFadeInUp(
            duration: 500,
            child: CustomTextWidget(
              text: model.description,
              maxLines: 3,
              textAlign: TextAlign.center,
              textStyle: TextStyle(
                fontSize: FontDetails.fontSizeS,
                color: context.color.textSplashColor!.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
