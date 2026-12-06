import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/garages/garages_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/product_detail/product_detail_screen.dart';
import '../../features/shop/models/product_item.dart';
import '../../features/shop/shop_screen.dart';
import '../../features/track/track_screen.dart';
import '../widgets/main_shell.dart';

// Simple logged‑in state provider (can be replaced by a more complex auth provider)
final isLoggedInProvider = StateProvider<bool>((ref) => false);

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final isLoggedIn = ref.watch(isLoggedInProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final goingToCart = state.matchedLocation == '/cart';
      if (goingToCart && !isLoggedIn) {
        return '/auth/login?redirect=/cart';
      }
      return null;
    },
    routes: [
      // 5‑Tab Persistent Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          // Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Shop
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => ShopScreen(
                  initialCategory: state.uri.queryParameters['category'],
                  initialMake: state.uri.queryParameters['make'],
                  initialType: state.uri.queryParameters['type'],
                ),
              ),
            ],
          ),
          // Garages
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/garages',
                builder: (context, state) => const GaragesScreen(),
              ),
            ],
          ),
          // Track
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/track',
                builder: (context, state) => const TrackOrderScreen(),
              ),
            ],
          ),
          // Cart (protected)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
        ],
      ),

      // Full‑Screen Push Routes (above BottomNavigationBar)
      GoRoute(
        path: '/product/:slug',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          final product = extra is ProductItem
              ? extra.toProduct()
              : extra as Product;
          return ProductDetailScreen(product: product);
        },
      ),
      GoRoute(path: '/auth', redirect: (context, state) => '/auth/login'),
      GoRoute(
        path: '/auth/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            LoginScreen(redirectTo: state.uri.queryParameters['redirect']),
      ),
      GoRoute(
        path: '/auth/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            RegisterScreen(redirectTo: state.uri.queryParameters['redirect']),
      ),
    ],
  );
});

// Expose routerProvider for consumption in main.dart
final routerProvider = appRouterProvider;
