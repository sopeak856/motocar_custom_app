import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/garage_fitment/garage_fitment_screen.dart';
import '../../features/garages/garages_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/product_detail/product_detail_screen.dart';
import '../../features/shop/models/product_item.dart';
import '../../features/shop/shop_screen.dart';
import '../../features/track/track_screen.dart';
import 'app_routes.dart';
import '../providers/app_state.dart';
import '../widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefreshListenable = ValueNotifier<bool>(
    ref.read(isLoggedInProvider),
  );
  ref.listen<bool>(isLoggedInProvider, (_, isLoggedIn) {
    authRefreshListenable.value = isLoggedIn;
  });

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: authRefreshListenable,
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthForm =
          state.matchedLocation == '/auth/login' ||
          state.matchedLocation == '/auth/register';
      if (isAuthForm && ref.read(isLoggedInProvider)) {
        final redirectTo = state.uri.queryParameters['redirect'];
        if (redirectTo != null && redirectTo.startsWith('/')) {
          return redirectTo;
        }
        return AppRoutes.account;
      }

      final goingToCart = state.matchedLocation == '/cart';
      if (goingToCart && !ref.read(isLoggedInProvider)) {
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
                builder: (context, state) => TrackOrderScreen(
                  initialOrderNumber: state.uri.queryParameters['orderNumber'],
                ),
              ),
            ],
          ),
          // Account and cart
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const AuthScreen(),
              ),
              GoRoute(
                path: AppRoutes.cart,
                builder: (context, state) => const CartScreen(),
              ),
              GoRoute(
                path: '/auth',
                redirect: (context, state) => '/auth/login',
              ),
              GoRoute(
                path: '/auth/login',
                builder: (context, state) => AuthScreen(
                  redirectPath: state.uri.queryParameters['redirect'],
                  initialTabIndex: 0,
                ),
              ),
              GoRoute(
                path: '/auth/register',
                builder: (context, state) => AuthScreen(
                  redirectPath: state.uri.queryParameters['redirect'],
                  initialTabIndex: 1,
                ),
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
              : extra is Product
              ? extra
              : null;
          return ProductDetailScreen(
            slug: state.pathParameters['slug']!,
            product: product,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.garageFitment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GarageFitmentScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshListenable.dispose();
  });

  return router;
});

// Expose routerProvider for consumption in main.dart
final routerProvider = appRouterProvider;
