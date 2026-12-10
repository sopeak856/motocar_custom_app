import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/motocar_api.dart';
import '../../../core/providers/app_state.dart' show isLoggedInProvider;
import '../../../core/router/app_routes.dart';

class WishlistButton extends ConsumerStatefulWidget {
  const WishlistButton({
    super.key,
    required this.productId,
    required this.slug,
    this.overlay = false,
  });

  final String productId;
  final String slug;
  final bool overlay;

  @override
  ConsumerState<WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends ConsumerState<WishlistButton> {
  bool _isAdding = false;

  Future<void> _addToWishlist() async {
    if (!ref.read(isLoggedInProvider)) {
      context.push(
        AppRoutes.loginWithRedirect(AppRoutes.productDetailPath(widget.slug)),
      );
      return;
    }

    setState(() => _isAdding = true);
    try {
      await ref
          .read(wishlistActionProvider.notifier)
          .addProduct(widget.productId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to your wishlist.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAuthenticated = ref.watch(isLoggedInProvider);
    final savedIds = ref.watch(wishlistActionProvider);
    final remoteWishlist = isAuthenticated
        ? ref.watch(accountWishlistProvider).valueOrNull ?? const []
        : const <Map<String, dynamic>>[];
    final isSaved =
        savedIds.contains(widget.productId) ||
        wishlistContainsProduct(
          remoteWishlist,
          productId: widget.productId,
          slug: widget.slug,
        );

    return IconButton(
      tooltip: isSaved ? 'Already in wishlist' : 'Add to wishlist',
      onPressed: _isAdding || isSaved ? null : _addToWishlist,
      style: IconButton.styleFrom(
        backgroundColor: widget.overlay
            ? isSaved
                  ? colorScheme.primary
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.94)
            : isSaved
            ? colorScheme.primary.withValues(alpha: 0.14)
            : null,
        foregroundColor: widget.overlay
            ? isSaved
                  ? colorScheme.onPrimary
                  : colorScheme.onSurface
            : isSaved
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant,
        side: widget.overlay
            ? BorderSide(color: colorScheme.outlineVariant)
            : null,
        minimumSize: widget.overlay ? const Size(40, 40) : null,
        padding: widget.overlay ? EdgeInsets.zero : null,
        shape: const CircleBorder(),
      ),
      icon: _isAdding
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(isSaved ? Icons.favorite : Icons.favorite_border),
    );
  }
}
