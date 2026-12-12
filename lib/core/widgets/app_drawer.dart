import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/l10n/l10n.dart';
import 'package:motocar_custom_app/core/data/session_storage.dart'
    show saveAccountMode;
import 'package:motocar_custom_app/core/providers/account_mode_provider.dart';
import 'package:motocar_custom_app/core/providers/app_state.dart' as app_state
    show AccountMode, accountModeProvider, isLoggedInProvider;
import 'package:motocar_custom_app/core/data/motocar_api.dart'
    show accountProfileProvider;
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/core/theme/theme_provider.dart';
import 'package:motocar_custom_app/features/auth/providers/auth_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = ref.watch(isDarkThemeProvider);
    final accountMode = ref.watch(accountModeProvider);
    final isB2B = accountMode == AccountMode.wholesaleB2B;
    final currentLocale = ref.watch(localeProvider);
    final user = ref.watch(authProvider);
    final isAuthenticated =
        user.isAuthenticated || ref.watch(app_state.isLoggedInProvider);
    final apiProfile = isAuthenticated
        ? ref.watch(accountProfileProvider).valueOrNull
        : null;
    final displayName = user.isAuthenticated
        ? user.name
        : _apiProfileName(apiProfile) ?? (isAuthenticated ? 'MotoCar Member' : 'Guest Driver');

    return Drawer(
      backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
      child: SafeArea(
        child: Column(
          children: [
            // Header Profile & Brand
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.dividerColor)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'MOTOCAR',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.electricCyan.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: const Text(
                                'CUSTOM',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.electricCyan,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.textSecondary
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Settings & Quick Actions
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  // --- SECTION 1: ACCOUNT MODE (B2C / B2B) ---
                  _buildSectionHeader('CUSTOMER / WORKSHOP MODE'),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceElevated
                            : AppColors.surfaceElevatedLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isB2B
                                        ? Icons.business_center
                                        : Icons.person,
                                    size: 18,
                                    color: isB2B
                                        ? AppColors.electricCyan
                                        : AppColors.racingOrange,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isB2B
                                        ? 'B2B Garage Wholesale'
                                        : 'B2C Retail Customer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Switch(
                                value: isB2B,
                                activeThumbColor: AppColors.electricCyan,
                                onChanged: (val) async {
                                  ref
                                      .read(accountModeProvider.notifier)
                                      .setMode(
                                        val
                                            ? AccountMode.wholesaleB2B
                                            : AccountMode.retailB2C,
                                      );
                                  ref
                                      .read(
                                        app_state.accountModeProvider.notifier,
                                      )
                                      .state = val
                                      ? app_state.AccountMode.wholesaleB2B
                                      : app_state.AccountMode.retailB2C;
                                  await saveAccountMode(val ? 'b2b' : 'b2c');
                                },
                              ),
                            ],
                          ),
                          Text(
                            isB2B
                                ? 'Unlocks wholesale trade pricing and bulk invoice terms.'
                                : 'Standard retail parts and individual driver pricing.',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppColors.textMuted
                                  : AppColors.textMutedLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // --- SECTION 2: APPEARANCE & THEME ---
                  _buildSectionHeader('APPEARANCE'),
                  ListTile(
                    leading: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: isDark ? AppColors.racingOrange : AppColors.amber,
                    ),
                    title: const Text(
                      'Dark Mode Palette',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      isDark
                          ? 'Obsidian (#070A10) Dark Mode'
                          : 'Clean Slate Light Mode',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.textMutedLight,
                      ),
                    ),
                    trailing: Switch(
                      value: isDark,
                      activeThumbColor: AppColors.racingOrange,
                      onChanged: (val) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // --- SECTION 3: LANGUAGE / LOCALIZATION (KH / EN / ZH) ---
                  _buildSectionHeader(AppLocalizations.of(context)!.language),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        _buildLangChip(
                          ref: ref,
                          code: 'km',
                          flag: '🇰🇭',
                          label: 'ខ្មែរ',
                          isSelected: currentLocale.languageCode == 'km',
                          isDark: isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildLangChip(
                          ref: ref,
                          code: 'en',
                          flag: '🇺🇸',
                          label: 'EN',
                          isSelected: currentLocale.languageCode == 'en',
                          isDark: isDark,
                        ),
                        const SizedBox(width: 8),
                        _buildLangChip(
                          ref: ref,
                          code: 'zh',
                          flag: '🇨🇳',
                          label: '中文',
                          isSelected: currentLocale.languageCode == 'zh',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: theme.dividerColor),

                  // --- SECTION 4: QUICK NAVIGATION ---
                  _buildSectionHeader('SHORTCUTS'),
                  ListTile(
                    leading: const Icon(
                      Icons.garage_outlined,
                      color: AppColors.electricCyan,
                    ),
                    title: const Text(
                      'Saved Garage Vehicles',
                      style: TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.garageFitment);
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.track_changes_outlined,
                      color: AppColors.racingOrange,
                    ),
                    title: const Text(
                      'Live Custom Build Tracking',
                      style: TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      context.go(AppRoutes.track);
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.emerald,
                    ),
                    title: const Text(
                      'Performance Shop',
                      style: TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      context.go(AppRoutes.shop);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(
                      isAuthenticated
                          ? 'Account Profile'
                          : 'Sign In / Register',
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      context.go(
                        isAuthenticated ? AppRoutes.account : AppRoutes.auth,
                      );
                    },
                  ),
                ],
              ),
            ),

            // Footer Version
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'MotoCar Custom Mobile v1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark
                      ? AppColors.textMuted
                      : AppColors.textMutedLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildLangChip({
    required WidgetRef ref,
    required String code,
    required String flag,
    required String label,
    required bool isSelected,
    required bool isDark,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(localeProvider.notifier).setLanguageCode(code);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.racingOrange
                : (isDark
                      ? AppColors.surfaceElevated
                      : AppColors.surfaceElevatedLight),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.racingOrange : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(flag, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                            ? AppColors.textSecondary
                            : AppColors.textSecondaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _apiProfileName(Map<String, dynamic>? response) {
  if (response == null) return null;
  for (final key in const ['name', 'full_name', 'fullName', 'username']) {
    final value = response[key]?.toString().trim();
    if (value != null && value.isNotEmpty) return value;
  }
  final first = response['first_name'] ?? response['firstName'];
  final last = response['last_name'] ?? response['lastName'];
  final combined = [first, last]
      .where((value) => value != null && value.toString().trim().isNotEmpty)
      .join(' ')
      .trim();
  if (combined.isNotEmpty) return combined;
  for (final key in const ['user', 'customer', 'profile', 'account', 'data', 'result']) {
    final nested = response[key];
    if (nested is Map<String, dynamic>) {
      final name = _apiProfileName(nested);
      if (name != null) return name;
    }
  }
  return null;
}

