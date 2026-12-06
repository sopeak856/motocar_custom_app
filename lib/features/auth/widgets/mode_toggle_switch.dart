import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/account_mode_provider.dart';
import '../../../core/theme/app_colors.dart';

class ModeToggleSwitch extends ConsumerWidget {
  const ModeToggleSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(accountModeProvider);
    final isB2B = mode == AccountMode.wholesaleB2B;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildOption(
            context: context,
            label: 'B2C Retail',
            isSelected: !isB2B,
            icon: Icons.person_outline,
            onTap: () {
              ref
                  .read(accountModeProvider.notifier)
                  .setMode(AccountMode.retailB2C);
            },
          ),
          const SizedBox(width: 4),
          _buildOption(
            context: context,
            label: 'B2B Garage',
            isSelected: isB2B,
            icon: Icons.business_center_outlined,
            onTap: () {
              ref
                  .read(accountModeProvider.notifier)
                  .setMode(AccountMode.wholesaleB2B);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.racingOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
