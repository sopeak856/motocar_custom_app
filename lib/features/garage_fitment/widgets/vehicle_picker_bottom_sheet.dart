import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/core/widgets/app_button.dart';
import 'package:motocar_custom_app/features/garage_fitment/models/garage_vehicle.dart';
import 'package:motocar_custom_app/features/garage_fitment/providers/garage_fitment_provider.dart';

class VehiclePickerBottomSheet extends ConsumerWidget {
  const VehiclePickerBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VehiclePickerBottomSheet(),
    );
  }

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

  void _showAddVehicleDialog(BuildContext context, WidgetRef ref) {
    Navigator.pop(context); // Close picker
    final makeController = TextEditingController();
    final modelController = TextEditingController();
    final yearController = TextEditingController(text: '2024');
    final trimController = TextEditingController();
    final engineController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Vehicle to Garage',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: makeController,
                decoration: const InputDecoration(labelText: 'Make (e.g. Honda, Ford, Toyota)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: modelController,
                decoration: const InputDecoration(labelText: 'Model (e.g. CB650R, Raptor, Supra)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Year (e.g. 2024)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: trimController,
                decoration: const InputDecoration(labelText: 'Trim (e.g. Neo Sports, V6 4WD)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: engineController,
                decoration: const InputDecoration(labelText: 'Engine (e.g. 649cc Inline-4, 3.0L V6)'),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save & Select Vehicle',
                onPressed: () {
                  if (makeController.text.isNotEmpty && modelController.text.isNotEmpty) {
                    final isMoto = makeController.text.toLowerCase().contains('honda') &&
                        modelController.text.toLowerCase().contains('cb');
                    final isTruck = modelController.text.toLowerCase().contains('raptor') ||
                        makeController.text.toLowerCase().contains('ford');

                    ref.read(garageVehiclesProvider.notifier).addVehicle(
                          GarageVehicle(
                            id: 'veh_${DateTime.now().millisecondsSinceEpoch}',
                            make: makeController.text,
                            model: modelController.text,
                            year: int.tryParse(yearController.text) ?? 2024,
                            trim: trimController.text.isEmpty ? 'Base' : trimController.text,
                            engine: engineController.text.isEmpty ? 'Stock' : engineController.text,
                            category: isMoto
                                ? VehicleCategory.motorcycle
                                : (isTruck ? VehicleCategory.truck : VehicleCategory.car),
                            isPrimary: true,
                          ),
                        );
                    Navigator.pop(ctx);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(garageVehiclesProvider);
    final selectedVehicle = ref.watch(selectedVehicleProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: theme.dividerColor, width: 1.5)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag pill handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Select Vehicle for Fitment',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.pop(context),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Parts throughout the shop are filtered for 100% bolt-on compatibility.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),

          // Saved Vehicles List
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: vehicles.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                final isSelected = selectedVehicle?.id == vehicle.id;

                return InkWell(
                  onTap: () {
                    ref.read(garageVehiclesProvider.notifier).selectVehicle(vehicle.id);
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.emerald.withValues(alpha: 0.1)
                          : (isDark ? AppColors.surfaceElevated : AppColors.surfaceElevatedLight),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.emerald : theme.dividerColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getCategoryIcon(vehicle.category),
                          color: isSelected ? AppColors.emerald : AppColors.electricCyan,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vehicle.displayName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                vehicle.engine,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.textSecondary
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.emerald,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.check, size: 12, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  'ACTIVE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          // Actions: Add New Vehicle & Manage Garage
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Vehicle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
                  ),
                  onPressed: () => _showAddVehicleDialog(context, ref),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.garage, size: 18),
                  label: const Text('Manage Garage'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.racingOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.garageFitment);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
