import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/features/shop/providers/shop_provider.dart';

class TuningCategoryData {
  final String id;
  final String name;
  final String brandHighlight;
  final IconData icon;

  const TuningCategoryData({
    required this.id,
    required this.name,
    required this.brandHighlight,
    required this.icon,
  });
}

class TuningCategoryStrip extends ConsumerWidget {
  const TuningCategoryStrip({super.key});

  static const List<TuningCategoryData> categories = [
    TuningCategoryData(
      id: 'Exhaust Systems',
      name: 'Exhaust Systems',
      brandHighlight: 'HKS • Akrapovič',
      icon: Icons.air,
    ),
    TuningCategoryData(
      id: 'Forged Wheels',
      name: 'Forged Wheels',
      brandHighlight: 'RAYS • Method',
      icon: Icons.trip_origin,
    ),
    TuningCategoryData(
      id: 'Coilovers & Bags',
      name: 'Coilovers & Bags',
      brandHighlight: 'Öhlins • KW • FOX',
      icon: Icons.tune,
    ),
    TuningCategoryData(
      id: 'Big Brake Kits',
      name: 'Big Brake Kits',
      brandHighlight: 'Brembo • AP Racing',
      icon: Icons.album_outlined,
    ),
    TuningCategoryData(
      id: 'Aero & Carbon',
      name: 'Aero & Carbon',
      brandHighlight: 'Voltex • Seibon',
      icon: Icons.speed,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.shopTuningCategory,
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
                child: Text(
                  l10n.viewAll,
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
        const SizedBox(height: 12),
        SizedBox(
          height: 94,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final categoryName = switch (cat.id) {
                'Exhaust Systems' => l10n.exhaustSystems,
                'Forged Wheels' => l10n.forgedWheels,
                'Coilovers & Bags' => l10n.coiloversAndBags,
                'Big Brake Kits' => l10n.bigBrakeKits,
                'Aero & Carbon' => l10n.aeroAndCarbon,
                _ => cat.name,
              };

              return InkWell(
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).state = cat.id;
                  context.go(AppRoutes.shop);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surface : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            cat.icon,
                            color: AppColors.electricCyan,
                            size: 22,
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimary
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        cat.brandHighlight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
