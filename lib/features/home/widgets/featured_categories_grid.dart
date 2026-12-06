import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/home_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';

class FeaturedCategoriesGrid extends StatelessWidget {
  final List<CustomCategory> categories;

  const FeaturedCategoriesGrid({super.key, required this.categories});

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'air':
        return Icons.air;
      case 'tune':
        return Icons.tune;
      case 'trip_origin':
        return Icons.trip_origin;
      case 'directions_car':
        return Icons.directions_car;
      case 'speed':
        return Icons.speed;
      case 'disc_full':
        return Icons.album_outlined;
      default:
        return Icons.settings_suggest;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return InkWell(
          onTap: () => context.go(AppRoutes.shop),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.surfaceElevated,
                  child: Icon(
                    _getCategoryIcon(cat.iconName),
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cat.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${cat.itemCount} items',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
