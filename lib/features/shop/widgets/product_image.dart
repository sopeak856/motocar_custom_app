import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ProductImage extends StatelessWidget {
  final String imageUrl;
  final String category;
  final BoxFit fit;
  final double cacheWidth;

  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.category,
    this.fit = BoxFit.cover,
    this.cacheWidth = 600,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      memCacheWidth: cacheWidth.round(),
      maxWidthDiskCache: (cacheWidth * 2).round(),
      placeholder: (_, _) => Container(color: AppColors.obsidianBg),
      errorWidget: (_, _, _) => CachedNetworkImage(
        imageUrl: _fallbackImageUrl(category),
        fit: fit,
        memCacheWidth: cacheWidth.round(),
        maxWidthDiskCache: (cacheWidth * 2).round(),
        errorWidget: (_, _, _) => const Center(
          child: Icon(Icons.broken_image, color: AppColors.textMuted),
        ),
      ),
    );
  }
}

String _fallbackImageUrl(String category) {
  final normalizedCategory = category.toLowerCase();
  if (normalizedCategory.contains('wheel')) {
    return 'https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=800&q=80';
  }
  if (normalizedCategory.contains('suspension') ||
      normalizedCategory.contains('shock')) {
    return 'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80';
  }
  if (normalizedCategory.contains('brake')) {
    return 'https://images.unsplash.com/photo-1600793575654-910699b5e4d4?auto=format&fit=crop&w=800&q=80';
  }
  if (normalizedCategory.contains('carbon') ||
      normalizedCategory.contains('aero') ||
      normalizedCategory.contains('exterior') ||
      normalizedCategory.contains('spoiler')) {
    return 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80';
  }
  return 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80';
}
