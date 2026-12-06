import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/cart/providers/cart_provider.dart';

class AppScaffoldWithNavBar extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cartItemCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.dividerColor, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onTap,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Shop',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.garage_outlined),
              activeIcon: Icon(Icons.garage),
              label: 'Garages',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.track_changes_outlined),
              activeIcon: Icon(Icons.track_changes),
              label: 'Track',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: cartItemCount > 0,
                label: Text(
                  '$cartItemCount',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                backgroundColor: AppColors.racingOrange,
                textColor: Colors.white,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: cartItemCount > 0,
                label: Text(
                  '$cartItemCount',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                backgroundColor: AppColors.racingOrange,
                textColor: Colors.white,
                child: const Icon(Icons.shopping_cart),
              ),
              label: 'Cart/Account',
            ),
          ],
        ),
      ),
    );
  }
}
