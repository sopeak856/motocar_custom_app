import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/product_item.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/router/app_routes.dart';
import 'product_image.dart';
import 'wishlist_button.dart';

class ProductCard extends ConsumerWidget {
  final ProductItem product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isB2B = ref.watch(isB2BProvider);
    final displayPrice = isB2B ? product.b2bPrice : product.price;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.productDetailPath(product.slug ?? product.id),
          extra: product.toProduct(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: ProductImage(
                    imageUrl: product.imageUrl,
                    category: product.category,
                  ),
                ),
                // Emerald (#10B981) for Fitment Certified
                Positioned(
                  top: 8,
                  left: 8,
                  child: product.fitmentType == FitmentBadgeType.guaranteed
                      ? AppBadge.fitmentCertified()
                      : AppBadge.universal(),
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
                // Electric Cyan (#06B6D4) for CUSTOM/AUTO or B2B badges
                if (isB2B)
                  Positioned(
                    top: 48,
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
                  )
                else
                  // Crimson (#EF4444) for discount pills
                  Positioned(
                    top: 48,
                    right: 8,
                    child: AppBadge.discount(text: '-15% OFF'),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        product.brand.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      // Amber (#F59E0B) for star ratings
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
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Racing Orange (#F97316) for primary prices
                          Text(
                            '\$${displayPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.racingOrange,
                            ),
                          ),
                          if (isB2B)
                            Text(
                              'Retail: \$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 10,
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      // Racing Orange (#F97316) CTA button
                      IconButton(
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.15,
                          ),
                          foregroundColor: AppColors.racingOrange,
                          minimumSize: const Size(32, 32),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          ref
                              .read(cartProvider.notifier)
                              .addItem(product, ref.read(isB2BProvider));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Added ${product.title} to cart'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
