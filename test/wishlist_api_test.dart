import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/core/data/motocar_api.dart';
import 'package:motocar_custom_app/core/providers/app_state.dart'
    show authTokenProvider, isLoggedInProvider;
import 'package:motocar_custom_app/features/shop/widgets/wishlist_button.dart';

void main() {
  test('toggles product in wishlist using /api/v1/wishlist/toggle/{id}', () async {
    var toggleCalls = 0;
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/wishlist/toggle/42');
      expect(request.headers['Authorization'], 'Bearer test-token');
      toggleCalls++;
      return http.Response(
        jsonEncode({'status': 'success', 'wishlisted': toggleCalls == 1}),
        200,
      );
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    expect(await api.toggleWishlistItem(productId: '42'), isTrue);
    expect(await api.toggleWishlistItem(productId: '42'), isFalse);
  });

  test('rejects a non-numeric product ID before sending a request', () async {
    final client = MockClient((_) async {
      fail('The request must not be sent.');
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    expect(
      api.toggleWishlistItem(productId: 'brake-kit'),
      throwsFormatException,
    );
  });

  test('matches wishlist entries containing nested product data', () {
    expect(
      wishlistContainsProduct(
        [
          {
            'id': 8,
            'product': {'id': 42, 'slug': 'brake-kit'},
          },
        ],
        productId: '42',
        slug: 'brake-kit',
      ),
      isTrue,
    );
  });

  testWidgets('WishlistButton toggles heart state on tap', (tester) async {
    var wishlisted = false;
    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/wishlist' && request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'status': 'success',
            'data': wishlisted
                ? [
                    {'id': 2, 'slug': 'brembo-kit'},
                  ]
                : [],
          }),
          200,
        );
      }
      if (request.url.path == '/api/v1/wishlist/toggle/2' &&
          request.method == 'POST') {
        wishlisted = !wishlisted;
        return http.Response(
          jsonEncode({'status': 'success', 'wishlisted': wishlisted}),
          200,
        );
      }
      return http.Response('{}', 404);
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTokenProvider.overrideWith((ref) => 'test-token'),
          isLoggedInProvider.overrideWith((ref) => true),
          motocarApiProvider.overrideWithValue(api),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: WishlistButton(productId: '2', slug: 'brembo-kit'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byType(WishlistButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('Added to your wishlist.'), findsOneWidget);

    await tester.tap(find.byType(WishlistButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text('Removed from your wishlist.'), findsOneWidget);
  });
}
