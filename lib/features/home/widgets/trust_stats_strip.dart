import 'package:flutter/material.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';

class TrustStatsStrip extends StatelessWidget {
  const TrustStatsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor, width: 1),
        ),
        child: Row(
          children: [
            _buildStatItem(
              value: '5,200+',
              label: l10n.verifiedParts,
              sublabel: l10n.genuineBrands,
              color: AppColors.racingOrange,
              isDark: isDark,
            ),
            Container(width: 1, height: 36, color: theme.dividerColor),
            _buildStatItem(
              value: '45+',
              label: l10n.partnerGaragesStat,
              sublabel: l10n.cambodiaWide,
              color: AppColors.electricCyan,
              isDark: isDark,
            ),
            Container(width: 1, height: 36, color: theme.dividerColor),
            _buildStatItem(
              value: '100%',
              label: l10n.boltOnFit,
              sublabel: l10n.guaranteed,
              color: AppColors.emerald,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required String sublabel,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimary
                  : AppColors.textPrimaryLight,
            ),
          ),
          Text(
            sublabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: isDark ? AppColors.textMuted : AppColors.textMutedLight,
            ),
          ),
        ],
      ),
    );
  }
}
