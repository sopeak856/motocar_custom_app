import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/home_models.dart';

final homeBannersProvider = Provider<List<HomeBanner>>((ref) {
  return const [
    HomeBanner(
      id: 'b1',
      title: 'HKS Hi-Power Spec-L II',
      subtitle: 'Ultralight Titanium Exhaust for GR Supra & GR86',
      tag: 'NEW RELEASE',
      imageUrl:
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
    ),
    HomeBanner(
      id: 'b2',
      title: 'RAYS Volk Racing TE37 SAGA',
      subtitle: 'Forged 1-Piece Monoblock Wheels in Diamond Dark Gunmetal',
      tag: 'TOP RATED',
      imageUrl:
          'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=800&q=80',
    ),
    HomeBanner(
      id: 'b3',
      title: 'Brembo GT-R 6-Piston Brake Kit',
      subtitle: 'High Thermal Capacity Racing Monobloc Calipers',
      tag: 'PERFORMANCE',
      imageUrl:
          'https://images.unsplash.com/photo-1600793575654-910699b5e4d4?auto=format&fit=crop&w=800&q=80',
    ),
  ];
});

final homeCategoriesProvider = Provider<List<CustomCategory>>((ref) {
  return const [
    CustomCategory(
      id: 'exhaust',
      name: 'Exhaust Systems',
      iconName: 'air',
      itemCount: 142,
    ),
    CustomCategory(
      id: 'suspension',
      name: 'Coilovers & Bags',
      iconName: 'tune',
      itemCount: 98,
    ),
    CustomCategory(
      id: 'wheels',
      name: 'Forged Wheels',
      iconName: 'trip_origin',
      itemCount: 260,
    ),
    CustomCategory(
      id: 'bodykit',
      name: 'Aero & Carbon',
      iconName: 'directions_car',
      itemCount: 84,
    ),
    CustomCategory(
      id: 'intake',
      name: 'Turbo & Intakes',
      iconName: 'speed',
      itemCount: 115,
    ),
    CustomCategory(
      id: 'brakes',
      name: 'Big Brake Kits',
      iconName: 'disc_full',
      itemCount: 65,
    ),
  ];
});
