import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/data/models/help_question_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpSearchField extends StatelessWidget {
  const HelpSearchField({
    super.key,
    required this.controller,
    required this.selectedCategory,
    required this.onChanged,
    required this.onSelected,
  });

  final TextEditingController controller;
  final String selectedCategory;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final textColor = context.color.textColor!;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: FontDetails.fontSizeS, color: textColor),
      decoration: InputDecoration(
        hintText: 'search'.tr(context: context),
        hintStyle: TextStyle(color: textColor.withValues(alpha: 0.55)),
        prefixIcon: Icon(Icons.search, color: textColor.withValues(alpha: 0.5)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: textColor.withValues(alpha: 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: context.color.textSplashColor!),
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.text.isNotEmpty)
              IconButton(
                tooltip: 'help_clear'.tr(context: context),
                icon: Icon(Icons.close, color: textColor, size: 18.sp),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
            PopupMenuButton<String>(
              initialValue: selectedCategory,
              tooltip: 'help_filter'.tr(context: context),
              color: context.color.navBarbg,
              icon: Icon(Icons.tune, color: textColor, size: 20.sp),
              onSelected: onSelected,
              itemBuilder: (context) => helpCategories.map((category) {
                return PopupMenuItem<String>(
                  value: category,
                  child: Text(category.tr(context: context),
                      style: TextStyle(color: textColor)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
