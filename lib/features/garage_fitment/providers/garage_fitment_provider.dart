import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/garage_vehicle.dart';

class GarageFitmentNotifier extends StateNotifier<List<GarageVehicle>> {
  GarageFitmentNotifier()
      : super([
          // Honda CB650R Neo Sports 2023 (Motorcycle)
          const GarageVehicle(
            id: 'veh_cb650r',
            make: 'Honda',
            model: 'CB650R Neo Sports',
            year: 2023,
            trim: 'Neo Sports Café',
            engine: '649cc Inline-4 DOHC (94 hp)',
            category: VehicleCategory.motorcycle,
            licensePlate: 'PHNOM PENH 1KZ-6500',
            isPrimary: true,
            imageUrl:
                'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=600&q=80',
          ),
          // Ford Ranger Raptor 3.0 V6 2024 (Off-road Truck)
          const GarageVehicle(
            id: 'veh_raptor',
            make: 'Ford',
            model: 'Ranger Raptor',
            year: 2024,
            trim: '3.0 V6 EcoBoost 4WD',
            engine: '3.0L Twin-Turbo EcoBoost V6 (392 hp)',
            category: VehicleCategory.truck,
            licensePlate: 'PHNOM PENH 2BG-9999',
            isPrimary: false,
            imageUrl:
                'https://images.unsplash.com/photo-1551830820-330a71b99659?auto=format&fit=crop&w=600&q=80',
          ),
          // Toyota Supra 3.0 Premium 2023 (Sports Coupe)
          const GarageVehicle(
            id: 'veh_supra',
            make: 'Toyota',
            model: 'Supra',
            year: 2023,
            trim: '3.0 Premium',
            engine: '3.0L B58 Turbo (382 hp)',
            category: VehicleCategory.car,
            licensePlate: 'PHNOM PENH 2BD-8888',
            isPrimary: false,
            imageUrl:
                'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=600&q=80',
          ),
        ]);

  void addVehicle(GarageVehicle vehicle) {
    if (vehicle.isPrimary) {
      state = [
        ...state.map((v) => v.copyWith(isPrimary: false)),
        vehicle,
      ];
    } else {
      state = [...state, vehicle];
    }
  }

  void removeVehicle(String id) {
    state = state.where((v) => v.id != id).toList();
  }

  void setPrimary(String id) {
    state = [
      for (final v in state) v.copyWith(isPrimary: v.id == id),
    ];
  }

  void selectVehicle(String id) {
    setPrimary(id);
  }
}

final garageVehiclesProvider =
    StateNotifierProvider<GarageFitmentNotifier, List<GarageVehicle>>((ref) {
  return GarageFitmentNotifier();
});

// Holds the currently selected active vehicle for fitment checks across the app
final selectedVehicleProvider = Provider<GarageVehicle?>((ref) {
  final vehicles = ref.watch(garageVehiclesProvider);
  if (vehicles.isEmpty) return null;
  return vehicles.firstWhere((v) => v.isPrimary, orElse: () => vehicles.first);
});

// Alias for seamless backward compatibility
final activeVehicleProvider = selectedVehicleProvider;
