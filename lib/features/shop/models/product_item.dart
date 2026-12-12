import '../../../core/widgets/app_badge.dart';

const _productImageSiteUri = 'https://moto-car-custom-ten.vercel.app/';

class Product {
  final String slug;
  final String? productId;
  final String? sku;
  final String? description;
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
  final List<String> images;

  const Product({
    required this.slug,
    this.productId,
    this.sku,
    this.description,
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
    this.images = const [],
  });

  List<String> get galleryImages => images.isEmpty ? [imageUrl] : images;

  int? get discountPercent {
    if (originalPrice == null || originalPrice! <= retailPrice) return null;
    return (((originalPrice! - retailPrice) / originalPrice!) * 100).round();
  }
}

class ProductItem {
  final String id;
  final String? slug;
  final String? sku;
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
    this.slug,
    this.sku,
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

  factory ProductItem.fromApiJson(
    Map<String, dynamic> json, {
    required Uri baseUri,
  }) {
    final rawId = json['id'];
    final rawName = json['name'];
    if (rawId == null || rawName is! String || rawName.trim().isEmpty) {
      throw const FormatException('Product is missing its id or name.');
    }

    final price = _apiNumber(json['b2c_price'], field: 'b2c_price');
    final rawImages = json['images'];
    final images = rawImages is List
        ? rawImages
              .map((image) {
                if (image is String) return image;
                if (image is Map<String, dynamic>) {
                  return image['url'] ?? image['image_url'] ?? image['path'];
                }
                return null;
              })
              .whereType<String>()
              .map((image) => _resolveApiImage(image, baseUri))
              .toList(growable: false)
        : const <String>[];
    final compatibleVehicles = switch (json['compatible_vehicles']) {
      final List values => values.whereType<String>().toList(growable: false),
      _ => const <String>[],
    };
    final thumbnail = _apiImageValue(
      json['thumbnail'] ??
          json['thumbnail_url'] ??
          json['image_url'] ??
          json['image'],
    );

    return ProductItem(
      id: rawId.toString(),
      slug: _apiText(json['slug'], fallback: rawId.toString()),
      sku: _apiText(json['sku'], fallback: ''),
      title: rawName.trim(),
      brand: _apiText(json['brand_name'], fallback: 'Unknown brand'),
      category: _apiText(json['category_name'], fallback: 'Other'),
      price: price,
      b2bPrice: _apiOptionalNumber(json['b2b_price']) ?? price,
      msrp: _apiOptionalNumber(json['compare_at_price']),
      rating: _apiOptionalNumber(json['rating_average']) ?? 0,
      reviewCount: _apiOptionalInt(json['rating_count']) ?? 0,
      imageUrl: _resolveApiImage(thumbnail, baseUri),
      images: images,
      compatibleVehicles: compatibleVehicles,
      description: _apiText(
        json['description'] ?? json['short_description'],
        fallback: '',
      ),
      fitmentType: compatibleVehicles.isEmpty
          ? FitmentBadgeType.universal
          : FitmentBadgeType.guaranteed,
      inStock: (_apiOptionalInt(json['stock_quantity']) ?? 0) > 0,
    );
  }

  Product toProduct() {
    return Product(
      slug: slug ?? id,
      productId: id,
      sku: sku,
      description: description,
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
      images: images,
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

double _apiNumber(Object? value, {required String field}) {
  final number = _apiOptionalNumber(value);
  if (number == null) {
    throw FormatException('Product is missing a valid $field.');
  }
  return number;
}

double? _apiOptionalNumber(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _apiOptionalInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String _apiText(Object? value, {required String fallback}) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return fallback;
}

String _resolveApiImage(String path, Uri baseUri) {
  if (path.isEmpty) return '';
  final uri = Uri.tryParse(path);
  if (uri == null) return baseUri.resolve(path).toString();
  if (!uri.hasScheme && uri.path.startsWith('/images/')) {
    return Uri.parse(_productImageSiteUri).resolveUri(uri).toString();
  }
  if (uri.scheme == 'http' && uri.host == baseUri.host) {
    return uri.replace(scheme: 'https').toString();
  }
  return uri.hasScheme ? uri.toString() : baseUri.resolveUri(uri).toString();
}

String _apiImageValue(Object? value) {
  if (value is String) return value.trim();
  if (value is Map<String, dynamic>) {
    final path = value['url'] ?? value['image_url'] ?? value['path'];
    return path is String ? path.trim() : '';
  }
  return '';
}
