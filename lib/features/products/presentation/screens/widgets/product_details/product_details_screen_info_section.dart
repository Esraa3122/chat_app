import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';

class ProductInfoSection extends StatelessWidget {
  final ProductEntity productEntity;
  const ProductInfoSection({super.key, required this.productEntity});

  @override
  Widget build(BuildContext context) {
    final accent = context.color.mainColor == ColorsDark.mainColor
        ? ColorsDark.blueLight1
        : ColorsDark.bublechat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (productEntity.type?.trim().isNotEmpty ?? false)
              CustomTextWidget(
                  text: productEntity.type!,
                  textStyle:
                      TextStyle(color: accent, fontWeight: FontWeight.w600)),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              decoration: BoxDecoration(
                color: context.color.chatBackgroundColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle,
                    color: productEntity.isAvailable
                        ? Colors.green
                        : Colors.redAccent,
                    size: 8),
                const SizedBox(width: 6),
                Flexible(
                    child: Text(
                        (productEntity.isAvailable
                                ? 'product_available'
                                : 'sold_out')
                            .tr(),
                        style: TextStyle(
                            color: context.color.textColor, fontSize: 13))),
              ]),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(productEntity.productTitle,
            style: TextStyle(
                fontSize: 22.sp.clamp(20, 26),
                color: context.color.textColor,
                fontWeight: FontDetails.boldFontWeight)),
        const SizedBox(height: 6),
        Text(productEntity.price,
            style: TextStyle(
                fontSize: 20.sp.clamp(18, 24),
                color: accent,
                fontWeight: FontDetails.boldFontWeight)),
      ],
    );
  }
}
