class PartnerGarage {
  final String id;
  final String name;
  final String location;
  final double rating;
  final int reviewCount;
  final List<String> certifiedBrands;
  final List<String> services;
  final String phone;
  final String imageUrl;

  const PartnerGarage({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.certifiedBrands,
    required this.services,
    required this.phone,
    required this.imageUrl,
  });
}
