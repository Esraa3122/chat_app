import 'package:chat_app/config/app/upload_image/presentation/screens/widgets/image_pick.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/enum/alert_enum.dart';
import 'package:chat_app/core/services/alert_service.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/add_product_button.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/app_bar_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/is_product_available.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/multi_image_picker_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/product_image_picker_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/product_section_title_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/product_editor_fields.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends StatefulWidget {
  final ProductEntity? productToEdit;
  const AddProductScreen({super.key, this.productToEdit});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  bool get isEditMode => widget.productToEdit != null;

  @override
  void initState() {
    super.initState();
    context.read<ProductCubit>().initEditData(widget.productToEdit);
  }

  void _save(ProductCubit cubit) {
    if (!cubit.formKey.currentState!.validate()) return;
    if (cubit.uploadedImageUrl == null && !isEditMode) {
      AlertService().showAlert(
        context: context,
        subtitle: 'please_upload_product_image'.tr(),
        status: AlertStatus.error,
      );
      return;
    }
    if (isEditMode) {
      cubit.updateCurrentProduct(widget.productToEdit!);
    } else {
      cubit.createNewProduct();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    return BlocConsumer<ProductCubit, ProductState>(
      listener: (context, state) {
        if (state is ProductActionSuccess) {
          GoRouter.of(context).pop();
          AlertService().showAlert(
              context: context,
              subtitle: state.message,
              status: AlertStatus.success);
        } else if (state is ProductError) {
          AlertService().showAlert(
              context: context,
              subtitle: state.message,
              status: AlertStatus.error);
        }
      },
      builder: (context, state) {
        final uploading = state is ProductMainImageUploading ||
            state is ProductGalleryImageUploading;
        final busy = uploading || state is ProductLoading;
        return Scaffold(
          backgroundColor: Color.alphaBlend(
              ColorsDark.bublechat.withValues(alpha: .045),
              context.color.mainColor!),
          appBar: appBarAddProductScreen(
              context, (isEditMode ? 'edit_product' : 'add_product').tr()),
          bottomNavigationBar: AddProductButton(
            title: (uploading
                    ? 'uploading'
                    : isEditMode
                        ? 'save_changes'
                        : 'add_product')
                .tr(),
            icon: isEditMode ? Icons.check_rounded : Icons.add_rounded,
            onPressed: () => _save(cubit),
            isLoading: busy,
          ),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: cubit.formKey,
                    child: Column(children: [
                      _EditorSection(
                          title: 'listing_photos'.tr(),
                          child: AbsorbPointer(
                            absorbing: busy,
                            child: Row(children: [
                              Expanded(
                                  child: ProductImagePickerAddProductScreen(
                                url: cubit.uploadedImageUrl,
                                uploading: state is ProductMainImageUploading,
                                onTap: () async {
                                  final image = await PickImageUtils()
                                      .pickImage(ImageSource.gallery);
                                  if (mounted && image != null) {
                                    cubit.uploadSelectedImage(image);
                                  }
                                },
                              )),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: MultiImagePickerAddProductScreen(
                                      uploading: state
                                          is ProductGalleryImageUploading)),
                            ]),
                          )),
                      const SizedBox(height: 14),
                      _EditorSection(
                          title: 'listing_info'.tr(),
                          child: Column(children: [
                            const ProductEditorFields(),
                            const SizedBox(height: 10),
                            AbsorbPointer(
                                absorbing: busy,
                                child: IsProductAvailable(cubit: cubit)),
                          ])),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EditorSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _EditorSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.color.mainColor,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: context.color.textColor!.withValues(alpha: .07)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ProductSectionTitleAddProductScreen(title: title),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}
