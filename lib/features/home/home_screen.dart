import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/core/widgets/app_drawer.dart';
import 'package:motocar_custom_app/features/cart/providers/cart_provider.dart';
import 'package:motocar_custom_app/features/garage_fitment/providers/garage_fitment_provider.dart';
import 'package:motocar_custom_app/features/garage_fitment/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:motocar_custom_app/features/garages/providers/garages_provider.dart';
import 'package:motocar_custom_app/features/garages/widgets/garage_card.dart';
import 'package:motocar_custom_app/features/home/widgets/b2b_wholesale_banner.dart';
import 'package:motocar_custom_app/features/home/widgets/hero_vehicle_fitment_card.dart';
import 'package:motocar_custom_app/features/home/widgets/trust_stats_strip.dart';
import 'package:motocar_custom_app/features/home/widgets/tuning_category_strip.dart';
import 'package:motocar_custom_app/features/shop/providers/shop_provider.dart';
import 'package:motocar_custom_app/features/shop/widgets/product_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedVehicle = ref.watch(selectedVehicleProvider);
    final cartItemCount = ref.watch(cartItemCountProvider);
    final allProducts = ref.watch(allProductsProvider);
    final garages = ref.watch(partnerGaragesProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Top 4 rated products for the 2-column grid
    final topRatedProducts = allProducts.take(4).toList();

    return Scaffold(
      drawer: const AppDrawer(),
      // Compact Mobile AppBar
      appBar: AppBar(
        titleSpacing: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, size: 24),
            tooltip: 'Open Menu & Settings',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            // MOTOCAR [CUSTOM] Logo
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'MOTOCAR',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.electricCyan.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: AppColors.electricCyan.withValues(alpha: 0.6),
                      width: 0.8,
                    ),
                  ),
                  child: const Text(
                    'CUSTOM',
                    style: TextStyle(
                      fontSize: 8,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.electricCyan,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),

            // Green-dot Select Vehicle Pill
            Expanded(
              child: InkWell(
                onTap: () => VehiclePickerBottomSheet.show(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceElevated : AppColors.surfaceElevatedLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selectedVehicle != null
                          ? AppColors.emerald.withValues(alpha: 0.6)
                          : theme.dividerColor,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Glowing Emerald Green Dot
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald,
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          selectedVehicle != null
                              ? '${selectedVehicle.make} ${selectedVehicle.model}'
                              : 'Select Vehicle',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: selectedVehicle != null
                                ? (isDark ? AppColors.textPrimary : AppColors.textPrimaryLight)
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Search Icon
          IconButton(
            icon: const Icon(Icons.search, size: 22),
            tooltip: 'Search Parts',
            onPressed: () => context.go(AppRoutes.shop),
          ),
          // Cart Badge
          IconButton(
            icon: Badge(
              isLabelVisible: cartItemCount > 0,
              label: Text(
                '$cartItemCount',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 10),
              ),
              backgroundColor: AppColors.racingOrange,
              textColor: Colors.white,
              child: const Icon(Icons.shopping_cart_outlined, size: 22),
            ),
            tooltip: 'Cart',
            onPressed: () => context.go(AppRoutes.cart),
          ),
          const SizedBox(width: 4),
        ],
      ),
      // Rich CustomScrollView with Slivers
      body: CustomScrollView(
        slivers: [
          // 1. Full-bleed Hero + Vehicle Fitment Card (Segments, Make, Model, Year, Find CTA)
          const SliverToBoxAdapter(
            child: HeroVehicleFitmentCard(),
          ),

          // 2. 3-Column Trust Stats (5,200+, 45+, 100%)
          const SliverToBoxAdapter(
            child: TrustStatsStrip(),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 12),
          ),

          // 3. Horizontal Tuning Category Strip
          const SliverToBoxAdapter(
            child: TuningCategoryStrip(),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),

          // 4. Section Header: 2-Column Top-Rated Product Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Top-Rated Performance Parts',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      ref.read(selectedCategoryProvider.notifier).state = 'All';
                      context.go(AppRoutes.shop);
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.racingOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 12),
          ),

          // 2-Column Product Cards Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return ProductCard(product: topRatedProducts[index]);
                },
                childCount: topRatedProducts.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 28),
          ),

          // 5. Section Header: Partner Garage Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Certified Partner Garages',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  InkWell(
                    onTap: () => context.go(AppRoutes.garages),
                    child: const Text(
                      'All Garages',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.electricCyan,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 12),
          ),

          // Partner Garage Cards List
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final garage = garages[index];
                  return GarageCard(
                    garage: garage,
                    onBook: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Booking inquiry sent to ${garage.name}'),
                          backgroundColor: AppColors.surfaceElevated,
                        ),
                      );
                    },
                  );
                },
                childCount: garages.take(2).length,
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 12),
          ),

          // 6. B2B Wholesale Banner
          const SliverToBoxAdapter(
            child: B2bWholesaleBanner(),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 32),
          ),
        ],
      ),
    );
  }
}
