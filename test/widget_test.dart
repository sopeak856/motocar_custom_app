import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/router/app_router.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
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

    await tester.tap(find.text('Shop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Search exhausts, brakes, coilovers...'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Sort: Featured'), findsOneWidget);

    await tester.tap(find.text('Sort: Featured'));
    await tester.pumpAndSettle();
    final lowToHighOption = tester.widget<Text>(
      find.text('Price: Low to High'),
    );
    expect(lowToHighOption.style?.color, AppColors.textPrimary);
  });

  testWidgets('Garage filters and specialties use readable dark colors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MotoCarApp()));
    await tester.pump();

    await tester.tap(find.text('Garages'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text('All')).style?.color,
      AppColors.obsidianBg,
    );
    expect(
      tester.widget<Text>(find.text('Exhaust Fitting')).style?.color,
      AppColors.textSecondary,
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
