import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/session_storage.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../providers/account_mode_provider.dart' as mode_provider;
import '../providers/app_state.dart';
import '../theme/app_colors.dart';

class MainShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex || index == 4,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accountMode = ref.watch(accountModeProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final labels = switch (locale.languageCode) {
      'km' => const ['ដើម', 'ហាង', 'យានដ្ឋាន', 'តាមដាន', 'គណនី'],
      'zh' => const ['首页', '商城', '车库', '追踪', '账户'],
      _ => const ['Home', 'Shop', 'Garage', 'Track', 'Account'],
    };
    const icons = [
      Icons.home_outlined,
      Icons.storefront_outlined,
      Icons.build_outlined,
      Icons.local_shipping_outlined,
      Icons.person_outline,
    ];
    const selectedIcons = [
      Icons.home,
      Icons.storefront,
      Icons.build,
      Icons.local_shipping,
      Icons.person,
    ];
    final accessibleLabels = [
      l10n.home,
      l10n.shop,
      l10n.garages,
      l10n.track,
      l10n.auth,
    ];

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.cardSlate,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 32),
            SwitchListTile(
              title: Text(l10n.darkMode),
              value: themeMode == ThemeMode.dark,
              onChanged: (isDark) {
                ref.read(themeModeProvider.notifier).state = isDark
                    ? ThemeMode.dark
                    : ThemeMode.light;
              },
            ),
            SwitchListTile(
              title: Text(l10n.b2bGarageMode),
              subtitle: Text(
                accountMode == AccountMode.wholesaleB2B
                    ? l10n.wholesalePricingActive
                    : l10n.retailB2cMsrp,
              ),
              value: accountMode == AccountMode.wholesaleB2B,
              onChanged: (isB2B) async {
                ref.read(accountModeProvider.notifier).state = isB2B
                    ? AccountMode.wholesaleB2B
                    : AccountMode.retailB2C;
                ref
                    .read(mode_provider.accountModeProvider.notifier)
                    .setMode(
                      isB2B
                          ? mode_provider.AccountMode.wholesaleB2B
                          : mode_provider.AccountMode.retailB2C,
                    );
                await saveAccountMode(isB2B ? 'b2b' : 'b2c');
              },
            ),
            ListTile(title: Text(l10n.language)),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'km', label: Text('KH')),
                ButtonSegment(value: 'en', label: Text('EN')),
                ButtonSegment(value: 'zh', label: Text('ZH')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (codes) {
                ref.read(localeProvider.notifier).setLanguageCode(codes.first);
              },
            ),
          ],
        ),
      ),
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 4),
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(icons.length, (index) {
                final selected = navigationShell.currentIndex == index;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: accessibleLabels[index],
                    child: InkWell(
                      onTap: () => _onDestinationSelected(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 44,
                            height: 32,
                            decoration: BoxDecoration(
                              color: selected
                                  ? colorScheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              selected ? selectedIcons[index] : icons[index],
                              size: 21,
                              color: selected
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            labels[index],
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
