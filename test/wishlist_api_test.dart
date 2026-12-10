import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/core/data/motocar_api.dart';

void main() {
  test('adds product to wishlist with an authenticated product ID', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/wishlist');
      expect(request.headers['Authorization'], 'Bearer test-token');
      expect(jsonDecode(request.body), {'product_id': 42});
      return http.Response(jsonEncode({'status': 'success', 'data': {}}), 201);
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    await api.addWishlistItem(productId: '42');
  });

  test('rejects a non-numeric product ID before sending a request', () async {
    final client = MockClient((_) async {
      fail('The request must not be sent.');
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    expect(api.addWishlistItem(productId: 'brake-kit'), throwsFormatException);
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
}
