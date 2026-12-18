import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/core/data/motocar_api.dart';
import 'package:motocar_custom_app/core/providers/app_state.dart'
    show authTokenProvider;
import 'package:motocar_custom_app/core/theme/app_theme.dart';
import 'package:motocar_custom_app/features/cart/cart_screen.dart';
import 'package:motocar_custom_app/features/cart/providers/cart_provider.dart';
import 'package:motocar_custom_app/features/cart/widgets/card_payment_section.dart';
import 'package:motocar_custom_app/features/shop/models/product_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

ProductItem _sampleProduct() => const ProductItem(
  id: '2',
  slug: 'brembo-racing-caliper-kit',
  sku: 'MCC-BRK-002',
  title: 'Brembo Racing Monobloc Stylema Radial Brake Caliper Kit',
  brand: 'Brembo',
  category: 'Brakes',
  price: 890,
  b2bPrice: 720,
  rating: 4.9,
  reviewCount: 12,
  imageUrl: 'https://example.com/caliper.jpg',
  compatibleVehicles: ['Honda CB650R'],
);

Widget _buildCartTestApp({
  required MotocarApi api,
  List<ProductItem> products = const [],
  void Function(String path)? onNavigate,
}) {
  final cartNotifier = CartNotifier();
  for (final product in products) {
    cartNotifier.addItem(product, false);
  }
  final router = GoRouter(
    initialLocation: '/cart',
    routes: [
      GoRoute(
        path: '/cart',
        builder: (context, state) => const Scaffold(body: CartScreen()),
      ),
      GoRoute(
        path: '/track',
        builder: (context, state) {
          onNavigate?.call(state.uri.toString());
          return Scaffold(
            body: Text('Track ${state.uri.queryParameters['orderNumber']}'),
          );
        },
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) {
          onNavigate?.call(state.uri.toString());
          return const Scaffold(body: Text('Account'));
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authTokenProvider.overrideWith((ref) => 'test-token'),
      motocarApiProvider.overrideWithValue(api),
      cartProvider.overrideWith((ref) => cartNotifier),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light(),
      routerConfig: router,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('createOrder sends khqr and full order totals/item fields', () async {
    late Map<String, dynamic> capturedBody;
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/orders');
      expect(request.headers['Authorization'], 'Bearer test-token');
      capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'status': 'success',
          'data': {'id': 18, 'order_number': 'MCC-2026-96596'},
        }),
        200,
      );
    });
    final api = MotocarApi(client: client, token: () => 'test-token');
    final cartNotifier = CartNotifier()..addItem(_sampleProduct(), false);

    final response = await api.createOrder(
      items: cartNotifier.state,
      paymentMethod: 'aba_pay',
      recipientName: 'Tha',
      deliveryPhone: '124324323',
      houseNumber: '42',
      street: '43',
      province: 'Phnom Penh',
      landmark: 'takeo',
      deliveryPartner: 'J&T Express',
      deliveryFee: 2.0,
      paymentReference: 'MC-123',
    );

    expect(response['data']['order_number'], 'MCC-2026-96596');
    expect(capturedBody['payment_method'], 'khqr');
    expect(capturedBody['payment_status'], 'paid');
    expect(capturedBody['subtotal'], 890.0);
    expect(capturedBody['shipping_fee'], 2.0);
    expect(capturedBody['total_amount'], 892.0);
    expect(capturedBody['courier_name'], 'J&T Express');
    expect(capturedBody['customer_name'], 'Tha');
    expect(capturedBody['phone'], '124324323');
    expect(capturedBody['shipping_address'], '42, 43, takeo, Phnom Penh');
    expect(capturedBody['items'], [
      {
        'id': 2,
        'product_id': 2,
        'name': 'Brembo Racing Monobloc Stylema Radial Brake Caliper Kit',
        'sku': 'MCC-BRK-002',
        'thumbnail': 'https://example.com/caliper.jpg',
        'price': 890.0,
        'quantity': 1,
        'include_installation': false,
      },
    ]);
  });

  test('sanitizes raw SQL errors from HTTP 500 responses', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'status': 'error',
          'message':
              'Failed to create order: SQLSTATE[23514]: Check violation: 7 ERROR: new row for relation "orders" violates check constraint "orders_payment_method_check" (Connection: pgsql, Host: secret-db.internal)',
        }),
        500,
      ),
    );
    final api = MotocarApi(client: client, token: () => 'test-token');
    final cartNotifier = CartNotifier()..addItem(_sampleProduct(), false);

    expect(
      () => api.createOrder(
        items: cartNotifier.state,
        paymentMethod: 'khqr',
        recipientName: 'Tha',
        deliveryPhone: '124324323',
        houseNumber: '42',
        street: '43',
        province: 'Phnom Penh',
        landmark: 'takeo',
        deliveryPartner: 'J&T Express',
        deliveryFee: 2.0,
      ),
      throwsA(
        isA<MotocarApiException>().having(
          (e) => e.message,
          'message',
          allOf(isNot(contains('SQLSTATE')), isNot(contains('secret-db'))),
        ),
      ),
    );
  });

  testWidgets('Delivery validation errors clear immediately as fields are filled', (
    tester,
  ) async {
    final client = MockClient((_) async => http.Response('{}', 200));
    final api = MotocarApi(client: client, token: () => 'test-token');

    await tester.pumpWidget(
      _buildCartTestApp(api: api, products: [_sampleProduct()]),
    );
    await tester.pumpAndSettle();

    // Tap Pay while delivery fields are empty -> 5 Required errors appear.
    await tester.tap(find.textContaining('Pay \$893.00'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(5));

    // Fill Recipient name -> clears its Required error immediately.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Recipient name'),
      'Tha',
    );
    await tester.pump();
    expect(find.text('Required'), findsNWidgets(4));

    // Fill Phone number -> clears Required immediately without turning red mid-input.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '124',
    );
    await tester.pump();
    expect(find.text('Required'), findsNWidgets(3));
    expect(find.text('Enter a valid phone number'), findsNothing);

    // Moving focus away with a short number shows the phone validation message,
    // and completing 8+ digits clears it immediately.
    final recipientField = find.widgetWithText(
      TextFormField,
      'Recipient name',
    );
    await tester.ensureVisible(recipientField);
    await tester.tap(recipientField);
    await tester.pump();
    expect(find.text('Enter a valid phone number'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '124324323',
    );
    await tester.pump();
    expect(find.text('Enter a valid phone number'), findsNothing);

    // Fill remaining fields -> all Required errors disappear.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'House / building no.'),
      '42',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Street / road'),
      '43',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Village, commune, district or landmark',
      ),
      'takeo',
    );
    await tester.pump();

    expect(find.text('Required'), findsNothing);
    expect(find.text('Enter a valid phone number'), findsNothing);
  });

  testWidgets(
    'Confirmed payment persists on order error and retries without creating another QR',
    (tester) async {
      var createAbaPaymentCalls = 0;
      var createOrderCalls = 0;
      String? navigatedTo;

      final client = MockClient((request) async {
        if (request.url.host == 'abapay-auto-payment.onrender.com' &&
            request.method == 'POST') {
          createAbaPaymentCalls++;
          return http.Response(
            jsonEncode({
              'data': {
                'sessionId': 'sess-001',
                'statusUrl':
                    'https://abapay-auto-payment.onrender.com/api/v1/payments/sess-001',
                'qrDataUrl': 'data:image/png;base64,$_tinyPngBase64',
              },
            }),
            200,
          );
        }
        if (request.url.host == 'abapay-auto-payment.onrender.com' &&
            request.method == 'GET') {
          return http.Response(
            jsonEncode({'status': 'paid', 'tranId': 'TXN-999'}),
            200,
          );
        }
        if (request.url.path == '/api/v1/orders') {
          createOrderCalls++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['payment_method'], 'khqr');
          if (createOrderCalls == 1) {
            return http.Response(
              jsonEncode({'status': 'error', 'message': 'Temporary outage'}),
              500,
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'id': 20, 'order_number': 'MCC-2026-55555'},
            }),
            201,
          );
        }
        return http.Response('{}', 404);
      });
      final api = MotocarApi(client: client, token: () => 'test-token');

      await tester.pumpWidget(
        _buildCartTestApp(
          api: api,
          products: [_sampleProduct()],
          onNavigate: (path) => navigatedTo = path,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Recipient name'),
        'Tha',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone number'),
        '124324323',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'House / building no.'),
        '42',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Street / road'),
        '43',
      );
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'Village, commune, district or landmark',
        ),
        'takeo',
      );
      await tester.pump();

      await tester.tap(find.textContaining('Pay \$893.00'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(createAbaPaymentCalls, 1);
      expect(createOrderCalls, 1);
      expect(find.text('Complete order · Payment received'), findsOneWidget);
      expect(find.textContaining('Payment confirmed'), findsWidgets);

      // Retry without creating a new ABA QR session.
      await tester.tap(find.text('Complete order · Payment received'));
      await tester.pumpAndSettle();

      expect(createAbaPaymentCalls, 1);
      expect(createOrderCalls, 2);
      expect(navigatedTo, '/track?orderNumber=MCC-2026-55555');
      expect(find.text('Track MCC-2026-55555'), findsOneWidget);
    },
  );

  testWidgets(
    'Restores confirmed payment state across rebuilds and submits without re-paying',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'motocar_pending_payment_v1': jsonEncode({
          'confirmed': true,
          'sessionId': 'sess-saved',
          'orderId': 'MC-SAVED',
          'amount': '892.00',
          'paymentReference': 'TXN-SAVED',
          'recipientName': 'Tha',
          'deliveryPhone': '124324323',
          'houseNumber': '42',
          'street': '43',
          'province': 'Phnom Penh',
          'landmark': 'takeo',
          'deliveryPartner': 'jnt',
        }),
      });
      var abaCalls = 0;
      var orderCalls = 0;
      String? navigatedTo;

      final client = MockClient((request) async {
        if (request.url.host == 'abapay-auto-payment.onrender.com') {
          abaCalls++;
          return http.Response('{}', 500);
        }
        if (request.url.path == '/api/v1/orders') {
          orderCalls++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['payment_method'], 'khqr');
          expect(body['total_amount'], 892.0);
          expect(body['shipping_fee'], 2.0);
          expect(body['courier_name'], 'J&T Express');
          expect(body['payment_reference'], 'TXN-SAVED');
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'id': 21, 'order_number': 'MCC-2026-77777'},
            }),
            201,
          );
        }
        return http.Response('{}', 404);
      });
      final api = MotocarApi(client: client, token: () => 'test-token');

      await tester.pumpWidget(
        _buildCartTestApp(
          api: api,
          products: [_sampleProduct()],
          onNavigate: (path) => navigatedTo = path,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Complete order · Payment received'), findsOneWidget);
      expect(find.text('Payment confirmed · TXN-SAVED'), findsOneWidget);
      expect(find.text('Tha'), findsOneWidget);

      await tester.tap(find.text('Complete order · Payment received'));
      await tester.pumpAndSettle();

      expect(abaCalls, 0);
      expect(orderCalls, 1);
      expect(navigatedTo, '/track?orderNumber=MCC-2026-77777');
    },
  );

  test('card helpers detect Visa/Mastercard and validate Luhn and expiry', () {
    expect(detectCardBrand('4242 4242 4242 4242'), CardBrand.visa);
    expect(detectCardBrand('5100 0000 0000 0000'), CardBrand.mastercard);
    expect(isValidLuhn('4242 4242 4242 4242'), isTrue);
    expect(isValidLuhn('4242 4242 4242 4243'), isFalse);
    expect(
      validateCardExpiry('12/28', now: DateTime(2026, 12)),
      isNull,
    );
    expect(
      validateCardExpiry('11/26', now: DateTime(2026, 12)),
      'Card expired',
    );
  });

  test('createOrder sends card and retries with khqr on payment_method check', () async {
    final sentMethods = <String>[];
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      sentMethods.add(body['payment_method'] as String);
      if (sentMethods.length == 1) {
        return http.Response(
          jsonEncode({
            'status': 'error',
            'message':
                'SQLSTATE[23514]: violates check constraint "orders_payment_method_check"',
          }),
          500,
        );
      }
      return http.Response(
        jsonEncode({
          'status': 'success',
          'data': {'id': 22, 'order_number': 'MCC-2026-88888'},
        }),
        201,
      );
    });
    final api = MotocarApi(client: client, token: () => 'test-token');
    final cartNotifier = CartNotifier()..addItem(_sampleProduct(), false);

    final response = await api.createOrder(
      items: cartNotifier.state,
      paymentMethod: 'card',
      recipientName: 'Tha',
      deliveryPhone: '124324323',
      houseNumber: '42',
      street: '43',
      province: 'Phnom Penh',
      landmark: 'takeo',
      deliveryPartner: 'J&T Express',
      deliveryFee: 2.0,
      paymentReference: 'VISA-4242-123456',
    );

    expect(sentMethods, ['card', 'khqr']);
    expect(response['data']['order_number'], 'MCC-2026-88888');
  });

  testWidgets('Credit / Debit Card (Visa) checkout validates and submits order', (
    tester,
  ) async {
    late Map<String, dynamic> capturedOrderBody;
    String? navigatedTo;

    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/orders') {
        capturedOrderBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'status': 'success',
            'data': {'id': 30, 'order_number': 'MCC-2026-99999'},
          }),
          201,
        );
      }
      return http.Response('{}', 404);
    });
    final api = MotocarApi(client: client, token: () => 'test-token');

    await tester.pumpWidget(
      _buildCartTestApp(
        api: api,
        products: [_sampleProduct()],
        onNavigate: (path) => navigatedTo = path,
      ),
    );
    await tester.pumpAndSettle();

    // Fill delivery information
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Recipient name'),
      'Tha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '012345678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'House / building no.'),
      '42',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Street / road'),
      '43',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Village, commune, district or landmark',
      ),
      'Phnom Penh',
    );
    await tester.pump();

    // Switch payment method to Credit / Debit Card
    final cardTile = find.text('Credit / Debit Card');
    await tester.scrollUntilVisible(
      cardTile,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(cardTile);
    await tester.pumpAndSettle();

    expect(find.text('Pay \$893.00 · Visa / Card'), findsOneWidget);

    // Scroll to and fill Visa card details
    final holderField = find.widgetWithText(TextFormField, 'Cardholder name');
    await tester.scrollUntilVisible(
      holderField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(holderField, 'BORN CHANTHA');
    final numberField = find.widgetWithText(TextFormField, 'Card number');
    await tester.scrollUntilVisible(
      numberField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(numberField, '4242424242424242');
    final expiryField = find.widgetWithText(TextFormField, 'Expiry (MM/YY)');
    await tester.scrollUntilVisible(
      expiryField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(expiryField, '1228');
    final cvvField = find.widgetWithText(TextFormField, 'CVV / CVC');
    await tester.scrollUntilVisible(
      cvvField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(cvvField, '123');
    await tester.pump();

    expect(find.text('4242 4242 4242 4242'), findsAtLeastNWidgets(1));
    expect(find.text('12/28'), findsAtLeastNWidgets(1));

    final payButton = find.text('Pay \$893.00 · Visa / Card');
    await tester.tap(payButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Authorizing card payment…'), findsOneWidget);

    // Wait for 900ms authorization timer and order submission
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(capturedOrderBody['payment_method'], 'card');
    expect(
      capturedOrderBody['payment_reference']?.toString(),
      startsWith('VISA-4242-'),
    );
    expect(navigatedTo, '/track?orderNumber=MCC-2026-99999');
  });
}
