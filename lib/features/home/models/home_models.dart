class HomeBanner {
  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final String imageUrl;

  const HomeBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.imageUrl,
  });
}

class CustomCategory {
  final String id;
  final String name;
  final String iconName;
  final int itemCount;

  const CustomCategory({
    required this.id,
    required this.name,
    required this.iconName,
    required this.itemCount,
  });
}
