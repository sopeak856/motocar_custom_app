import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/providers/app_state.dart'
    show isLoggedInProvider;
import 'package:motocar_custom_app/core/l10n/l10n.dart' show localeProvider;
import 'package:motocar_custom_app/core/router/app_router.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/core/theme/theme_provider.dart';
import 'package:motocar_custom_app/features/cart/cart_screen.dart';
import 'package:motocar_custom_app/features/auth/auth_screen.dart';
import 'package:motocar_custom_app/features/auth/login_screen.dart';
import 'package:motocar_custom_app/features/auth/register_screen.dart';
import 'package:motocar_custom_app/features/shop/providers/shop_provider.dart';
import 'package:motocar_custom_app/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MotoCarApp()));
    await tester.pump();

    expect(find.text('MOTOCAR'), findsOneWidget);
  });

  testWidgets('Bottom navigation opens the Shop page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MotoCarApp()));
    await tester.pump();

    await tester.tap(find.text('ហាង'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('ស្វែងរកគ្រឿងបន្លាស់ កង់ បំពង់ស៊ីមាំង...'),
      findsOneWidget,
    );
    expect(find.text('តម្រង'), findsOneWidget);
    expect(find.text('តម្រៀប៖ លេចធ្លោ'), findsOneWidget);

    await tester.tap(find.text('តម្រៀប៖ លេចធ្លោ'));
    await tester.pumpAndSettle();
    final lowToHighOption = tester.widget<Text>(
      find.text('តម្លៃ៖ ពីទាបទៅខ្ពស់'),
    );
    expect(lowToHighOption.style?.color, AppColors.textPrimary);
  });

  testWidgets('Account tab opens the account screen instead of the cart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MotoCarApp()));
    await tester.pump();

    await tester.tap(find.text('គណនី'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(CartScreen), findsNothing);
  });

  testWidgets('Language selector updates the app language', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotoCarApp(),
      ),
    );
    await tester.pump();

    expect(find.text('ដើម'), findsOneWidget);
    expect(find.text('ធានាការត្រូវគ្នាយ៉ាងជាក់លាក់'), findsOneWidget);
    expect(find.text('ស្វែងរកគ្រឿងបន្លាស់ដែលត្រូវគ្នា'), findsOneWidget);
    container.read(localeProvider.notifier).setLanguageCode('en');
    await tester.pump();

    expect(container.read(localeProvider).languageCode, 'en');
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('PRECISION FITMENT GUARANTEED'), findsOneWidget);
    expect(find.text('Find Compatible Parts'), findsOneWidget);
    expect(find.text('ធានាការត្រូវគ្នាយ៉ាងជាក់លាក់'), findsNothing);

    final router = container.read(routerProvider);
    router.go(AppRoutes.garages);
    await tester.pumpAndSettle();
    expect(find.text('Partner Garages in Phnom Penh'), findsOneWidget);
    container.read(localeProvider.notifier).setLanguageCode('km');
    await tester.pump();
    expect(find.text('យានដ្ឋានដៃគូនៅភ្នំពេញ'), findsOneWidget);

    router.go(AppRoutes.account);
    await tester.pumpAndSettle();
    expect(find.text('ចូលប្រើ MotoCar'), findsOneWidget);
    expect(find.text('ជ្រើសរើសប្រភេទគណនី'), findsOneWidget);
    expect(find.text('អាសយដ្ឋានអ៊ីមែល'), findsOneWidget);
  });

  testWidgets('Garage filters and specialties follow the active theme', (
    WidgetTester tester,
  ) async {
    final themeNotifier = ThemeModeNotifier()..setThemeMode(ThemeMode.light);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [themeModeProvider.overrideWith((ref) => themeNotifier)],
        child: const MotoCarApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('យានដ្ឋាន'));
    await tester.pumpAndSettle();

    final colorScheme = Theme.of(
      tester.element(find.text('ទាំងអស់')),
    ).colorScheme;
    expect(
      tester.widget<Text>(find.text('ទាំងអស់')).style?.color,
      colorScheme.onPrimary,
    );
    expect(
      tester.widget<Text>(find.text('ដំឡើងបំពង់ស៊ីមាំង')).style?.color,
      colorScheme.onSurfaceVariant,
    );
  });

  testWidgets(
    'Unauthenticated user navigating to /cart redirects to /auth/login?redirect=/cart',
    (WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MotoCarApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify initial location is Home
      expect(find.text('MOTOCAR'), findsOneWidget);

      // Navigate to /cart
      final router = container.read(routerProvider);
      router.go(AppRoutes.cart);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Should redirect to the dedicated login route.
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets('Signing in unlocks the protected cart route', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotoCarApp(),
      ),
    );
    container.read(routerProvider).go('/auth/login?redirect=/cart');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byType(TextFormField).at(0), '12345678');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(container.read(isLoggedInProvider), isTrue);
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Registering unlocks the protected cart route', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotoCarApp(),
      ),
    );
    container.read(routerProvider).go('/auth/register?redirect=/cart');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byType(TextFormField).at(0), 'Test Customer');
    await tester.enterText(find.byType(TextFormField).at(1), '12345678');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(container.read(isLoggedInProvider), isTrue);
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.byType(RegisterScreen), findsNothing);
  });

  testWidgets('/auth/register opens the registration form', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotoCarApp(),
      ),
    );
    await tester.pump();

    container.read(routerProvider).go(AppRoutes.authRegister);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('/auth redirects to the login screen', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotoCarApp(),
      ),
    );
    await tester.pump();

    container.read(routerProvider).go(AppRoutes.auth);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('Shop search and sort filter providers compute correctly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final allProducts = container.read(allProductsProvider);
    expect(allProducts.isNotEmpty, isTrue);

    // Test search filter
    container.read(searchQueryProvider.notifier).state = 'Akrapovic';
    var filtered = container.read(filteredProductsProvider);
    expect(filtered.every((p) => p.brand == 'Akrapovic'), isTrue);

    // Test sort option price low to high
    container.read(searchQueryProvider.notifier).state = '';
    container.read(selectedCategoryProvider.notifier).state = 'All';
    container.read(fitmentOnlyFilterProvider.notifier).state = false;
    container.read(sortOptionProvider.notifier).state =
        SortOption.priceLowToHigh;

    filtered = container.read(filteredProductsProvider);
    for (int i = 0; i < filtered.length - 1; i++) {
      expect(filtered[i].price <= filtered[i + 1].price, isTrue);
    }
  });

  test('B2B Wholesale mode toggles pricing tier calculation', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(accountModeProvider), AccountMode.retailB2C);

    container.read(accountModeProvider.notifier).toggleMode();
    expect(container.read(accountModeProvider), AccountMode.wholesaleB2B);

    final product = container.read(allProductsProvider).first;
    expect(product.b2bPrice < product.price, isTrue);
  });
}
