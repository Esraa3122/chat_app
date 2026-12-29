import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDescriptionSection extends StatelessWidget {
  final ProductEntity productEntity;
  const ProductDescriptionSection({super.key, required this.productEntity});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
      builder: (context, state) {
        final cubit = context.read<ProductCubit>();
        final bool isExpanded = cubit.isDescriptionExpanded;

        final String description = productEntity.discription ?? "";
        final bool isLongText = description.characters.length > 100;

        final String displayText = (isLongText && !isExpanded)
            ? "${description.characters.take(100)}... "
            : "$description ";

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextWidget(
              text: "description".tr(),
              textStyle: TextStyle(
                fontSize: FontDetails.fontSizeM,
                color: context.color.textColor,
                fontWeight: FontDetails.boldFontWeight,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              displayText,
              style: TextStyle(
                color: context.color.textColor!.withValues(alpha: .78),
                height: 1.55,
                fontSize: FontDetails.fontSizeS,
              ),
            ),
            if (isLongText)
              TextButton(
                onPressed: cubit.toggleDescription,
                child: Text((isExpanded ? 'read_less' : 'read_more').tr()),
              ),
          ],
        );
      },
    );
  }
}
