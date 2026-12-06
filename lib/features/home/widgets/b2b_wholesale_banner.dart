import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';

class B2bWholesaleBanner extends ConsumerWidget {
  const B2bWholesaleBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isB2B = ref.watch(isWholesaleB2BProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isB2B ? AppColors.electricCyan : theme.dividerColor,
            width: isB2B ? 1.5 : 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.surface,
                    AppColors.surfaceElevated,
                  ]
                : [
                    Colors.white,
                    AppColors.surfaceElevatedLight,
                  ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.electricCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.electricCyan.withValues(alpha: 0.6)),
                  ),
                  child: const Text(
                    'B2B WHOLESALE & WORKSHOPS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.electricCyan,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.verified_outlined, size: 18, color: AppColors.electricCyan),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Are You a Garage Owner, Tuner, or Dealer?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Gain access to tier pricing, fast customs clearance from Japan/Germany, and direct parts allocation.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 14),
            _buildBenefitRow('Up to 25% wholesale discount off retail MSRP'),
            const SizedBox(height: 6),
            _buildBenefitRow('Consolidated air & sea freight to Phnom Penh'),
            const SizedBox(height: 6),
            _buildBenefitRow('Dedicated technical support & fitment guarantees'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                icon: Icon(
                  isB2B ? Icons.check_circle : Icons.business_center,
                  size: 18,
                  color: isB2B ? Colors.white : Colors.black,
                ),
                label: Text(
                  isB2B ? 'B2B Wholesale Active' : 'Switch to B2B Wholesale Mode',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isB2B ? Colors.white : Colors.black,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isB2B ? AppColors.emerald : AppColors.electricCyan,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  ref.read(accountModeProvider.notifier).toggle();
                  final newMode = ref.read(accountModeProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        newMode == AccountMode.wholesaleB2B
                            ? 'B2B Wholesale Mode Activated! Trade prices now visible.'
                            : 'Switched back to B2C Retail Mode.',
                      ),
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitRow(String text) {
    return Row(
      children: [
        const Icon(Icons.check, size: 14, color: AppColors.emerald),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
