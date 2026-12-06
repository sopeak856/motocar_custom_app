import 'package:flutter/material.dart';
import '../models/garage_vehicle.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_badge.dart';

class VehicleCard extends StatelessWidget {
  final GarageVehicle vehicle;
  final VoidCallback onSetPrimary;
  final VoidCallback onDelete;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onSetPrimary,
    required this.onDelete,
  });

  IconData _getCategoryIcon(VehicleCategory category) {
    switch (category) {
      case VehicleCategory.motorcycle:
        return Icons.two_wheeler;
      case VehicleCategory.truck:
        return Icons.airport_shuttle;
      case VehicleCategory.car:
        return Icons.directions_car;
    }
  }

  String _getCategoryLabel(VehicleCategory category) {
    switch (category) {
      case VehicleCategory.motorcycle:
        return 'Motorcycle';
      case VehicleCategory.truck:
        return 'Truck / Off-Road';
      case VehicleCategory.car:
        return 'Performance Car';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: vehicle.isPrimary ? AppColors.racingOrange : AppColors.border,
          width: vehicle.isPrimary ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getCategoryIcon(vehicle.category),
                  size: 20,
                  color: vehicle.isPrimary
                      ? AppColors.racingOrange
                      : AppColors.electricCyan,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    vehicle.displayName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (vehicle.isPrimary)
                  AppBadge.fitmentCertified(text: 'Active Fitment')
                else
                  TextButton(
                    onPressed: onSetPrimary,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Set Active'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getCategoryLabel(vehicle.category),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.speed, size: 14, color: AppColors.electricCyan),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    vehicle.engine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            if (vehicle.licensePlate.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.pin, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    vehicle.licensePlate,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 18, color: AppColors.crimson),
                    onPressed: onDelete,
                    tooltip: 'Remove Vehicle',
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
