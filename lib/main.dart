import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/l10n/l10n.dart';
import 'core/l10n/app_localizations.dart';
import 'core/data/session_storage.dart';
import 'core/providers/app_state.dart'
    show authTokenProvider, isLoggedInProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authToken = await readAuthToken();
  runApp(
    ProviderScope(
      overrides: [
        authTokenProvider.overrideWith((ref) => authToken),
        isLoggedInProvider.overrideWith((ref) => authToken != null),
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
