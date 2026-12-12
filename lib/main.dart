import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/l10n/l10n.dart';
import 'core/l10n/app_localizations.dart';
import 'core/data/session_storage.dart';
import 'core/providers/account_mode_provider.dart' as mode_provider;
import 'core/providers/app_state.dart'
    show AccountMode, accountModeProvider, authTokenProvider, isLoggedInProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authToken = await readAuthToken();
  final savedMode = await readAccountMode();
  final isLoggedIn = authToken != null && authToken.trim().isNotEmpty;
  final isB2B = savedMode == 'b2b';
  runApp(
    ProviderScope(
      overrides: [
        authTokenProvider.overrideWith((ref) => isLoggedIn ? authToken : null),
        isLoggedInProvider.overrideWith((ref) => isLoggedIn),
        accountModeProvider.overrideWith(
          (ref) =>
              isB2B ? AccountMode.wholesaleB2B : AccountMode.retailB2C,
        ),
        mode_provider.accountModeProvider.overrideWith(
          (ref) => mode_provider.AccountModeNotifier(
            isB2B
                ? mode_provider.AccountMode.wholesaleB2B
                : mode_provider.AccountMode.retailB2C,
          ),
        ),
      ],
      child: const MotoCarApp(),
    ),
  );
}

class MotoCarApp extends ConsumerWidget {
  const MotoCarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider); // Defaults to ThemeMode.dark

    return MaterialApp.router(
      title: 'MotoCar Custom',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
