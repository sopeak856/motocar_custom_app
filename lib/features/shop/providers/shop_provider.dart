import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_item.dart';
import '../../garage_fitment/providers/garage_fitment_provider.dart';
import '../../../core/widgets/app_badge.dart';

enum SortOption {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  highestRated('Highest Rated'),
  brandAZ('Brand: A-Z');

  final String label;
  const SortOption(this.label);
}

final allProductsProvider = Provider<List<ProductItem>>((ref) {
  return const [
    // Motorcycle: Honda CB650R
    ProductItem(
      id: 'prod_akrapovic_cb650r',
      title: 'Akrapovic Racing Line Titanium Full Exhaust System',
      brand: 'Akrapovic',
      category: 'Exhaust Systems',
      price: 1350.00,
      b2bPrice: 1080.00,
      msrp: 1599.00,
      rating: 5.0,
      reviewCount: 42,
      imageUrl:
          'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: ['Honda CB650R Neo Sports', 'CB650R', 'CBR650R'],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'The Racing Line represents a full step in the exhaust system tuning process and offers a great balance between price and optimum performance. Racing performance exhaust systems are designed for riders that demand maximum performance from their motorcycle.',
      engineeringNotes:
          'Constructed from high-grade proprietary titanium outer sleeve with a carbon-fiber end cap. Features hydroformed header tubes for optimized pulse scavenging. Weight reduction of 4.6 kg (-49.5%) compared to the stock exhaust. Dyno tested +4.1 HP at 11,200 RPM and +2.8 Nm at 8,600 RPM without ECU remapping required.',
      freightNotes:
          'Direct express air freight from Akrapovic central warehouse in Ivančna Gorica, Slovenia. Customs clearance and import duties pre-paid. Includes complete bolt-on bracket kit, lambda sensor ports, springs, and installation manual. Delivered to your certified partner garage within 3-5 business days.',
    ),
    ProductItem(
      id: 'prod_ohlins_cb650r',
      title: 'Öhlins STX 46 Rear Shock & NIX 22 Fork Cartridge',
      brand: 'Öhlins',
      category: 'Coilovers & Bags',
      price: 1190.00,
      b2bPrice: 950.00,
      msrp: 1390.00,
      rating: 4.9,
      reviewCount: 27,
      imageUrl:
          'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: ['Honda CB650R Neo Sports', 'CB650R'],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'Developed directly from World Supersport racing, the Öhlins STX 46 Street Monotube rear shock absorber and NIX 22 front fork kit transform the Honda CB650R chassis into a razor-sharp track and canyon carver.',
      engineeringNotes:
          '46mm high-pressure nitrogen gas monotube damper with internal dividing piston. Full external adjustment for rebound damping, compression damping, and spring preload. CNC-machined 7075-T6 aluminum body with low-friction hard anodized finish.',
      freightNotes:
          'Dispatched from Öhlins Racing AB in Upplands Väsby, Sweden via DHL Express. Includes custom spring rate pre-configured to rider weight. Arrives certified at partner garage ready for installation.',
    ),

    // Truck: Ford Ranger Raptor
    ProductItem(
      id: 'prod_fox_raptor',
      title: 'FOX 2.5 Factory Race Series Live Valve Shocks',
      brand: 'FOX Factory',
      category: 'Coilovers & Bags',
      price: 3450.00,
      b2bPrice: 2890.00,
      msrp: 3950.00,
      rating: 5.0,
      reviewCount: 31,
      imageUrl:
          'https://images.unsplash.com/photo-1551830820-330a71b99659?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1551830820-330a71b99659?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: ['Ford Ranger Raptor', 'Ranger Raptor 3.0 V6'],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'The ultimate off-road racing suspension for the Ford Ranger Raptor 3.0 V6. Electronic active Live Valve dampening continuously adjusts rebound and compression up to 500 times per second.',
      engineeringNotes:
          '2.5-inch seamless extruded aluminum bodies with Kashima coat for extreme wear resistance and friction reduction. External finned remote reservoirs double fluid capacity for extreme desert heat dissipation.',
      freightNotes:
          'Heavy-duty crate shipped via priority air-freight with shock calibration certificate. Pre-fitted with electronic solenoids that plug directly into the factory Raptor terrain management harness.',
    ),
    ProductItem(
      id: 'prod_method_wheels_raptor',
      title: 'Method 701 Trail Series Matte Black Wheels 17x8.5',
      brand: 'Method Race Wheels',
      category: 'Forged Wheels',
      price: 1680.00,
      b2bPrice: 1390.00,
      msrp: 1950.00,
      rating: 4.8,
      reviewCount: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1551830820-330a71b99659?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: [
        'Ford Ranger Raptor',
        'Ranger Raptor 3.0 V6',
        'F-150'
      ],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'Patent-pending Bead Grip technology allows deflation of tires down to 10-12 PSI without the legal restrictions or heavy maintenance of traditional beadlock wheels.',
      engineeringNotes:
          'Solid A356 aluminum with T6 heat treatment. Integrated Bead Grip grooves engage tire bead for maximum retention. 2,650 lbs heavy load rating per wheel with hub-centric fitment.',
      freightNotes:
          'Set of 4 wheels packed in reinforced rim shipping boxes. Includes matte black center caps and black spline lug nut kit. Partner garage mount and high-speed road-force balance available.',
    ),

    // Sports Car: Toyota Supra & FL5
    ProductItem(
      id: 'prod_1',
      title: 'HKS Super Turbo Muffler Dual Exhaust System',
      brand: 'HKS Japan',
      category: 'Exhaust Systems',
      price: 1850.00,
      b2bPrice: 1480.00,
      msrp: 2150.00,
      rating: 4.9,
      reviewCount: 38,
      imageUrl:
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: ['Toyota Supra', 'BMW Z4 M40i'],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'Engineered in Fuji, Japan specifically for the B58 3.0L Turbo engine. Combines low back-pressure performance with an intoxicating, drone-free straight-six soundtrack.',
      engineeringNotes:
          'SUS304 premium stainless steel with dual 110mm burnt titanium tips. Features HKS slotted inner silencer slits that cancel harsh cabin frequencies while maximizing turbo spool responsiveness.',
      freightNotes:
          'Direct air cargo from Tokyo Narita hub. Includes factory active valve motor adapter brackets to retain Sport and Comfort driving modes without triggering check engine lights.',
    ),
    ProductItem(
      id: 'prod_2',
      title: 'RAYS Volk Racing TE37 Ultra 19x9.5 +28',
      brand: 'RAYS',
      category: 'Forged Wheels',
      price: 3600.00,
      b2bPrice: 2950.00,
      msrp: 4100.00,
      rating: 5.0,
      reviewCount: 52,
      imageUrl:
          'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: [
        'Toyota Supra',
        'Honda Civic Type R',
        'Nissan GT-R'
      ],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'The benchmark of motorsport forged wheels. One-piece mold-form forged aluminum provides unmatched structural rigidity with class-leading unsprung weight reduction.',
      engineeringNotes:
          'Manufactured with RAYS proprietary 10,000-ton hydraulic press in Osaka. Knurled bead seat barrel minimizes tire slip under hard acceleration and braking. JWL+R Spec 2 certified.',
      freightNotes:
          'Set of 4 genuine RAYS wheels in original Japanese export boxes with authentic holographic certificates of authenticity, valve stems, and warranty documentation.',
    ),
    ProductItem(
      id: 'prod_4',
      title: 'Brembo GT Big Brake System 6-Pot 380mm',
      brand: 'Brembo',
      category: 'Big Brake Kits',
      price: 4200.00,
      b2bPrice: 3500.00,
      msrp: 4850.00,
      rating: 4.9,
      reviewCount: 16,
      imageUrl:
          'https://images.unsplash.com/photo-1600793575654-910699b5e4d4?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1600793575654-910699b5e4d4?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: ['Toyota Supra', 'BMW M3', 'BMW M4'],
      fitmentType: FitmentBadgeType.guaranteed,
      description:
          'World Championship motorsport stopping power for road and track. 6-piston monobloc calipers paired with floating 2-piece slotted curved vane rotors eliminate brake fade.',
      engineeringNotes:
          'Cast aluminum monobloc caliper with differential piston diameters (28/32/38mm). Rotors cast from high-carbon alloy with 48 directional ventilation vanes. Stainless steel braided brake lines.',
      freightNotes:
          'Shipped in protective wooden casing from Brembo Italy via air cargo. Includes Brembo High Performance FM1000 brake pads, CNC caliper brackets, and dot 5.1 fluid.',
    ),
    ProductItem(
      id: 'prod_5',
      title: 'Aerodynamics Dry Carbon Fiber Rear Wing',
      brand: 'Voltex',
      category: 'Aero & Carbon',
      price: 1650.00,
      b2bPrice: 1350.00,
      msrp: 1980.00,
      rating: 4.7,
      reviewCount: 22,
      imageUrl:
          'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
      images: [
        'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
      ],
      compatibleVehicles: [],
      fitmentType: FitmentBadgeType.universal,
      description:
          'Wind-tunnel proven GT wing produces 180 kg of usable rear downforce at 160 km/h with minimal aerodynamic drag penalty for high-speed circuit stability.',
      engineeringNotes:
          'Autoclave cured pre-preg 3K dry carbon fiber with UV protective clearcoat. Lightweight 6061-T6 aluminum uprights with 5 angle-of-attack adjustment points (0° to 15°).',
      freightNotes:
          'Reinforced foam contoured packaging. Includes carbon reinforcement trunk mounting plates and stainless steel security hardware.',
    ),
  ];
});

