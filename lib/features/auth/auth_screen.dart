import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'widgets/auth_text_field.dart';
import '../../core/providers/account_mode_provider.dart';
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
  // Mode: 0 for Sign In, 1 for Register
  late int _authTabIndex;

  // Selected Role: B2C Retail Customer vs B2B Wholesale Business
  AccountMode _selectedRole = AccountMode.retailB2C;

  // Form Controllers
  final _nameController = TextEditingController(text: 'Dara Samnang');
  final _emailController = TextEditingController(
    text: 'dara.customs@gmail.com',
  );
  final _phoneController = TextEditingController(text: '+855 12 888 999');
  final _passwordController = TextEditingController(text: '••••••••');
  final _confirmPasswordController = TextEditingController(text: '••••••••');

  // B2C Specific Controller
  final _vehicleController = TextEditingController(
    text: 'Honda CB650R Neo Sports',
  );

  // B2B Specific Controllers
  final _companyController = TextEditingController(
    text: 'Apex Precision Tuning Garage',
  );
  final _taxIdController = TextEditingController(text: 'KHM-TAX-2024-8891');
  final _addressController = TextEditingController(
    text: 'Street 598, Toul Kork, Phnom Penh',
  );
  final _bayCountController = TextEditingController(text: '4 Service Bays');

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _authTabIndex = widget.initialTabIndex;
  }

  @override
  void dispose() {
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

  void _fillDemoCredentials(AccountMode role) {
    setState(() {
      _selectedRole = role;
      if (role == AccountMode.retailB2C) {
        _nameController.text = 'Dara Samnang';
        _emailController.text = 'dara.customs@gmail.com';
        _phoneController.text = '+855 12 888 999';
        _vehicleController.text = 'Honda CB650R Neo Sports';
        _passwordController.text = 'password123';
      } else {
        _nameController.text = 'Vichet Sok (Workshop Director)';
        _emailController.text = 'vichet@apex-tuning.kh';
        _phoneController.text = '+855 23 881 992';
        _companyController.text = 'Apex Precision Tuning Garage';
        _taxIdController.text = 'KHM-TAX-2024-8891';
        _addressController.text = 'Street 598, Toul Kork, Phnom Penh';
        _bayCountController.text = '4 Service Bays';
        _passwordController.text = 'workshop2026';
      }
    });
  }

  void _handleSubmit() {
    final isB2B = _selectedRole == AccountMode.wholesaleB2B;

    ref
        .read(authProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          name: isB2B
              ? _nameController.text.trim()
              : _nameController.text.trim(),
          mode: _selectedRole,
          companyName: isB2B ? _companyController.text.trim() : null,
          taxId: isB2B ? _taxIdController.text.trim() : null,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isB2B
              ? 'Signed in as Verified Wholesale Garage Partner'
              : 'Signed in as Retail Enthusiast Driver',
        ),
        backgroundColor: isB2B
            ? Theme.of(context).primaryColor
            : Theme.of(context).primaryColor,
      ),
    );

    // If redirected from a protected route (e.g. /cart), return user to target
    if (widget.redirectPath != null && widget.redirectPath!.isNotEmpty) {
      context.go(widget.redirectPath!);
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final isProtectedCartRedirect = widget.redirectPath == AppRoutes.cart;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isB2BSelected = _selectedRole == AccountMode.wholesaleB2B;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          user.isAuthenticated ? 'Account Profile' : 'MotoCar Access',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // If already authenticated: show rich profile card
            if (user.isAuthenticated) ...[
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
                        user.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (user.companyName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${user.companyName} • Tax ID: ${user.taxId ?? "Verified"}',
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
                                  ? 'Active: B2B Wholesale Workshop Account'
                                  : 'Active: B2C Retail Enthusiast Account',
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
                        label: 'View Cart & Custom Builds',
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
                              ? 'Switch to Retail B2C Mode'
                              : 'Switch to Wholesale B2B Mode',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onPressed: () {
                          ref.read(accountModeProvider.notifier).toggleMode();
                        },
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Log Out',
                        isSecondary: true,
                        icon: Icons.logout,
                        onPressed: () {
                          ref.read(authProvider.notifier).signOut();
                        },
                      ),
                    ],
                  ),
                ),
              ),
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
                  child: const Row(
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
                              'Sign in to access your Cart',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.racingOrange,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Sign in or register to secure your saved garage fitments and checkout.',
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
              const Text(
                'Select Your Account Type',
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
                              'Retail Enthusiast',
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
                            const Text(
                              'Car & Bike Owners',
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
                              'Wholesale Trade',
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
                            const Text(
                              'Garages & Speed Shops',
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
                            ? 'Wholesale Benefits: Up to 25% trade discounts, Net-30 credit terms & priority air freight.'
                            : 'Retail Benefits: 100% Fitment Guarantee, certified garage installation & direct support.',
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
                            'Sign In',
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
                                ? 'Register Garage'
                                : 'Create Account',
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
                      ? 'Workshop Business Email'
                      : 'Email Address',
                  hint: isB2BSelected
                      ? 'garage@speedshop.kh'
                      : 'name@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _fillDemoCredentials(_selectedRole),
                      child: Text(
                        'Demo Quick-Fill (${isB2BSelected ? "B2B" : "B2C"})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isB2BSelected
                              ? AppColors.electricCyan
                              : AppColors.racingOrange,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password reset link sent!'),
                          ),
                        );
                      },
                      child: const Text(
                        'Forgot Password?',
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
                      ? 'Sign In to Trade Portal'
                      : (isProtectedCartRedirect
                            ? 'Sign In & Continue to Cart'
                            : 'Sign In to MotoCar'),
                  icon: Icons.login,
                  onPressed: _handleSubmit,
                ),
              ] else ...[
                // --- CREATE ACCOUNT / REGISTRATION FORM ---
                if (isB2BSelected) ...[
                  // B2B Specific Registration Fields
                  AuthTextField(
                    controller: _companyController,
                    label: 'Workshop / Business Name',
                    hint: 'e.g. Apex Precision Tuning Garage',
                    prefixIcon: Icons.business_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _taxIdController,
                    label: 'Commercial Tax Patent / ID',
                    hint: 'e.g. KHM-TAX-2024-8891',
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _nameController,
                    label: 'Authorized Contact Person',
                    hint: 'Owner or Lead Technician Name',
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _emailController,
                    label: 'Commercial Email Address',
                    hint: 'parts@yourgarage.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _addressController,
                    label: 'Workshop Physical Address',
                    hint: 'Street, District, City',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _bayCountController,
                    label: 'Service Bay Capacity',
                    hint: 'e.g. 4 Vehicle Bays + 1 Dyno Cell',
                    prefixIcon: Icons.garage_outlined,
                  ),
                ] else ...[
                  // B2C Specific Registration Fields
                  AuthTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    hint: 'Enter your name',
                    prefixIcon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'name@example.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _phoneController,
                    label: 'Mobile Phone',
                    hint: '+855 12 345 678',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  AuthTextField(
                    controller: _vehicleController,
                    label: 'Primary Vehicle Make/Model',
                    hint: 'e.g. Honda CB650R / Ford Raptor',
                    prefixIcon: Icons.two_wheeler_outlined,
                  ),
                ],
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Min. 8 characters',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: 'Re-enter password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: isB2BSelected
                      ? 'Submit Wholesale Partner Application'
                      : 'Create Enthusiast Account',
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
