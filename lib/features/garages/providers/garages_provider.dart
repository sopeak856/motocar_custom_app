import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/partner_garage.dart';

final partnerGaragesProvider = Provider<List<PartnerGarage>>((ref) {
  return const [
    PartnerGarage(
      id: 'gar_1',
      name: 'Apex Precision Performance & Dyno',
      location: 'Toul Kork, Phnom Penh',
      rating: 4.9,
      reviewCount: 84,
      certifiedBrands: ['HKS', 'Brembo', 'KW Suspensions'],
      services: ['Dyno Tuning', 'Suspension Corner Balancing', 'Exhaust Install'],
      phone: '+855 12 345 678',
      imageUrl:
          'https://images.unsplash.com/photo-1517524008697-84bbe3c3fd98?auto=format&fit=crop&w=600&q=80',
    ),
    PartnerGarage(
      id: 'gar_2',
      name: 'Velocity Auto Works & Bodyshop',
      location: 'BKK1, Phnom Penh',
      rating: 4.8,
      reviewCount: 62,
      certifiedBrands: ['Voltex', 'RAYS', 'Advan'],
      services: ['Carbon Fiber Bodykit Fitting', 'Wheel Mounting & Alignment', 'PPF'],
      phone: '+855 98 765 432',
      imageUrl:
          'https://images.unsplash.com/photo-1625047509168-a7026f36de04?auto=format&fit=crop&w=600&q=80',
    ),
    PartnerGarage(
      id: 'gar_3',
      name: 'Turbocraft Pro Garage',
      location: 'Sen Sok, Phnom Penh',
      rating: 4.9,
      reviewCount: 95,
      certifiedBrands: ['Garrett', 'HKS', 'Motul'],
      services: ['ECU Remapping', 'Turbo Upgrades', 'Track Prep Inspection'],
      phone: '+855 15 222 333',
      imageUrl:
          'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=600&q=80',
    ),
  ];
});
