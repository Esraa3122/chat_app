import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/data/models/help_question_model.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpCategories extends StatelessWidget {
  const HelpCategories({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: helpCategories.map((category) {
          final selected = category == selectedCategory;
          return Padding(
            padding: EdgeInsetsDirectional.only(end: 8.w),
            child: ChoiceChip(
              selected: selected,
              onSelected: (_) => onSelected(category),
              selectedColor: ColorsDark.blueLight2,
              labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
              backgroundColor: Color.alphaBlend(
                  context.color.textColor!.withValues(alpha: 0.07),
                  context.color.mainColor!),
              checkmarkColor: Colors.white,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r)),
              label: CustomTextWidget(
                text: category.tr(context: context),
                textStyle: TextStyle(
                  color: selected ? Colors.white : context.color.textColor,
                  fontSize: 13.sp,
                  fontWeight: FontDetails.mediumFontWeight,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
