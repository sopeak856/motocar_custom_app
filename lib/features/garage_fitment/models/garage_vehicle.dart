enum VehicleCategory {
  motorcycle,
  truck,
  car,
}

class GarageVehicle {
  final String id;
  final String make;
  final String model;
  final int year;
  final String trim;
  final String engine;
  final VehicleCategory category;
  final String licensePlate;
  final bool isPrimary;
  final String? imageUrl;

  const GarageVehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.trim,
    required this.engine,
    this.category = VehicleCategory.car,
    this.licensePlate = '',
    this.isPrimary = false,
    this.imageUrl,
  });

  String get displayName => '$year $make $model ($trim)';

  GarageVehicle copyWith({
    String? id,
    String? make,
    String? model,
    int? year,
    String? trim,
    String? engine,
    VehicleCategory? category,
    String? licensePlate,
    bool? isPrimary,
    String? imageUrl,
  }) {
    return GarageVehicle(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      trim: trim ?? this.trim,
      engine: engine ?? this.engine,
      category: category ?? this.category,
      licensePlate: licensePlate ?? this.licensePlate,
      isPrimary: isPrimary ?? this.isPrimary,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
