import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:go_router/go_router.dart';

class SectionHeaderProductsScreen extends StatelessWidget {
  final String title;
  final int count;
  const SectionHeaderProductsScreen(
      {super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: CustomTextWidget(
              text: title,
              textStyle: TextStyle(
                  fontSize: 18.sp.clamp(16, 22),
                  fontWeight: FontDetails.boldFontWeight,
                  color: context.color.textColor),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
                color: context.color.chatBackgroundColor,
                borderRadius: BorderRadius.circular(24)),
            child: Text('$count',
                style: TextStyle(
                    color: context.color.textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
          IconButton(
            tooltip: 'my_favorites'.tr(),
            icon: Icon(Icons.favorite_border_rounded,
                color: context.color.textColor),
            onPressed: () => GoRouter.of(context).push(AppRoutes.favProducts),
          ),
        ],
      ),
    );
  }
}
