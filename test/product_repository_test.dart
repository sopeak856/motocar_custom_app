import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/features/shop/data/product_repository.dart';
import 'package:motocar_custom_app/features/shop/models/product_item.dart';

void main() {
  test('fetches and maps products including relative thumbnails', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/products');
      expect(request.headers['Accept'], 'application/json');
      return http.Response(
        jsonEncode({
          'status': 'success',
          'data': [
            {
              'id': 42,
              'slug': 'brake-kit',
              'name': 'Brake Kit',
              'category_name': 'Brakes',
              'brand_name': 'Brembo',
              'thumbnail': '/storage/brake-kit.jpg',
              'b2c_price': '125.50',
              'b2b_price': 100,
              'compare_at_price': 150,
              'stock_quantity': 3,
              'rating_average': 4.5,
              'rating_count': 12,
            },
          ],
        }),
        200,
      );
    });
    final repository = ProductRepository(
      client: client,
      baseUri: Uri.parse('https://api.example.test/'),
    );

    final products = await repository.fetchProducts();

    expect(products, hasLength(1));
    expect(products.single.id, '42');
    expect(products.single.slug, 'brake-kit');
    expect(products.single.toProduct().productId, '42');
    expect(products.single.title, 'Brake Kit');
    expect(products.single.price, 125.5);
    expect(products.single.b2bPrice, 100);
    expect(products.single.msrp, 150);
    expect(products.single.inStock, isTrue);
    expect(
      products.single.imageUrl,
      'https://api.example.test/storage/brake-kit.jpg',
    );
    expect(products.single.toProduct().galleryImages, [
      'https://api.example.test/storage/brake-kit.jpg',
    ]);
  });

  test('rejects unsuccessful or malformed API responses', () async {
    final client = MockClient(
      (_) async => http.Response('{"status":"error","data":[]}', 200),
    );
    final repository = ProductRepository(
      client: client,
      baseUri: Uri.parse('https://api.example.test/'),
    );

    expect(repository.fetchProducts(), throwsFormatException);
  });

  test('upgrades same-host product images to HTTPS', () {
    final product = ProductItem.fromApiJson({
      'id': 42,
      'name': 'Brake Kit',
      'b2c_price': 125.5,
      'thumbnail': 'http://api.example.test/storage/brake-kit.jpg',
    }, baseUri: Uri.parse('https://api.example.test/'));

    expect(product.imageUrl, 'https://api.example.test/storage/brake-kit.jpg');
  });

  test('loads product detail from the API product response shape', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/products/brake-kit');
      return http.Response(
        jsonEncode({
          'status': 'success',
          'product': {
            'id': 42,
            'slug': 'brake-kit',
            'name': 'Brake Kit Detail',
            'b2c_price': '125.50',
            'thumbnail': '/storage/brake-kit.jpg',
            'description': 'Performance brake kit',
          },
          'images': ['/storage/brake-kit-side.jpg'],
        }),
        200,
      );
    });
    final repository = ProductRepository(
      client: client,
      baseUri: Uri.parse('https://api.example.test/'),
    );

    final product = await repository.fetchProductBySlug('brake-kit');

    expect(product.slug, 'brake-kit');
    expect(product.description, 'Performance brake kit');
    expect(product.images, [
      'https://api.example.test/storage/brake-kit-side.jpg',
    ]);
  });
}
