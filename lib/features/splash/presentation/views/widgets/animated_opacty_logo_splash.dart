import 'package:chat_app/shared_widgets/app_version_text.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/splash/presentation/views/widgets/center_image_with_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnimatedOpactyLogoSplash extends StatelessWidget {
  const AnimatedOpactyLogoSplash({super.key, required this.showDetails});

  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: showDetails ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 600),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 20.h),
            child: const CenterImageWithText(),
          ),
          Positioned(bottom: 30.h, child: const AppVersionText()),
        ],
      ),
    );
  }
}
