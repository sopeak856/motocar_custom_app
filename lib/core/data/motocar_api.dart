import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../features/cart/models/cart_item.dart';
import '../../features/shop/data/product_repository.dart';
import '../providers/app_state.dart' show authTokenProvider;

final motocarApiProvider = Provider<MotocarApi>((ref) {
  return MotocarApi(
    client: ref.watch(productHttpClientProvider),
    token: () => ref.read(authTokenProvider),
  );
});

class MotocarApi {
  MotocarApi({required http.Client client, required String? Function() token})
    : _client = client,
      _token = token;

  final http.Client _client;
  final String? Function() _token;
  final Uri _baseUri = Uri.parse(motocarApiBaseUri);

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String accountType,
    String? vehicleInterest,
    String? companyName,
    String? taxId,
    String? address,
    String? serviceBays,
  }) async {
    final response = await _client
        .post(
          _baseUri.resolve('api/auth/register'),
          headers: _headers(),
          body: jsonEncode({
            'name': name,
            'email': email,
            'phone': normalizeCambodianPhone(phone),
            'password': password,
            'password_confirmation': passwordConfirmation,
            'role': accountType,
            'vehicle_interest': ?vehicleInterest,
            'company_name': ?companyName,
            'tax_id': ?taxId,
            'address': ?address,
            'service_bays': ?serviceBays,
          }),
        )
        .timeout(const Duration(seconds: 20));
    final body = _decodeResponse(response);
    return _tokenFromBody(body);
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await _client
        .post(
          _baseUri.resolve('api/auth/login'),
          headers: _headers(),
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 20));
    final body = _decodeResponse(response);
    final token = _tokenFromBody(body);
    if (token is! String || token.isEmpty) {
      throw const MotocarApiException(
        'Login response did not include a token.',
      );
    }
    return token;
  }

  String? _tokenFromBody(Map<String, dynamic> body) {
    final data = body['data'];
    final token =
        body['token'] ??
        body['access_token'] ??
        (data is Map<String, dynamic>
            ? data['token'] ?? data['access_token']
            : null);
    return token is String && token.isNotEmpty ? token : null;
  }

  Future<Map<String, dynamic>> fetchMe() async {
    final response = await _client
        .get(
          _baseUri.resolve('api/auth/me'),
          headers: _headers(authenticated: true),
        )
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> trackOrder(String orderNumber) async {
    final response = await _client
        .get(
          _baseUri.resolve(
            'api/v1/orders/track/${Uri.encodeComponent(orderNumber.trim())}',
          ),
          headers: _headers(),
        )
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(response);
  }

  Future<List<Map<String, dynamic>>> fetchAccountOrders() async {
    final response = await _client
        .get(
          _baseUri.resolve('api/v1/account/orders'),
          headers: _headers(authenticated: true),
        )
        .timeout(const Duration(seconds: 20));
    final body = _decodeResponse(response);
    return _listFromResponse(body, 'orders');
  }

  Future<void> deleteAccountOrder(String orderId) async {
    final id = orderId.trim();
    if (id.isEmpty) {
      throw const FormatException('Order ID cannot be empty.');
    }
    final response = await _client
        .delete(
          _baseUri.resolve(
            'api/v1/account/orders/${Uri.encodeComponent(id)}',
          ),
          headers: _headers(authenticated: true),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    _decodeResponse(response);
  }

  Future<List<Map<String, dynamic>>> fetchWishlist() async {
    final response = await _client
        .get(
          _baseUri.resolve('api/v1/wishlist'),
          headers: _headers(authenticated: true),
        )
        .timeout(const Duration(seconds: 20));
    final body = _decodeResponse(response);
    return _listFromResponse(body, 'wishlist');
  }

  Future<void> addWishlistItem({required String productId}) async {
    final id = int.tryParse(productId);
    if (id == null) {
      throw const FormatException('Wishlist product ID must be numeric.');
    }
    final response = await _client
        .post(
          _baseUri.resolve('api/v1/wishlist'),
          headers: _headers(authenticated: true),
          body: jsonEncode({'product_id': id}),
        )
        .timeout(const Duration(seconds: 20));
    _decodeResponse(response);
  }

  Future<Map<String, dynamic>> createOrder({
    required List<CartItem> items,
    required String paymentMethod,
  }) async {
    final response = await _client
        .post(
          _baseUri.resolve('api/v1/orders'),
          headers: _headers(authenticated: true),
          body: jsonEncode({
            'items': items
                .map(
                  (item) => {
                    'product_id': item.product.id,
                    'quantity': item.quantity,
                    'include_installation': item.hasCertifiedInstallation,
                  },
                )
                .toList(),
            'payment_method': paymentMethod,
          }),
        )
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(response);
  }

  Map<String, String> _headers({bool authenticated = false}) {
    final token = authenticated ? _token() : null;
    if (authenticated && (token == null || token.isEmpty)) {
      throw const MotocarApiException('Please sign in to access your account.');
    }
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MotocarApiException(
          'Request failed (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
      rethrow;
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected API response format.');
    }
    final body = decoded;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode >= 500) {
        final serverMessage = body['message']?.toString() ?? '';
        final column = RegExp(
          "column '([^']+)'",
          caseSensitive: false,
        ).firstMatch(serverMessage)?.group(1);
        if (column != null) {
          throw MotocarApiException(
            'The order server rejected the "$column" field. Check its accepted values in the backend.',
            statusCode: response.statusCode,
          );
        }
        throw MotocarApiException(
          'The server could not complete the request. Please try again later.',
          statusCode: response.statusCode,
        );
      }
      final message = body['message']?.toString();
      final errors = body['errors'];
      final validationMessage = errors is Map
          ? errors.values.whereType<List>().expand((value) => value).join('\n')
          : null;
      throw MotocarApiException(
        (validationMessage != null && validationMessage.isNotEmpty)
            ? validationMessage
            : (message?.isNotEmpty == true
                  ? message!
                  : 'Request failed (HTTP ${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  List<Map<String, dynamic>> _listFromResponse(
    Map<String, dynamic> body,
    String key,
  ) {
    final data = body['data'];
    final dynamic list = data is List
        ? data
        : data is Map<String, dynamic>
        ? data[key]
        : body[key];
    if (list is! List) {
      throw FormatException('Unexpected $key API response.');
    }
    if (list.any((item) => item is! Map<String, dynamic>)) {
      throw FormatException('Invalid item in $key API response.');
    }
    return list.cast<Map<String, dynamic>>().toList(growable: false);
  }
}

String normalizeCambodianPhone(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('855')) return '+$digits';
  if (digits.startsWith('0')) digits = digits.substring(1);
  return '+855$digits';
}

class MotocarApiException implements Exception {
  const MotocarApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

final accountProfileProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(motocarApiProvider).fetchMe();
});

final accountOrdersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(motocarApiProvider).fetchAccountOrders();
});

final accountWishlistProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) {
  return ref.watch(motocarApiProvider).fetchWishlist();
});

class WishlistActionNotifier extends StateNotifier<Set<String>> {
  WishlistActionNotifier(this._ref) : super(const {});

  final Ref _ref;

  Future<void> addProduct(String productId) async {
    await _ref.read(motocarApiProvider).addWishlistItem(productId: productId);
    state = {...state, productId};
    _ref.invalidate(accountWishlistProvider);
  }

  void clear() => state = const {};
}

final wishlistActionProvider =
    StateNotifierProvider<WishlistActionNotifier, Set<String>>((ref) {
      return WishlistActionNotifier(ref);
    });

bool wishlistContainsProduct(
  List<Map<String, dynamic>> wishlist, {
  required String productId,
  required String slug,
}) {
  for (final item in wishlist) {
    final nestedProduct = item['product'];
    final product = nestedProduct is Map<String, dynamic>
        ? nestedProduct
        : null;
    final id = product?['id'] ?? item['product_id'] ?? item['id'];
    final itemSlug = product?['slug'] ?? item['slug'];
    if (id?.toString() == productId || itemSlug?.toString() == slug) {
      return true;
    }
  }
  return false;
}
