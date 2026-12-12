import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/core/data/motocar_api.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/providers/app_state.dart'
    show authTokenProvider, isLoggedInProvider;
import 'package:motocar_custom_app/core/theme/app_theme.dart';
import 'package:motocar_custom_app/features/auth/auth_screen.dart';
import 'package:motocar_custom_app/features/auth/widgets/order_detail_sheet.dart';
import 'package:motocar_custom_app/features/cart/providers/cart_provider.dart';
import 'package:motocar_custom_app/features/shop/models/product_item.dart';
import 'package:motocar_custom_app/features/shop/widgets/product_card.dart';

ProductItem _sampleProduct({double b2bPrice = 720}) => ProductItem(
  id: '2',
  slug: 'brembo-racing-caliper-kit',
  sku: 'MCC-BRK-002',
  title: 'Brembo Racing Monobloc Stylema Radial Brake Caliper Kit',
  brand: 'Brembo',
  category: 'Brakes',
  price: 890,
  b2bPrice: b2bPrice,
  msrp: 1050,
  rating: 5.0,
  reviewCount: 18,
  imageUrl: '',
  compatibleVehicles: const ['Honda CB650R'],
);

void main() {
  testWidgets(
    'ProductCard renders compactly without overflow and Buy Now adds item and goes to /cart',
    (tester) async {
      final cartNotifier = CartNotifier();
      String? navigatedTo;

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: productGridMainAxisExtent(context),
                ),
                itemCount: 2,
                itemBuilder: (_, index) => ProductCard(
                  product: _sampleProduct(),
                  showDiscountBadge: index == 0,
                  isB2B: index == 1,
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/cart',
            builder: (context, state) {
              navigatedTo = state.uri.toString();
              return const Scaffold(body: Text('Cart Page'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cartProvider.overrideWith((ref) => cartNotifier),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardSize = tester.getSize(find.byType(ProductCard).first);
      expect(cardSize.height, lessThanOrEqualTo(270));
      expect(find.text('Buy Now'), findsNWidgets(2));
      expect(find.text('-15%'), findsOneWidget);
      expect(find.text('B2B TIER'), findsOneWidget);

      await tester.tap(find.text('Buy Now').first);
      await tester.pumpAndSettle();

      expect(cartNotifier.state, hasLength(1));
      expect(cartNotifier.state.first.product.id, '2');
      expect(navigatedTo, '/cart');
      expect(find.text('Cart Page'), findsOneWidget);
    },
  );

  testWidgets(
    'Order history opens OrderDetailSheet with full items and navigates to Track Shipment',
    (tester) async {
      String? trackedPath;
      final client = MockClient((request) async {
        if (request.url.path == '/api/auth/me') {
          return http.Response(
            jsonEncode({
              'data': {'name': 'Tha', 'email': 'tha@example.com'},
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/account/orders') {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {
                  'id': 18,
                  'order_number': 'MCC-2026-96596',
                  'status': 'confirmed',
                  'total_amount': '892.00',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/wishlist') {
          return http.Response(jsonEncode({'status': 'success', 'data': []}), 200);
        }
        if (request.url.path == '/api/v1/orders/track/MCC-2026-96596') {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {
                'order': {
                  'order_number': 'MCC-2026-96596',
                  'status': 'confirmed',
                  'subtotal': '890.00',
                  'shipping_fee': '2.00',
                  'total_amount': '892.00',
                  'payment_method': 'khqr',
                  'payment_status': 'paid',
                  'payment_reference': 'BK-KHQR-NKPKEE2E',
                  'courier_name': 'Apex Express Motorsport Logistics',
                  'tracking_number': 'APX-343960',
                  'notes': 'Recipient: Tha | Phone: 124324323',
                },
                'items': [
                  {
                    'product_name':
                        'Brembo Racing Monobloc Stylema Radial Brake Caliper Kit',
                    'product_sku': 'MCC-BRK-002',
                    'quantity': 1,
                    'unit_price': '890.00',
                    'total_price': '890.00',
                  },
                ],
                'steps': [
                  {
                    'step': 1,
                    'title': 'Payment Confirmed',
                    'time': 'Dec 12, 07:41 AM',
                    'done': true,
                    'active': false,
                  },
                ],
              },
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });
      final api = MotocarApi(client: client, token: () => 'test-token');

      final router = GoRouter(
        initialLocation: '/account',
        routes: [
          GoRoute(
            path: '/account',
            builder: (context, state) => const AuthScreen(),
          ),
          GoRoute(
            path: '/track',
            builder: (context, state) {
              trackedPath = state.uri.toString();
              return Scaffold(
                body: Text('Track ${state.uri.queryParameters['orderNumber']}'),
              );
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authTokenProvider.overrideWith((ref) => 'test-token'),
            isLoggedInProvider.overrideWith((ref) => true),
            accountModeProvider.overrideWith(
              (ref) => AccountModeNotifier(),
            ),
            motocarApiProvider.overrideWithValue(api),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MCC-2026-96596'), findsOneWidget);
      expect(find.text('View Detail'), findsOneWidget);

      await tester.ensureVisible(find.text('View Detail'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Detail'));
      await tester.pumpAndSettle();

      expect(find.byType(OrderDetailSheet), findsOneWidget);
      expect(
        find.text('Brembo Racing Monobloc Stylema Radial Brake Caliper Kit'),
        findsOneWidget,
      );
      expect(find.text('BK-KHQR-NKPKEE2E'), findsOneWidget);
      expect(find.text('\$892.00 USD'), findsOneWidget);
      expect(find.text('APX-343960'), findsOneWidget);
      expect(find.text('Payment Confirmed'), findsOneWidget);

      await tester.ensureVisible(find.text('Track Shipment'));
      await tester.tap(find.text('Track Shipment'));
      await tester.pumpAndSettle();

      expect(trackedPath, '/track?orderNumber=MCC-2026-96596');
      expect(find.text('Track MCC-2026-96596'), findsOneWidget);
    },
  );

  testWidgets('ProductCard renders Khmer Buy Now button cleanly without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('km'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: productGridMainAxisExtent(context),
                ),
                itemCount: 1,
                itemBuilder: (_, _) => ProductCard(product: _sampleProduct()),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ទិញភ្លាមៗ'), findsOneWidget);
  });
}
