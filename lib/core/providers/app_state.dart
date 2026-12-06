import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AccountMode { retailB2C, wholesaleB2B }

class GarageVehicle {
  final String id;
  final String name;
  final String type; // 'Motorcycle' or 'Car / 4x4'

  const GarageVehicle({
    required this.id,
    required this.name,
    required this.type,
  });
}

class CartItem {
  final String slug;
  final String title;
  final double unitPrice;
  final int quantity;
  final bool includePhnomPenhInstall; // +$25 add-on

  const CartItem({
    required this.slug,
    required this.title,
    required this.unitPrice,
    this.quantity = 1,
    this.includePhnomPenhInstall = false,
  });

  double get lineTotal =>
      (unitPrice * quantity) + (includePhnomPenhInstall ? 25.0 : 0.0);
}

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
final localeProvider = StateProvider<Locale>((ref) => const Locale('km'));
final accountModeProvider = StateProvider<AccountMode>(
  (ref) => AccountMode.retailB2C,
);
final isLoggedInProvider = StateProvider<bool>((ref) => false);

final savedVehiclesProvider = StateProvider<List<GarageVehicle>>(
  (ref) => const [
    GarageVehicle(
      id: 'v1',
      name: 'Honda CB650R Neo Sports 2023',
      type: 'Motorcycle',
    ),
    GarageVehicle(
      id: 'v2',
      name: 'Ford Ranger Raptor 3.0 V6 2024',
      type: 'Car / 4x4',
    ),
    GarageVehicle(
      id: 'v3',
      name: 'Yamaha YZF-R7 Track Spec 2022',
      type: 'Motorcycle',
    ),
  ],
);

final selectedVehicleProvider = StateProvider<GarageVehicle?>((ref) => null);
final cartProvider = StateProvider<List<CartItem>>((ref) => const []);

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0.0, (sum, item) => sum + item.lineTotal);
});
