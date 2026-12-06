import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/core/widgets/app_button.dart';
import 'package:motocar_custom_app/features/garage_fitment/models/garage_vehicle.dart';
import 'package:motocar_custom_app/features/garage_fitment/providers/garage_fitment_provider.dart';
import 'package:motocar_custom_app/features/garage_fitment/widgets/vehicle_card.dart';

class GarageFitmentScreen extends ConsumerWidget {
  const GarageFitmentScreen({super.key});

  void _showAddVehicleModal(BuildContext context, WidgetRef ref) {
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
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
                decoration: const InputDecoration(labelText: 'Make (e.g. Toyota)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: modelController,
                decoration: const InputDecoration(labelText: 'Model (e.g. GR86)'),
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
                decoration: const InputDecoration(labelText: 'Trim (e.g. Premium)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: engineController,
                decoration: const InputDecoration(labelText: 'Engine (e.g. 2.4L Boxer)'),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save Vehicle',
                onPressed: () {
                  if (makeController.text.isNotEmpty &&
                      modelController.text.isNotEmpty) {
                    ref.read(garageVehiclesProvider.notifier).addVehicle(
                          GarageVehicle(
                            id: 'veh_${DateTime.now().millisecondsSinceEpoch}',
                            make: makeController.text,
                            model: modelController.text,
                            year: int.tryParse(yearController.text) ?? 2024,
                            trim: trimController.text.isEmpty
                                ? 'Base'
                                : trimController.text,
                            engine: engineController.text.isEmpty
                                ? 'Stock'
                                : engineController.text,
                            isPrimary: true,
                          ),
                        );
                    Navigator.pop(context);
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Garage & Fitment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddVehicleModal(context, ref),
            tooltip: 'Add Vehicle',
          ),
        ],
      ),
      body: vehicles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.garage_outlined,
                      size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  const Text(
                    'No vehicles in your garage yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your car to guarantee part fitment across the shop.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: AppButton(
                      label: 'Add My Car',
                      icon: Icons.add,
                      onPressed: () => _showAddVehicleModal(context, ref),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                return VehicleCard(
                  vehicle: vehicle,
                  onSetPrimary: () {
                    ref
                        .read(garageVehiclesProvider.notifier)
                        .setPrimary(vehicle.id);
                  },
                  onDelete: () {
                    ref
                        .read(garageVehiclesProvider.notifier)
                        .removeVehicle(vehicle.id);
                  },
                );
              },
            ),
    );
  }
}
