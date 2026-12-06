import 'package:flutter/material.dart';
import '../models/track_order.dart';
import '../../../core/theme/app_colors.dart';

class TrackingStepTile extends StatelessWidget {
  final TrackingStep step;
  final bool isLast;

  const TrackingStepTile({
    super.key,
    required this.step,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Racing Orange (#F97316) for current step, Emerald (#10B981) for completed
    final activeColor = step.isCurrent
        ? AppColors.racingOrange
        : (step.isCompleted ? AppColors.emerald : theme.dividerColor);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.isCompleted
                      ? AppColors.emerald
                      : (step.isCurrent
                          ? AppColors.racingOrange.withValues(alpha: 0.15)
                          : (isDark
                              ? AppColors.surfaceElevated
                              : AppColors.surfaceElevatedLight)),
                  border: Border.all(color: activeColor, width: 2),
                ),
                child: step.isCompleted
                    ? const Icon(Icons.check, size: 12, color: Colors.white)
                    : (step.isCurrent
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.racingOrange,
                              ),
                            ),
                          )
                        : null),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: step.isCompleted
                        ? AppColors.emerald
                        : theme.dividerColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        step.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: step.isCurrent
                              ? AppColors.racingOrange
                              : (step.isCompleted
                                  ? (isDark
                                      ? AppColors.textPrimary
                                      : AppColors.textPrimaryLight)
                                  : (isDark
                                      ? AppColors.textMuted
                                      : AppColors.textMutedLight)),
                        ),
                      ),
                      Text(
                        step.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textMuted
                              : AppColors.textMutedLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
