import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/product_item.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';
import 'product_image.dart';
import 'wishlist_button.dart';

double productGridMainAxisExtent(BuildContext context) {
  final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);
  return 266 + (textScale - 1.0) * 60;
}

class ProductCard extends ConsumerWidget {
  final ProductItem product;
  final bool showDiscountBadge;
  final bool? isB2B;

  const ProductCard({
    super.key,
    required this.product,
    this.showDiscountBadge = false,
    this.isB2B,
  });

  int? get _discountPercent {
    final msrp = product.msrp;
    if (msrp == null || msrp <= product.price) return null;
    return (((msrp - product.price) / msrp) * 100).round();
  }

  void _addToCart(BuildContext context, WidgetRef ref, bool isB2B) {
    ref.read(cartProvider.notifier).addItem(product, isB2B);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Added ${product.title} to cart'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _buyNow(BuildContext context, WidgetRef ref, bool isB2B) {
    ref.read(cartProvider.notifier).addItem(product, isB2B);
    context.go(AppRoutes.cart);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchedIsB2B = ref.watch(isB2BProvider);
    final activeIsB2B = isB2B ?? watchedIsB2B;
    final displayPrice = activeIsB2B ? product.b2bPrice : product.price;
    final l10n = AppLocalizations.of(context);
    final buyNowLabel = l10n?.buyNow ?? 'Buy Now';
    final discount = showDiscountBadge ? _discountPercent : null;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.productDetailPath(product.slug ?? product.id),
          extra: product.toProduct(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final details = Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.brand.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.star, size: 12, color: AppColors.amber),
                      const SizedBox(width: 2),
                      Text(
                        '${product.rating}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  if (constraints.hasBoundedHeight)
                    const Spacer()
                  else
                    const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$${displayPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.racingOrange,
                        ),
                      ),
                      if (activeIsB2B)
                        Text(
                          'Retail: \$${product.price.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      IconButton(
                        tooltip: l10n?.addToCart ?? 'Add to Cart',
                        icon: const Icon(Icons.add_shopping_cart, size: 17),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.14,
                          ),
                          foregroundColor: AppColors.racingOrange,
                          minimumSize: const Size(34, 32),
                          maximumSize: const Size(34, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _addToCart(context, ref, activeIsB2B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 32),
                            maximumSize: const Size.fromHeight(32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _buyNow(context, ref, activeIsB2B),
                          child: Text(
                            buyNowLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 112,
                      width: double.infinity,
                      child: ProductImage(
                        imageUrl: product.imageUrl,
                        category: product.category,
                      ),
                    ),
                    if (discount != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.crimson,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '-$discount%',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: WishlistButton(
                        productId: product.id,
                        slug: product.slug ?? product.id,
                        overlay: true,
                      ),
                    ),
                    if (activeIsB2B)
                      Positioned(
                        top: 44,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.electricCyan,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'B2B TIER',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (constraints.hasBoundedHeight)
                  Expanded(child: details)
                else
                  details,
              ],
            );
          },
        ),
      ),
    );
  }
}
