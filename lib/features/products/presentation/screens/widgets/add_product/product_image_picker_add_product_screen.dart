import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductImagePickerAddProductScreen extends StatelessWidget {
  final VoidCallback? onTap;
  final String? url;
  final bool uploading;
  const ProductImagePickerAddProductScreen(
      {super.key,
      required this.onTap,
      required this.url,
      required this.uploading});

  @override
  Widget build(BuildContext context) {
    final hasImage = url?.isNotEmpty ?? false;
    final accent = context.color.mainColor == ColorsDark.mainColor
        ? ColorsDark.blueLight1
        : ColorsDark.bublechat;
    return Material(
      color: accent.withValues(alpha: .08),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withValues(alpha: .24))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 118,
          child: Stack(fit: StackFit.expand, children: [
            if (hasImage) EditorPhoto(url: url!),
            if (uploading)
              const ColoredBox(
                  color: Colors.black38,
                  child: Center(
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2)))
            else if (hasImage)
              PositionedDirectional(
                  bottom: 6,
                  end: 6,
                  child: Tooltip(
                    message: 'listing_change'.tr(),
                    child: const CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 15,
                        child: Icon(Icons.edit_outlined,
                            color: ColorsDark.bublechat, size: 17)),
                  ))
            else
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_a_photo_outlined, size: 28, color: accent),
                const SizedBox(height: 8),
                Text('listing_cover_hint'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ]),
          ]),
        ),
      ),
    );
  }
}

class EditorPhoto extends StatelessWidget {
  final String url;
  const EditorPhoto({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => const Center(
          child: SizedBox.square(
              dimension: 21, child: CircularProgressIndicator(strokeWidth: 2))),
      errorWidget: (context, url, error) =>
          Icon(Icons.broken_image_outlined, color: context.color.textColor),
    );
  }
}
