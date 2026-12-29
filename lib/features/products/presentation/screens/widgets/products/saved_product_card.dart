import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/image_product_card.dart';

class SavedProductCard extends StatelessWidget {
  final ProductEntity product;
  final String currentUserId;
  final VoidCallback onTap;
  final bool canEdit;

  const SavedProductCard(
      {super.key,
      required this.product,
      required this.currentUserId,
      required this.canEdit,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final isFav = product.favBy?.contains(currentUserId) ?? false;
    final accent = color.mainColor == ColorsDark.mainColor
        ? ColorsDark.blueLight1
        : ColorsDark.bublechat;
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        decoration: BoxDecoration(
          color: color.mainColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.textColor!.withValues(alpha: .1)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0C102B55), offset: Offset(0, 6), blurRadius: 16)
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                AspectRatio(
                    aspectRatio: 1,
                    child: ImageProductCard(
                        productEntity: product, fit: BoxFit.contain)),
                PositionedDirectional(
                    start: 12,
                    top: 14,
                    end: 62,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .96),
                            borderRadius: BorderRadius.circular(18)),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 7),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.circle,
                                  size: 8,
                                  color: product.isAvailable
                                      ? const Color(0xff159966)
                                      : Colors.redAccent),
                              const SizedBox(width: 6),
                              Flexible(
                                  child: Text(
                                      (product.isAvailable
                                              ? 'listing_available'
                                              : 'sold_out')
                                          .tr(),
                                      style: const TextStyle(
                                          color: ColorsDark.black2,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600))),
                            ])),
                      ),
                    )),
                PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: IconButton(
                      tooltip: (isFav ? 'market_unsave' : 'market_save').tr(),
                      style:
                          IconButton.styleFrom(backgroundColor: Colors.white),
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
                              .toggleLikePost(product, currentUserId);
                        }
                      },
                    )),
              ]),
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.type?.trim().isNotEmpty ?? false) ...[
                          Text(product.type!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color:
                                      color.textColor!.withValues(alpha: .65),
                                  fontSize: 13)),
                          const SizedBox(height: 4),
                        ],
                        Text(product.productTitle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: color.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                height: 1.3)),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                              child: Text(product.price,
                                  style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20))),
                          const SizedBox(width: 8),
                          Flexible(
                              child: TextButton.icon(
                            onPressed: canEdit
                                ? () => GoRouter.of(context)
                                    .push(AppRoutes.addProduct, extra: product)
                                : onTap,
                            style: TextButton.styleFrom(
                                foregroundColor: accent,
                                backgroundColor: accent.withValues(alpha: .10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            icon: Icon(
                                canEdit
                                    ? Icons.edit_outlined
                                    : Icons.arrow_forward_rounded,
                                size: 17),
                            label: Text(
                                (canEdit ? 'edit_product' : 'listing_view')
                                    .tr(),
                                textAlign: TextAlign.center),
                          )),
                        ]),
                      ])),
            ]),
          ),
        ),
      ),
    );
  }
}
