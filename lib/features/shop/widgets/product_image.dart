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
      placeholder: (_, _) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      errorWidget: (_, _, _) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              category.isEmpty ? 'Image unavailable' : category,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
