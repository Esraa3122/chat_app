import 'package:chat_app/features/products/presentation/screens/widgets/products/saved_product_card.dart';
import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/core/utils/app_images.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/product_card.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/section_header_products_screen.dart';
import 'package:chat_app/shared_widgets/custom_loading.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

enum ProductSection { market, favorites, mine }

class ProductGridProductsScreen extends StatelessWidget {
  final ProductSection section;
  final String currentUserId;
  const ProductGridProductsScreen(
      {super.key,
      required this.currentUserId,
      this.section = ProductSection.market});

  List<ProductEntity> _products(ProductCubit cubit) {
    switch (section) {
      case ProductSection.favorites:
        return cubit.allProducts
            .where((product) => product.favBy?.contains(currentUserId) ?? false)
            .toList();
      case ProductSection.mine:
        return cubit.allProducts
            .where((product) => product.userId == currentUserId)
            .toList();
      case ProductSection.market:
        return cubit.isSearching ? cubit.searchedProducts : cubit.allProducts;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
          18.w, 6, 18.w, 28 + MediaQuery.paddingOf(context).bottom),
      sliver: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          final cubit = context.read<ProductCubit>();
          if (state is ProductLoading) {
            return const SliverFillRemaining(
                hasScrollBody: false, child: Center(child: CustomLoading()));
          }
          if (state is ProductError) {
            return SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 40, color: ColorsLight.error),
                    const SizedBox(height: 12),
                    Text(state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.color.textColor)),
                    TextButton.icon(
                        onPressed: cubit.fetchProduct,
                        icon: const Icon(Icons.refresh),
                        label: Text('feed_retry'.tr())),
                  ]),
            );
          }
          final products = _products(cubit);
          void openDetails(ProductEntity product) {
            GoRouter.of(context).push(AppRoutes.productDetails,
                extra: {'product': product, 'cubit': cubit});
            cubit.resetDescription();
          }

          final emptyMessage = switch (section) {
            ProductSection.mine => 'no_products_added',
            ProductSection.favorites => 'no_favorite_products',
            ProductSection.market => cubit.isSearching
                ? 'market_empty'
                : 'there_are_no_products_currently',
          };
          return SliverMainAxisGroup(slivers: [
            if (section == ProductSection.market)
              SliverToBoxAdapter(
                  child: SectionHeaderProductsScreen(
                title: (cubit.isSearching ? 'market_results' : 'market_latest')
                    .tr(),
                count: products.length,
              )),
            if (products.isEmpty)
              SliverToBoxAdapter(
                child: Column(children: [
                  Lottie.asset(AppImages.nonDataFound, height: 155),
                  Text(emptyMessage.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: context.color.textColor,
                          fontSize: FontDetails.fontSizeM)),
                ]),
              )
            else if (section != ProductSection.market)
              SliverList.builder(
                itemCount: products.length,
                itemBuilder: (context, index) => SavedProductCard(
                  canEdit: section == ProductSection.mine,
                  product: products[index],
                  currentUserId: currentUserId,
                  onTap: () => openDetails(products[index]),
                ),
              )
            else
              SliverLayoutBuilder(builder: (context, constraints) {
                final width = constraints.crossAxisExtent;
                final columns =
                    width < 260 ? 1 : (width / 185).round().clamp(2, 8);
                final cardWidth = (width - 12 * (columns - 1)) / columns;
                final scaler = MediaQuery.textScalerOf(context);
                final textHeight =
                    scaler.scale(15) * 2.7 + scaler.scale(17) * 1.25;
                return SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    mainAxisExtent: cardWidth + textHeight + 22,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return GestureDetector(
                      onTap: () => openDetails(product),
                      child: ProductCard(
                          productEntity: product, currentUserId: currentUserId),
                    );
                  },
                );
              }),
          ]);
        },
      ),
    );
  }
}
