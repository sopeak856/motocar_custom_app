import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_state.dart';
import '../theme/app_colors.dart';

class MainShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accountMode = ref.watch(accountModeProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.cardSlate,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 32),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: themeMode == ThemeMode.dark,
              onChanged: (isDark) {
                ref.read(themeModeProvider.notifier).state = isDark
                    ? ThemeMode.dark
                    : ThemeMode.light;
              },
            ),
            SwitchListTile(
              title: const Text('B2B Garage Mode'),
              subtitle: Text(
                accountMode == AccountMode.wholesaleB2B
                    ? 'Wholesale Pricing Active'
                    : 'Retail B2C MSRP',
              ),
              value: accountMode == AccountMode.wholesaleB2B,
              onChanged: (isB2B) {
                ref.read(accountModeProvider.notifier).state = isB2B
                    ? AccountMode.wholesaleB2B
                    : AccountMode.retailB2C;
              },
            ),
            const ListTile(title: Text('Language')),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'km', label: Text('KH')),
                ButtonSegment(value: 'en', label: Text('EN')),
                ButtonSegment(value: 'zh', label: Text('ZH')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (codes) {
                ref.read(localeProvider.notifier).state = Locale(codes.first);
              },
            ),
          ],
        ),
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            label: 'Garages',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Track',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
