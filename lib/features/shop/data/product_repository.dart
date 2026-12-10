import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/product_item.dart';

const motocarApiBaseUri = 'https://motocar-custom-api.onrender.com/';

class ProductApiException implements Exception {
  final String message;

  const ProductApiException(this.message);

  @override
  String toString() => message;
}

class ProductRepository {
  final http.Client _client;
  final Uri _baseUri;

  ProductRepository({required http.Client client, Uri? baseUri})
    : _client = client,
      _baseUri = baseUri ?? Uri.parse(motocarApiBaseUri);

  Future<List<ProductItem>> fetchProducts({int? page, int? perPage}) async {
    final queryParameters = <String, String>{
      if (perPage != null) 'per_page': '$perPage',
      if (page != null) 'page': '$page',
    };
    final uri = _baseUri
        .resolve('api/v1/products')
        .replace(
          queryParameters: queryParameters.isEmpty ? null : queryParameters,
        );
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductApiException(
        'Loading products failed with HTTP ${response.statusCode}.',
      );
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> ||
        decoded['status'] != 'success' ||
        decoded['data'] is! List) {
      throw const FormatException('Unexpected products API response.');
    }

    return (decoded['data'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException(
              'Invalid product entry in API response.',
            );
          }
          return ProductItem.fromApiJson(item, baseUri: _baseUri);
        })
        .toList(growable: false);
  }

  Future<ProductItem> fetchProductBySlug(String slug) async {
    final uri = _baseUri.resolve(
      'api/v1/products/${Uri.encodeComponent(slug)}',
    );
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductApiException(
        'Loading product failed with HTTP ${response.statusCode}.',
      );
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['status'] != 'success') {
      throw const FormatException('Unexpected product detail API response.');
    }
    final dynamic product = decoded['product'] ?? decoded['data'];
    if (product is! Map<String, dynamic>) {
      throw const FormatException('Unexpected product detail API response.');
    }
    final rawImages = decoded['images'];
    final productJson = <String, dynamic>{
      ...product,
      if (rawImages is List) 'images': rawImages,
    };

    return ProductItem.fromApiJson(productJson, baseUri: _baseUri);
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    return _fetchNamedList('api/v1/categories', 'categories');
  }

  Future<List<Map<String, dynamic>>> fetchBrands() async {
    return _fetchNamedList('api/v1/brands', 'brands');
  }

  Future<List<Map<String, dynamic>>> _fetchNamedList(
    String path,
    String label,
  ) async {
    final uri = _baseUri.resolve(path);
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProductApiException(
        'Loading $label failed with HTTP ${response.statusCode}.',
      );
    }

    final dynamic decoded = jsonDecode(response.body);
    final dynamic data = decoded is Map<String, dynamic>
        ? decoded['data'] ?? decoded[label]
        : decoded;
    if (data is! List) {
      throw FormatException('Unexpected $label API response.');
    }

    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }
}

final productHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(client: ref.watch(productHttpClientProvider));
});

final apiProductsProvider = FutureProvider<List<ProductItem>>((ref) {
  return ref.watch(productRepositoryProvider).fetchProducts();
});

final apiProductBySlugProvider = FutureProvider.family<ProductItem, String>((
  ref,
  slug,
) {
  return ref.watch(productRepositoryProvider).fetchProductBySlug(slug);
});

final apiCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(productRepositoryProvider).fetchCategories();
});

final apiBrandsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(productRepositoryProvider).fetchBrands();
});
