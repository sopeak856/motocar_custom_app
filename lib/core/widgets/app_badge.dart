import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum FitmentBadgeType {
  guaranteed,
  fitmentCertified,
  inStock,
  customAuto,
  discount,
  universal,
  modificationRequired,
  rating,
}

class AppBadge extends StatelessWidget {
  final String text;
  final FitmentBadgeType type;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.text,
    this.type = FitmentBadgeType.fitmentCertified,
    this.icon,
  });

  // Emerald (#10B981) for Fitment Certified / In Stock
  factory AppBadge.fitmentCertified({String text = 'Fitment Certified'}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.fitmentCertified,
      icon: Icons.verified,
    );
  }

  factory AppBadge.guaranteed({String text = 'Guaranteed Fit'}) {
    return AppBadge.fitmentCertified(text: text);
  }

  factory AppBadge.inStock({String text = 'In Stock'}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.inStock,
      icon: Icons.check_circle_outline,
    );
  }

  // Electric Cyan (#06B6D4) for CUSTOM/AUTO badges
  factory AppBadge.customAuto({String text = 'CUSTOM AUTO'}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.customAuto,
      icon: Icons.speed,
    );
  }

  // Crimson (#EF4444) for discount pills
  factory AppBadge.discount({required String text}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.discount,
      icon: Icons.local_offer,
    );
  }

  factory AppBadge.universal({String text = 'Universal Fit'}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.universal,
      icon: Icons.all_inclusive,
    );
  }

  factory AppBadge.warning({String text = 'Mod Required'}) {
    return AppBadge(
      text: text,
      type: FitmentBadgeType.modificationRequired,
      icon: Icons.build_circle_outlined,
    );
  }

  // Amber (#F59E0B) for star ratings
  factory AppBadge.rating({required String rating}) {
    return AppBadge(
      text: rating,
      type: FitmentBadgeType.rating,
      icon: Icons.star,
    );
  }

  Color get _color {
    switch (type) {
      case FitmentBadgeType.guaranteed:
      case FitmentBadgeType.fitmentCertified:
      case FitmentBadgeType.inStock:
        return AppColors.emerald;
      case FitmentBadgeType.customAuto:
        return AppColors.electricCyan;
      case FitmentBadgeType.discount:
        return AppColors.crimson;
      case FitmentBadgeType.universal:
        return AppColors.electricCyan;
      case FitmentBadgeType.modificationRequired:
      case FitmentBadgeType.rating:
        return AppColors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
