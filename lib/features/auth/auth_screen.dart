import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/order_detail_sheet.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/account_mode_provider.dart';
import '../../core/providers/app_state.dart' as app_state
    show AccountMode, accountModeProvider, authTokenProvider, isLoggedInProvider;
import '../../core/data/motocar_api.dart';
import '../../core/data/session_storage.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';

class AuthScreen extends ConsumerStatefulWidget {
  final String? redirectPath;
  final int initialTabIndex;

  const AuthScreen({super.key, this.redirectPath, this.initialTabIndex = 0});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _accountScrollController = ScrollController();

  // Mode: 0 for Sign In, 1 for Register
  late int _authTabIndex;

  // Selected Role: B2C Retail Customer vs B2B Wholesale Business
  AccountMode _selectedRole = AccountMode.retailB2C;

  // Form Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // B2C Specific Controller
  final _vehicleController = TextEditingController();

  // B2B Specific Controllers
  final _companyController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _addressController = TextEditingController();
  final _bayCountController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _authTabIndex = widget.initialTabIndex;
  }

  @override
  void dispose() {
    _accountScrollController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _vehicleController.dispose();
    _companyController.dispose();
    _taxIdController.dispose();
    _addressController.dispose();
    _bayCountController.dispose();
    super.dispose();
  }

  void _scrollToWishlist() {
    if (!_accountScrollController.hasClients) return;
    _accountScrollController.animateTo(
      _accountScrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _handleSubmit() async {
    final isB2B = _selectedRole == AccountMode.wholesaleB2B;
    final l10n = AppLocalizations.of(context)!;

    if (_authTabIndex != 0) {
      final registrationIsValid =
          _nameController.text.trim().isNotEmpty &&
          _emailController.text.trim().contains('@') &&
          _phoneController.text.trim().length >= 8 &&
          _passwordController.text.isNotEmpty &&
          _passwordController.text == _confirmPasswordController.text &&
          (!isB2B || _companyController.text.trim().isNotEmpty);
      if (!registrationIsValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Check the required fields and confirm your password.',
            ),
          ),
        );
        return;
      }

      setState(() => _isSubmitting = true);
      try {
        final token = await ref
            .read(motocarApiProvider)
            .register(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              phone: _phoneController.text,
              password: _passwordController.text,
              passwordConfirmation: _confirmPasswordController.text,
              accountType: isB2B ? 'b2b' : 'b2c',
              vehicleInterest: isB2B ? null : _vehicleController.text.trim(),
              companyName: isB2B ? _companyController.text.trim() : null,
              taxId: isB2B ? _taxIdController.text.trim() : null,
              address: isB2B ? _addressController.text.trim() : null,
              serviceBays: isB2B ? _bayCountController.text.trim() : null,
            );
        if (!mounted) return;
        if (token != null) {
          await saveAuthToken(token);
          await saveAccountMode(isB2B ? 'b2b' : 'b2c');
          if (!mounted) return;
          ref.read(app_state.authTokenProvider.notifier).state = token;
          ref.read(accountModeProvider.notifier).setMode(_selectedRole);
          ref.read(app_state.accountModeProvider.notifier).state = isB2B
              ? app_state.AccountMode.wholesaleB2B
              : app_state.AccountMode.retailB2C;
          ref.read(app_state.isLoggedInProvider.notifier).state = true;
          _invalidateAccountData();
          context.go(widget.redirectPath ?? AppRoutes.account);
        } else {
          _passwordController.clear();
          _confirmPasswordController.clear();
          setState(() => _authTabIndex = 0);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created. Please sign in.')),
          );
        }
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    if (!_emailController.text.trim().contains('@') ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email address and password.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final token = await ref
          .read(motocarApiProvider)
          .login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      await saveAuthToken(token);
      await saveAccountMode(isB2B ? 'b2b' : 'b2c');
      if (!mounted) return;
      ref.read(app_state.authTokenProvider.notifier).state = token;
      ref.read(accountModeProvider.notifier).setMode(_selectedRole);
      ref.read(app_state.accountModeProvider.notifier).state = isB2B
          ? app_state.AccountMode.wholesaleB2B
          : app_state.AccountMode.retailB2C;
      _invalidateAccountData();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
    ref.read(app_state.isLoggedInProvider.notifier).state = true;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isB2B ? l10n.signedInB2b : l10n.signedInB2c),
        backgroundColor: isB2B
            ? Theme.of(context).primaryColor
            : Theme.of(context).primaryColor,
      ),
    );

    // If redirected from a protected route (e.g. /cart), return user to target
    if (widget.redirectPath != null && widget.redirectPath!.isNotEmpty) {
      context.go(widget.redirectPath!);
    } else {
      context.go(AppRoutes.account);
    }
  }

  void _invalidateAccountData() {
    ref.invalidate(accountProfileProvider);
    ref.invalidate(accountOrdersProvider);
    ref.invalidate(accountWishlistProvider);
    ref.read(wishlistActionProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final isAuthenticated =
        user.isAuthenticated || ref.watch(app_state.isLoggedInProvider);
    final apiProfile = isAuthenticated
        ? ref.watch(accountProfileProvider).valueOrNull
        : null;
    final apiUser = apiProfile == null ? null : _profileRecord(apiProfile);
    final profileName = user.isAuthenticated
        ? user.name
        : _profileName(apiUser) ?? AppLocalizations.of(context)!.motoCarMember;
    final profileEmail = user.isAuthenticated && user.email.isNotEmpty
        ? user.email
        : _firstApiValue(apiUser, const ['email', 'email_address']) ??
              AppLocalizations.of(context)!.signedInPhone;
    final isProtectedCartRedirect = widget.redirectPath == AppRoutes.cart;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isB2BSelected = _selectedRole == AccountMode.wholesaleB2B;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(isAuthenticated ? l10n.accountProfile : l10n.motoCarAccess),
        actions: [
          if (isAuthenticated)
            IconButton(
              tooltip: 'Go to wishlist',
              onPressed: _scrollToWishlist,
              icon: const Icon(Icons.favorite_border),
            ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _accountScrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // If already authenticated: show rich profile card
            if (isAuthenticated) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: user.isB2B
                            ? AppColors.electricCyan
                            : AppColors.racingOrange,
                        child: Icon(
                          user.isB2B
                              ? Icons.store_mall_directory_rounded
                              : Icons.person_rounded,
                          size: 40,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        profileName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profileEmail,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (user.companyName != null ||
                          _firstApiValue(apiUser, const ['company_name']) !=
                              null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${user.companyName ?? _firstApiValue(apiUser, const ['company_name'])} • Tax ID: ${user.taxId ?? _firstApiValue(apiUser, const ['tax_id']) ?? l10n.certified}',
                          style: const TextStyle(
                            color: AppColors.electricCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Active Mode Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: user.isB2B
                              ? AppColors.electricCyan.withValues(alpha: 0.15)
                              : AppColors.racingOrange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: user.isB2B
                                ? AppColors.electricCyan
                                : AppColors.racingOrange,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              user.isB2B
                                  ? Icons.verified
                                  : Icons.directions_car,
                              size: 16,
                              color: user.isB2B
                                  ? AppColors.electricCyan
                                  : AppColors.racingOrange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              user.isB2B
                                  ? l10n.activeB2bAccount
                                  : l10n.activeB2cAccount,
                              style: TextStyle(
                                color: user.isB2B
                                    ? AppColors.electricCyan
                                    : AppColors.racingOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: l10n.viewCartBuilds,
                        icon: Icons.shopping_cart,
                        onPressed: () => context.go(AppRoutes.cart),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          side: BorderSide(color: theme.dividerColor),
                        ),
                        icon: const Icon(Icons.sync_alt, size: 18),
                        label: Text(
                          user.isB2B
                              ? l10n.switchRetailMode
                              : l10n.switchWholesaleMode,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onPressed: () async {
                          ref.read(accountModeProvider.notifier).toggleMode();
                          final nextIsB2B =
                              ref.read(accountModeProvider) ==
                              AccountMode.wholesaleB2B;
                          ref.read(app_state.accountModeProvider.notifier).state =
                              nextIsB2B
                              ? app_state.AccountMode.wholesaleB2B
                              : app_state.AccountMode.retailB2C;
                          await saveAccountMode(nextIsB2B ? 'b2b' : 'b2c');
                        },
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: l10n.logOut,
                        isSecondary: true,
                        icon: Icons.logout,
                        onPressed: () async {
                          await clearAuthToken();
                          if (!mounted) return;
                          ref.read(authProvider.notifier).signOut();
                          ref.read(app_state.isLoggedInProvider.notifier).state =
                              false;
                          ref.read(app_state.authTokenProvider.notifier).state =
                              null;
                          ref.read(app_state.accountModeProvider.notifier).state =
                              app_state.AccountMode.retailB2C;
                          _invalidateAccountData();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _AccountApiSection(),
            ] else ...[
              // Protected Cart Notice if redirected from /cart
              if (isProtectedCartRedirect) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.racingOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.racingOrange.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: AppColors.racingOrange,
                        size: 22,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.cartSignInTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.racingOrange,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              l10n.cartSignInSubtitle,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // 1. Role Segmented Switcher (Retail Customer B2C vs Wholesale Business B2B)
              Text(
                l10n.selectAccountType,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  // B2C Retail Customer Option
                  Expanded(
                    child: InkWell(
                      onTap: () =>
                          setState(() => _selectedRole = AccountMode.retailB2C),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: !isB2BSelected
                              ? AppColors.racingOrange.withValues(alpha: 0.15)
                              : (isDark
                                    ? AppColors.surfaceElevated
                                    : AppColors.surfaceElevatedLight),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !isB2BSelected
                                ? AppColors.racingOrange
                                : theme.dividerColor,
                            width: !isB2BSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_car_rounded,
                              size: 24,
                              color: !isB2BSelected
                                  ? AppColors.racingOrange
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.retailEnthusiast,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: !isB2BSelected
                                    ? AppColors.racingOrange
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.carBikeOwners,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // B2B Wholesale Business Option
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(
                        () => _selectedRole = AccountMode.wholesaleB2B,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isB2BSelected
                              ? AppColors.electricCyan.withValues(alpha: 0.15)
                              : (isDark
                                    ? AppColors.surfaceElevated
                                    : AppColors.surfaceElevatedLight),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isB2BSelected
                                ? AppColors.electricCyan
                                : theme.dividerColor,
                            width: isB2BSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.store_mall_directory_rounded,
                              size: 24,
                              color: isB2BSelected
                                  ? AppColors.electricCyan
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.wholesaleTrade,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: isB2BSelected
                                    ? AppColors.electricCyan
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.garagesSpeedShops,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Role Value Proposition Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevated
                      : AppColors.surfaceElevatedLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isB2BSelected
                        ? AppColors.electricCyan.withValues(alpha: 0.3)
                        : AppColors.racingOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isB2BSelected
                          ? Icons.business_center
                          : Icons.verified_outlined,
                      size: 20,
                      color: isB2BSelected
                          ? AppColors.electricCyan
                          : AppColors.racingOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isB2BSelected
                            ? l10n.wholesaleBenefits
                            : l10n.retailBenefits,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: isB2BSelected
                              ? AppColors.electricCyan
                              : AppColors.racingOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 2. Tab Switcher: "Sign In" vs "Create Account"
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevated
                      : AppColors.surfaceElevatedLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authTabIndex = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _authTabIndex == 0
                                ? (isB2BSelected
                                      ? AppColors.electricCyan
                                      : AppColors.racingOrange)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.signIn,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: _authTabIndex == 0
                                  ? (isB2BSelected
                                        ? Colors.black
                                        : Colors.white)
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _authTabIndex = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _authTabIndex == 1
                                ? (isB2BSelected
                                      ? AppColors.electricCyan
                                      : AppColors.racingOrange)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isB2BSelected
                                ? l10n.registerGarage
                                : l10n.createAccount,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: _authTabIndex == 1
                                  ? (isB2BSelected
                                        ? Colors.black
                                        : Colors.white)
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3. Form Content (Sign In vs Register)
              if (_authTabIndex == 0) ...[
                // --- SIGN IN FORM ---
                AuthTextField(
                  controller: _emailController,
                  label: isB2BSelected
                      ? l10n.workshopBusinessEmail
                      : l10n.emailAddress,
                  hint: isB2BSelected ? l10n.workshopEmailHint : l10n.emailHint,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _passwordController,
                  label: l10n.password,
                  hint: l10n.enterPassword,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Password reset is not connected to the API yet.',
                            ),
                          ),
                        );
                      },
                      child: Text(
                        l10n.forgotPassword,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: isB2BSelected
                      ? l10n.signInTradePortal
                      : (isProtectedCartRedirect
                            ? l10n.signInContinueCart
                            : l10n.signInMotoCar),
                  icon: Icons.login,
                  onPressed: _isSubmitting ? null : _handleSubmit,
                ),
              ] else ...[
                // --- CREATE ACCOUNT / REGISTRATION FORM ---
                if (isB2BSelected) ...[
                  // B2B Specific Registration Fields
                  AuthTextField(
                    controller: _companyController,
                    label: l10n.workshopBusinessName,
                    hint: l10n.workshopNameHint,
                    prefixIcon: Icons.business_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _taxIdController,
                    label: l10n.taxPatentId,
                    hint: l10n.taxIdHint,
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _nameController,
                    label: l10n.authorizedContact,
                    hint: l10n.contactNameHint,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _emailController,
                    label: l10n.commercialEmail,
                    hint: l10n.commercialEmailHint,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _addressController,
                    label: l10n.workshopAddress,
                    hint: l10n.workshopAddressHint,
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _bayCountController,
                    label: l10n.serviceBayCapacity,
                    hint: l10n.bayCapacityHint,
                    prefixIcon: Icons.garage_outlined,
                  ),
                ] else ...[
                  // B2C Specific Registration Fields
                  AuthTextField(
                    controller: _nameController,
                    label: l10n.fullName,
                    hint: l10n.enterNameHint,
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _emailController,
                    label: l10n.emailAddress,
                    hint: l10n.emailHint,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _phoneController,
                    label: l10n.mobilePhone,
                    hint: '+855 12 345 678',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _vehicleController,
                    label: l10n.primaryVehicle,
                    hint: l10n.primaryVehicleHint,
                    prefixIcon: Icons.two_wheeler_outlined,
                  ),
                ],
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _passwordController,
                  label: l10n.password,
                  hint: l10n.minimumPasswordHint,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _confirmPasswordController,
                  label: l10n.confirmPassword,
                  hint: l10n.reenterPassword,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: isB2BSelected
                      ? l10n.submitWholesaleApplication
                      : l10n.createEnthusiastAccount,
                  icon: Icons.person_add_alt_1,
                  onPressed: _handleSubmit,
                ),
              ],

              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountApiSection extends ConsumerWidget {
  const _AccountApiSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProfileProvider);
    final orders = ref.watch(accountOrdersProvider);
    final wishlist = ref.watch(accountWishlistProvider);
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        _AccountProfileCard(
          value: profile,
          onRefresh: () => ref.invalidate(accountProfileProvider),
        ),
        const SizedBox(height: 12),
        _AccountListCard(
          title: 'Order history',
          icon: Icons.receipt_long_outlined,
          value: orders,
          onRefresh: () => ref.invalidate(accountOrdersProvider),
          itemTitle: (item) =>
              _firstApiValue(item, const [
                'order_number',
                'order_code',
                'id',
              ]) ??
              'Order',
          itemSubtitle: (item) {
            final status = _firstApiValue(item, const [
              'status',
              'order_status',
            ]);
            final rawTotal = _firstApiValue(item, const [
              'total',
              'total_amount',
            ]);
            final formattedTotal = rawTotal == null
                ? null
                : (rawTotal.startsWith('\$') ? rawTotal : '\$$rawTotal');
            return [status, formattedTotal].whereType<String>().join(' · ');
          },
          itemTrailing: (_) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.viewDetail ?? 'View Detail',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.racingOrange,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.racingOrange,
              ),
            ],
          ),
          onItemTap: (item) => showOrderDetailSheet(context, item),
        ),
        const SizedBox(height: 12),
        _AccountListCard(
          title: 'Wishlist',
          icon: Icons.favorite_border,
          value: wishlist,
          onRefresh: () => ref.invalidate(accountWishlistProvider),
          itemTitle: (item) {
            final product = item['product'];
            return _firstApiValue(
                  product is Map<String, dynamic> ? product : item,
                  const ['name', 'title', 'product_name'],
                ) ??
                'Saved product';
          },
          itemSubtitle: (item) {
            final product = item['product'];
            final record = product is Map<String, dynamic> ? product : item;
            return [
              _firstApiValue(record, const ['brand_name', 'brand']),
              _firstApiValue(record, const ['category_name', 'category']),
            ].whereType<String>().join(' · ');
          },
          itemTrailing: (_) => const Icon(Icons.chevron_right, size: 18),
          onItemTap: (item) {
            final product = item['product'];
            final record = product is Map<String, dynamic> ? product : item;
            final slug = _firstApiValue(record, const [
              'slug',
              'product_id',
              'id',
            ]);
            if (slug != null) {
              context.push(AppRoutes.productDetailPath(slug));
            }
          },
        ),
      ],
    );
  }

}

class _AccountProfileCard extends StatelessWidget {
  const _AccountProfileCard({required this.value, required this.onRefresh});

  final AsyncValue<Map<String, dynamic>> value;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.manage_accounts_outlined),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Account details',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh account details',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            value.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) =>
                  _ApiLoadError(message: error.toString(), onRetry: onRefresh),
              data: (response) {
                final record = _profileRecord(response);
                final fields = <String, String?>{
                  'Name': _profileName(record),
                  'Email': _firstApiValue(record, const [
                    'email',
                    'email_address',
                  ]),
                  'Phone': _firstApiValue(record, const [
                    'phone',
                    'mobile',
                    'phone_number',
                    'mobile_number',
                  ]),
                  'Account type': _firstApiValue(record, const [
                    'role',
                    'type',
                    'account_type',
                  ]),
                };
                final visibleFields = fields.entries
                    .where((entry) => entry.value != null)
                    .toList();
                if (visibleFields.isEmpty) {
                  return const Text('Account details are not available.');
                }
                return Column(
                  children: visibleFields
                      .map(
                        (entry) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(entry.key),
                          subtitle: Text(entry.value!),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountListCard extends StatelessWidget {
  const _AccountListCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.onRefresh,
    required this.itemTitle,
    required this.itemSubtitle,
    this.itemTrailing,
    this.onItemTap,
  });

  final String title;
  final IconData icon;
  final AsyncValue<List<Map<String, dynamic>>> value;
  final VoidCallback onRefresh;
  final String Function(Map<String, dynamic>) itemTitle;
  final String Function(Map<String, dynamic>) itemSubtitle;
  final Widget Function(Map<String, dynamic>)? itemTrailing;
  final void Function(Map<String, dynamic>)? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh $title',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            value.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) =>
                  _ApiLoadError(message: error.toString(), onRetry: onRefresh),
              data: (items) => items.isEmpty
                  ? Text('No ${title.toLowerCase()} yet.')
                  : Column(
                      children: items
                          .map(
                            (item) => ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              title: Text(
                                itemTitle(item),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: itemSubtitle(item).isEmpty
                                  ? null
                                  : Text(itemSubtitle(item)),
                              trailing: itemTrailing?.call(item),
                              onTap: onItemTap != null
                                  ? () => onItemTap!(item)
                                  : null,
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApiLoadError extends StatelessWidget {
  const _ApiLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    );
  }
}

String? _firstApiValue(Map<String, dynamic>? record, List<String> keys) {
  if (record == null) return null;
  for (final key in keys) {
    final value = record[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString();
    }
  }
  return null;
}

Map<String, dynamic> _profileRecord(Map<String, dynamic> response) {
  const identityKeys = [
    'name',
    'full_name',
    'first_name',
    'email',
    'email_address',
    'phone',
    'phone_number',
    'mobile',
    'mobile_number',
    'role',
    'account_type',
  ];

  Map<String, dynamic>? findRecord(
    Map<String, dynamic> value, [
    int depth = 0,
  ]) {
    if (depth > 6) return null;
    if (_firstApiValue(value, identityKeys) != null) return value;

    for (final key in const [
      'user',
      'customer',
      'profile',
      'account',
      'data',
      'result',
    ]) {
      final nested = value[key];
      if (nested is Map<String, dynamic>) {
        final record = findRecord(nested, depth + 1);
        if (record != null) return record;
      }
    }
    for (final nested in value.values) {
      if (nested is Map<String, dynamic>) {
        final record = findRecord(nested, depth + 1);
        if (record != null) return record;
      }
    }
    return null;
  }

  return findRecord(response) ?? response;
}

String? _profileName(Map<String, dynamic>? record) {
  final name = _firstApiValue(record, const [
    'name',
    'full_name',
    'fullName',
    'username',
  ]);
  if (name != null) return name;
  final firstName = _firstApiValue(record, const ['first_name', 'firstName']);
  final lastName = _firstApiValue(record, const ['last_name', 'lastName']);
  final combined = [firstName, lastName].whereType<String>().join(' ').trim();
  return combined.isEmpty ? null : combined;
}
