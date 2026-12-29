import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/product_image_picker_add_product_screen.dart';

class MultiImagePickerAddProductScreen extends StatelessWidget {
  final bool uploading;
  const MultiImagePickerAddProductScreen({super.key, required this.uploading});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final images = cubit.uploudedGallaryImages;
    return SizedBox(
      height: 118,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (images.isNotEmpty) ...[
            SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (_, index) => const SizedBox(width: 8),
                  itemCount: images.length,
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox.square(
                        dimension: 60,
                        child: Stack(fit: StackFit.expand, children: [
                          EditorPhoto(url: images[index]),
                          PositionedDirectional(
                              top: 0,
                              end: 0,
                              child: IconButton(
                                tooltip: 'listing_remove'.tr(),
                                style: IconButton.styleFrom(
                                    backgroundColor: Colors.black54,
                                    minimumSize: const Size.square(26),
                                    padding: EdgeInsets.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap),
                                onPressed: () =>
                                    cubit.removeGalleryImage(images[index]),
                                icon: const Icon(Icons.close_rounded,
                                    color: Colors.white, size: 16),
                              )),
                        ])),
                  ),
                )),
            const SizedBox(height: 8),
          ],
          Expanded(
              child: Material(
            borderRadius: BorderRadius.circular(15),
            color: context.color.chatBackgroundColor,
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: cubit.pickAndUploadGalleryImages,
              child: Center(
                  child: uploading
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Flex(
                          direction:
                              images.isEmpty ? Axis.vertical : Axis.horizontal,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                size: images.isEmpty ? 28 : 20,
                                color: context.color.textColor),
                            const SizedBox(width: 6, height: 8),
                            Flexible(
                                child: Text('listing_gallery'.tr(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: context.color.textColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13))),
                          ],
                        )),
            ),
          )),
        ],
      ),
    );
  }
}
