import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';

class B2bWholesaleBanner extends ConsumerWidget {
  const B2bWholesaleBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final isB2B = ref.watch(isWholesaleB2BProvider);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isB2B
                ? colorScheme.secondary.withValues(alpha: 0.55)
                : theme.dividerColor,
            width: isB2B ? 1.25 : 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppColors.surface, AppColors.surfaceElevated]
                : [colorScheme.surface, colorScheme.surfaceContainerLow],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: colorScheme.secondary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    l10n.b2bWholesaleWorkshops,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: colorScheme.secondary,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.verified_outlined,
                  size: 18,
                  color: colorScheme.secondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.garageOwnerQuestion,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.textPrimary
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.b2bDescription,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.textSecondary
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 14),
            _buildBenefitRow(context, l10n.wholesaleDiscount),
            const SizedBox(height: 6),
            _buildBenefitRow(context, l10n.consolidatedFreight),
            const SizedBox(height: 6),
            _buildBenefitRow(context, l10n.dedicatedSupport),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                icon: Icon(
                  isB2B ? Icons.check_circle : Icons.business_center,
                  size: 18,
                  color: colorScheme.onPrimary,
                ),
                label: Text(
                  isB2B ? l10n.b2bWholesaleActive : l10n.switchToWholesale,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimary,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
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
                            ? l10n.b2bActivatedMessage
                            : l10n.retailModeMessage,
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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

  Widget _buildBenefitRow(BuildContext context, String text) {
    return Row(
      children: [
        Icon(
          Icons.check,
          size: 14,
          color: Theme.of(context).colorScheme.primary,
        ),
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