final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedBrandsProvider = StateProvider<Set<String>>((ref) => {});
final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.featured);
final fitmentOnlyFilterProvider = StateProvider<bool>((ref) => true);

// Available Brands list
final availableBrandsProvider = Provider<List<String>>((ref) {
  final products = ref.watch(allProductsProvider);
  final brands = products.map((p) => p.brand).toSet().toList();
  brands.sort();
  return brands;
});

// Category counts provider
final categoryCountsProvider = Provider<Map<String, int>>((ref) {
  final products = ref.watch(allProductsProvider);
  final counts = <String, int>{'All': products.length};
  for (final p in products) {
    counts[p.category] = (counts[p.category] ?? 0) + 1;
  }
  return counts;
});

// Brand counts provider
final brandCountsProvider = Provider<Map<String, int>>((ref) {
  final products = ref.watch(allProductsProvider);
  final counts = <String, int>{};
  for (final p in products) {
    counts[p.brand] = (counts[p.brand] ?? 0) + 1;
  }
  return counts;
});

final filteredProductsProvider = Provider<List<ProductItem>>((ref) {
  final all = ref.watch(allProductsProvider);
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final selectedBrands = ref.watch(selectedBrandsProvider);
  final sortOption = ref.watch(sortOptionProvider);
  final fitmentOnly = ref.watch(fitmentOnlyFilterProvider);
  final selectedVehicle = ref.watch(selectedVehicleProvider);

  final filtered = all.where((product) {
    // Category match
    if (category != 'All' && product.category != category) {
      return false;
    }

    // Brand filter
    if (selectedBrands.isNotEmpty && !selectedBrands.contains(product.brand)) {
      return false;
    }

    // Search query match (title, brand, category, compatible vehicles)
    if (query.isNotEmpty) {
      final matchesTitle = product.title.toLowerCase().contains(query);
      final matchesBrand = product.brand.toLowerCase().contains(query);
      final matchesCat = product.category.toLowerCase().contains(query);
      final matchesVeh = product.compatibleVehicles
          .any((v) => v.toLowerCase().contains(query));
      if (!matchesTitle && !matchesBrand && !matchesCat && !matchesVeh) {
        return false;
      }
    }

    // Fitment filter against selected active vehicle
    if (fitmentOnly && selectedVehicle != null) {
      final matchesMakeOrModel =
          product.matchesVehicle(selectedVehicle.model) ||
              product.matchesVehicle(selectedVehicle.make);
      if (!matchesMakeOrModel) {
        return false;
      }
    }
    return true;
  }).toList();

  // Sorting
  switch (sortOption) {
    case SortOption.featured:
      break;
    case SortOption.priceLowToHigh:
      filtered.sort((a, b) => a.price.compareTo(b.price));
      break;
    case SortOption.priceHighToLow:
      filtered.sort((a, b) => b.price.compareTo(a.price));
      break;
    case SortOption.highestRated:
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case SortOption.brandAZ:
      filtered.sort((a, b) => a.brand.compareTo(b.brand));
      break;
  }

  return filtered;
});
