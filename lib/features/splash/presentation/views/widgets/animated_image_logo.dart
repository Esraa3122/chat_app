import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/app_images.dart';
import 'package:flutter/material.dart';

class AnimatedImageLogo extends StatelessWidget {
  const AnimatedImageLogo({super.key, required this.fillFraction});

  final double logSize = 100.0;
  final double fillFraction;

  @override
  Widget build(BuildContext context) {
    final logo = context.color.mainColor == ColorsLight.mainColor
        ? AppImages.appLogoImg
        : context.images.iconSplash!;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Image.asset(
          logo,
          width: logSize,
          height: logSize,
          fit: BoxFit.contain,
          color: context.color.onbordingWaveColor2, 
          colorBlendMode: BlendMode.srcIn, 
        ),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: fillFraction),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: value,
                child: Image.asset(
                  logo,
                  width: logSize,
                  height: logSize,
                  fit: BoxFit.contain,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}