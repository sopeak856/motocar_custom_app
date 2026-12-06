import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shop_provider.dart';
import '../../garage_fitment/providers/garage_fitment_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';

class ShopFilterBottomSheet extends ConsumerWidget {
  const ShopFilterBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ShopFilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final selectedCat = ref.watch(selectedCategoryProvider);
    final selectedBrands = ref.watch(selectedBrandsProvider);
    final categoryCounts = ref.watch(categoryCountsProvider);
    final availableBrands = ref.watch(availableBrandsProvider);
    final brandCounts = ref.watch(brandCountsProvider);
    final fitmentOnly = ref.watch(fitmentOnlyFilterProvider);
    final activeVehicle = ref.watch(activeVehicleProvider);
    final filteredCount = ref.watch(filteredProductsProvider).length;

    final hasActiveFilters = selectedCat != 'All' ||
        selectedBrands.isNotEmpty ||
        (activeVehicle != null && fitmentOnly);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: theme.dividerColor, width: 1.5)),
      ),
      child: Column(
        children: [
          // Drag Handle & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.tune_rounded,
                            size: 22, color: AppColors.racingOrange),
                        const SizedBox(width: 8),
                        const Text(
                          'Filter Products',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (hasActiveFilters) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.racingOrange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Active',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.racingOrange,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            ref.read(selectedCategoryProvider.notifier).state =
                                'All';
                            ref.read(selectedBrandsProvider.notifier).state = {};
                            ref
                                .read(fitmentOnlyFilterProvider.notifier)
                                .state = false;
                          },
                          child: const Text(
                            'Reset All',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Scrollable filter content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // 1. Vehicle Fitment Guarantee Toggle
                if (activeVehicle != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: fitmentOnly
                          ? AppColors.emerald.withValues(alpha: 0.12)
                          : (isDark
                              ? AppColors.surfaceElevated
                              : AppColors.surfaceElevatedLight),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: fitmentOnly
                            ? AppColors.emerald.withValues(alpha: 0.5)
                            : theme.dividerColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified,
                            color: AppColors.emerald, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fitment Certified Only',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: fitmentOnly
                                      ? AppColors.emerald
                                      : (isDark
                                          ? AppColors.textPrimary
                                          : AppColors.textPrimaryLight),
                                ),
                              ),
                              Text(
                                '${activeVehicle.make} ${activeVehicle.model} (${activeVehicle.year})',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: fitmentOnly,
                          activeThumbColor: AppColors.emerald,
                          onChanged: (val) {
                            ref
                                .read(fitmentOnlyFilterProvider.notifier)
                                .state = val;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 2. Categories with Counts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      '${categoryCounts.length - 1} sections',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categoryCounts.entries.map((entry) {
                    final catName = entry.key;
                    final count = entry.value;
                    final isSelected = selectedCat == catName;

                    return ChoiceChip(
                      selected: isSelected,
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(catName),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : (isDark
                                      ? AppColors.surfaceElevated
                                      : AppColors.surfaceElevatedLight),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      selectedColor: AppColors.racingOrange,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? Colors.white : null,
                      ),
                      onSelected: (val) {
                        ref.read(selectedCategoryProvider.notifier).state =
                            val ? catName : 'All';
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // 3. Brand Checkboxes with counts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Performance Brands',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (selectedBrands.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          ref.read(selectedBrandsProvider.notifier).state = {};
                        },
                        child: const Text(
                          'Clear Brands',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricCyan,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceElevated
                        : AppColors.surfaceElevatedLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    children: availableBrands.map((brand) {
                      final isChecked = selectedBrands.contains(brand);
                      final count = brandCounts[brand] ?? 0;

                      return CheckboxListTile(
                        value: isChecked,
                        dense: true,
                        activeColor: AppColors.racingOrange,
                        checkboxShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        title: Text(
                          brand,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isChecked
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        secondary: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surface
                                : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        onChanged: (checked) {
                          final newSet = Set<String>.from(selectedBrands);
                          if (checked == true) {
                            newSet.add(brand);
                          } else {
                            newSet.remove(brand);
                          }
                          ref.read(selectedBrandsProvider.notifier).state =
                              newSet;
                        },
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),

          // Bottom Action Apply Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surface : AppColors.surfaceLight,
              border: Border(top: BorderSide(color: theme.dividerColor)),
            ),
            child: SafeArea(
              child: AppButton(
                label: 'Show $filteredCount Matching Parts',
                icon: Icons.check_circle_outline,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

