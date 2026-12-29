import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchBarProductsScreen extends StatefulWidget {
  const SearchBarProductsScreen({super.key});

  @override
  State<SearchBarProductsScreen> createState() =>
      _SearchBarProductsScreenState();
}

class _SearchBarProductsScreenState extends State<SearchBarProductsScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: cubit.searchProducts,
        style: TextStyle(color: context.color.textColor),
        decoration: InputDecoration(
          filled: true,
          fillColor: context.color.chatBackgroundColor,
          hintText: 'market_search'.tr(),
          hintStyle:
              TextStyle(color: context.color.textColor!.withValues(alpha: .65)),
          prefixIcon:
              Icon(Icons.search_rounded, color: context.color.textColor),
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'help_clear'.tr(),
                icon: Icon(Icons.close_rounded, color: context.color.textColor),
                onPressed: () {
                  controller.clear();
                  cubit.searchProducts('');
                },
              );
            },
          ),
          border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(15)),
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: ColorsDark.blueLight2),
              borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}
