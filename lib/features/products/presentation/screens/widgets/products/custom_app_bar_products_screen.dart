import 'package:chat_app/features/products/presentation/screens/widgets/products/circle_button_app_bar_products_screen.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CustomAppBarProductsScreen extends StatelessWidget {
  final VoidCallback onMenuTap;
  const CustomAppBarProductsScreen({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleButtonAppBarProductsScreen(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: () {
                GoRouter.of(context).pop();
              }),
          Expanded(
            child: CustomTextWidget(
              text: 'market_title'.tr(),
              textAlign: TextAlign.center,
              textStyle: TextStyle(
                color: context.color.textColor,
                fontWeight: FontDetails.boldFontWeight,
                fontSize: 20.sp.clamp(18, 24),
              ),
            ),
          ),
          CircleButtonAppBarProductsScreen(
              icon: Icons.menu_rounded, onTap: onMenuTap),
        ],
      ),
    );
  }
}
