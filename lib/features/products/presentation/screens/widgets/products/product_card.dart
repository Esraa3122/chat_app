import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/image_product_card.dart';

class ProductCard extends StatelessWidget {
  final ProductEntity productEntity;
  final String currentUserId;
  const ProductCard(
      {super.key, required this.productEntity, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final isFav = productEntity.favBy?.contains(currentUserId) ?? false;
    final isDark = context.color.mainColor == ColorsDark.mainColor;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.color.mainColor,
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: context.color.textColor!.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageProductCard(productEntity: productEntity),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: IconButton(
                    tooltip: (isFav ? 'market_unsave' : 'market_save').tr(),
                    style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: .94)),
                    icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? Colors.red : ColorsDark.black1,
                        size: 20),
                    onPressed: () {
                      if (currentUserId.isNotEmpty) {
                        context
                            .read<ProductCubit>()
                            .toggleLikePost(productEntity, currentUserId);
                      }
                    },
                  ),
                ),
                if (!productEntity.isAvailable)
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    end: 8,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: ColorsDark.black2,
                            borderRadius: BorderRadius.circular(20)),
                        child: CustomTextWidget(
                          text: 'sold_out'.tr(),
                          maxLines: 1,
                          textStyle: const TextStyle(
                              fontSize: 12,
                              color: ColorsDark.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: SizedBox(
                height: MediaQuery.textScalerOf(context).scale(15) * 2.7 + 1,
                child: Text(productEntity.productTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontDetails.mediumFontWeight,
                        color: context.color.textColor))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 5, 12, 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(productEntity.price,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 17,
                      height: 1.25,
                      fontWeight: FontDetails.boldFontWeight,
                      color: isDark
                          ? ColorsDark.blueLight1
                          : ColorsDark.bublechat)),
            ),
          ),
        ],
      ),
    );
  }
}
