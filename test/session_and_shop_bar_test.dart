import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocar_custom_app/core/data/session_storage.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/theme/app_theme.dart';
import 'package:motocar_custom_app/features/shop/data/product_repository.dart';
import 'package:motocar_custom_app/features/shop/shop_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('auth token and account mode persist until clearAuthToken is called', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await readAuthToken(), isNull);
    expect(await readAccountMode(), isNull);

    await saveAuthToken('persisted-jwt-token');
    await saveAccountMode('b2b');

    expect(await readAuthToken(), 'persisted-jwt-token');
    expect(await readAccountMode(), 'b2b');

    await clearAuthToken();

    expect(await readAuthToken(), isNull);
    expect(await readAccountMode(), isNull);
  });

  testWidgets('Shop filter and sort controls have matching 44px height', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(jsonEncode({'status': 'success', 'data': []}), 200);
    });
    final repo = ProductRepository(
      client: client,
      baseUri: Uri.parse('https://api.example.test/'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('km'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ShopScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final filterButtonFinder = find.ancestor(
      of: find.text('តម្រង'),
      matching: find.byType(OutlinedButton),
    );
    final sortContainerFinder = find.ancestor(
      of: find.byType(DropdownButton<ShopSortOption>),
      matching: find.byType(Container),
    );

    final filterSize = tester.getSize(filterButtonFinder);
    final sortSize = tester.getSize(sortContainerFinder.first);

    expect(filterSize.height, 44);
    expect(sortSize.height, 44);
    expect(filterSize.width, greaterThan(100));
    expect(sortSize.width, greaterThan(140));
  });
}
