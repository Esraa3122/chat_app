import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/add_product/app_bar_add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/product_grid_products_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FavoriteProductsScreen extends StatelessWidget {
  const FavoriteProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: context.color.mainColor,
      appBar: appBarAddProductScreen(context, "my_favorites".tr()),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          ProductGridProductsScreen(
            currentUserId: currentUserId,
            section: ProductSection.favorites,
          ),
        ],
      ),
    );
  }
}
