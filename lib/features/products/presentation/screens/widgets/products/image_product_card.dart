import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:flutter/material.dart';

class ImageProductCard extends StatelessWidget {
  const ImageProductCard(
      {super.key, required this.productEntity, this.fit = BoxFit.cover});
  final ProductEntity productEntity;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.image_not_supported_outlined,
        size: 34, color: context.color.textColor!.withValues(alpha: .45));
    return ColoredBox(
      color: context.color.chatBackgroundColor!,
      child: productEntity.productImage.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: productEntity.productImage,
              fit: fit,
              placeholder: (context, url) => const Center(
                child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: ColorsDark.blueLight2)),
              ),
              errorWidget: (context, url, error) => fallback,
            ),
    );
  }
}
