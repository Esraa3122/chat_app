import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductEditorFields extends StatelessWidget {
  const ProductEditorFields({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final type = _ProductField(
        label: 'type',
        hint: 'listing_type_hint',
        error: 'type_is_required',
        controller: cubit.subTitleController);
    final price = _ProductField(
        label: 'price',
        hint: '0.00',
        error: 'price_is_required',
        controller: cubit.priceController,
        price: true);
    return Column(children: [
      _ProductField(
          label: 'product_title',
          hint: 'enter_product_name',
          error: 'title_is_required',
          controller: cubit.titleController),
      const SizedBox(height: 18),
      LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(16) > 21) {
          return Column(children: [type, const SizedBox(height: 18), price]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 6, child: type),
          const SizedBox(width: 12),
          Expanded(flex: 5, child: price),
        ]);
      }),
      const SizedBox(height: 18),
      _ProductField(
          label: 'description',
          hint: 'listing_description_hint',
          error: 'description_is_required',
          controller: cubit.descriptionController,
          multiline: true),
    ]);
  }
}

class _ProductField extends StatelessWidget {
  final String label, hint, error;
  final TextEditingController controller;
  final bool multiline, price;
  const _ProductField(
      {required this.label,
      required this.hint,
      required this.error,
      required this.controller,
      this.multiline = false,
      this.price = false});

  @override
  Widget build(BuildContext context) {
    final color = context.color.textColor!;
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: color.withValues(alpha: .18)));
    return TextFormField(
      controller: controller,
      style: TextStyle(fontSize: 15, color: color),
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 6 : 1,
      keyboardType: price
          ? const TextInputType.numberWithOptions(decimal: true)
          : multiline
              ? TextInputType.multiline
              : TextInputType.text,
      textInputAction:
          multiline ? TextInputAction.newline : TextInputAction.next,
      validator: (value) => value == null || value.isEmpty ? error.tr() : null,
      decoration: InputDecoration(
        alignLabelWithHint: true,
        labelText: label.tr(),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle:
            TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w600),
        hintText: price ? hint : hint.tr(),
        hintMaxLines: multiline ? 3 : 1,
        hintStyle: TextStyle(color: context.scheme.onSurfaceVariant, fontSize: 14),
        errorMaxLines: 3,
        filled: true,
        fillColor: context.color.mainColor,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
            borderSide:
                const BorderSide(color: ColorsDark.blueLight2, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      ),
    );
  }
}
