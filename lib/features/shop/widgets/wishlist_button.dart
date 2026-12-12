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
  bool _isUpdating = false;

  Future<void> _toggleWishlist() async {
    if (!ref.read(isLoggedInProvider)) {
      context.push(
        AppRoutes.loginWithRedirect(AppRoutes.productDetailPath(widget.slug)),
      );
      return;
    }

    setState(() => _isUpdating = true);
    try {
      final wishlisted = await ref
          .read(wishlistActionProvider.notifier)
          .toggleProduct(widget.productId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            content: Text(
              wishlisted
                  ? 'Added to your wishlist.'
                  : 'Removed from your wishlist.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(error.toString()),
          ),
        );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAuthenticated = ref.watch(isLoggedInProvider);
    final wishlistOverrides = ref.watch(wishlistActionProvider);
    final remoteWishlist = isAuthenticated
        ? ref.watch(accountWishlistProvider).valueOrNull ?? const []
        : const <Map<String, dynamic>>[];
    final isSaved =
        wishlistOverrides[widget.productId] ??
        wishlistContainsProduct(
          remoteWishlist,
          productId: widget.productId,
          slug: widget.slug,
        );

    return IconButton(
      tooltip: isSaved ? 'Remove from wishlist' : 'Add to wishlist',
      onPressed: _isUpdating ? null : _toggleWishlist,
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
      icon: _isUpdating
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(isSaved ? Icons.favorite : Icons.favorite_border),
    );
  }
}
