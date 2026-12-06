import '../../../core/widgets/app_badge.dart';

class Product {
  final String slug;
  final String title;
  final String brand;
  final String category;
  final String vehicleType; // 'Motorcycle' or 'Car / 4x4'
  final List<String> compatibleMakes;
  final double retailPrice;
  final double? originalPrice;
  final double b2bPrice;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final String imageUrl;

  const Product({
    required this.slug,
    required this.title,
    required this.brand,
    required this.category,
    required this.vehicleType,
    required this.compatibleMakes,
    required this.retailPrice,
    this.originalPrice,
    required this.b2bPrice,
    required this.rating,
    required this.reviewCount,
    this.inStock = true,
    required this.imageUrl,
  });

  int? get discountPercent {
    if (originalPrice == null || originalPrice! <= retailPrice) return null;
    return (((originalPrice! - retailPrice) / originalPrice!) * 100).round();
  }
}

class ProductItem {
  final String id;
  final String title;
  final String brand;
  final String category;
  final double price;
  final double b2bPrice;
  final double? msrp;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<String> images;
  final List<String> compatibleVehicles;
  final FitmentBadgeType fitmentType;
  final bool inStock;
  final String? description;
  final String? engineeringNotes;
  final String? freightNotes;

  const ProductItem({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    required this.b2bPrice,
    this.msrp,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    this.images = const [],
    required this.compatibleVehicles,
    this.fitmentType = FitmentBadgeType.guaranteed,
    this.inStock = true,
    this.description,
    this.engineeringNotes,
    this.freightNotes,
  });

  Product toProduct() {
    return Product(
      slug: id,
      title: title,
      brand: brand,
      category: category,
      vehicleType: 'Vehicle',
      compatibleMakes: compatibleVehicles,
      retailPrice: price,
      originalPrice: msrp,
      b2bPrice: b2bPrice,
      rating: rating,
      reviewCount: reviewCount,
      inStock: inStock,
      imageUrl: imageUrl,
    );
  }

  List<String> get galleryImages {
    if (images.isNotEmpty) return images;
    return [imageUrl];
  }

  double get displayMsrp => msrp ?? (price * 1.18);

  bool matchesVehicle(String? vehicleQuery) {
    if (fitmentType == FitmentBadgeType.universal) return true;
    if (vehicleQuery == null || vehicleQuery.isEmpty) return true;
    return compatibleVehicles.any(
      (vehicle) => vehicle.toLowerCase().contains(vehicleQuery.toLowerCase()),
    );
  }
}
