import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/circle_button_app_bar_products_screen.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

PreferredSizeWidget appBarAddProductScreen(BuildContext context, String title) {
  return AppBar(
    backgroundColor: context.color.mainColor,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    leadingWidth: 64,
    leading: CircleButtonAppBarProductsScreen(
      icon: Icons.arrow_back_ios_new_rounded,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: () => GoRouter.of(context).pop(),
    ),
    title: CustomTextWidget(
      text: title,
      textStyle: TextStyle(
          color: context.color.textColor,
          fontWeight: FontWeight.bold,
          fontSize: 20),
    ),
  );
}
