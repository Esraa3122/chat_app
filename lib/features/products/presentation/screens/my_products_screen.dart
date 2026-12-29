import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/add_product_button.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/app_bar_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/product_grid_products_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MyProductsScreen extends StatelessWidget {
  const MyProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: context.color.mainColor,
      appBar: appBarAddProductScreen(context, "my_products".tr()),
      bottomNavigationBar: AddProductButton(
        title: 'add_product'.tr(),
        onPressed: () => GoRouter.of(context).push(AppRoutes.addProduct),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          ProductGridProductsScreen(
            currentUserId: currentUserId,
            section: ProductSection.mine,
          ),
        ],
      ),
    );
  }
}
