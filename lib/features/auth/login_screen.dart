import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_state.dart';
import '../../core/data/motocar_api.dart';
import '../../core/data/session_storage.dart';
import '../../core/theme/app_colors.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? redirectTo;

  const LoginScreen({super.key, this.redirectTo});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  AccountMode _selectedRole = AccountMode.retailB2C;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    try {
      final token = await ref
          .read(motocarApiProvider)
          .login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      await saveAuthToken(token);
      await saveAccountMode(
        _selectedRole == AccountMode.wholesaleB2B ? 'b2b' : 'b2c',
      );
      if (!mounted) return;
      ref.read(authTokenProvider.notifier).state = token;
      ref.read(accountModeProvider.notifier).state = _selectedRole;
      ref.read(isLoggedInProvider.notifier).state = true;
      context.go(widget.redirectTo ?? '/');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.obsidianBg,
        title: const Text('Sign In'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'WELCOME BACK',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Access Your Garage & Orders',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),

              // Retail vs. B2B Partner Toggle
              SegmentedButton<AccountMode>(
                segments: const [
                  ButtonSegment(
                    value: AccountMode.retailB2C,
                    icon: Icon(Icons.person_outline, size: 18),
                    label: Text('Retail Consumer'),
                  ),
                  ButtonSegment(
                    value: AccountMode.wholesaleB2B,
                    icon: Icon(Icons.build_outlined, size: 18),
                    label: Text('B2B Garage Partner'),
                  ),
                ],
                selected: {_selectedRole},
                onSelectionChanged: (val) =>
                    setState(() => _selectedRole = val.first),
              ),
              const SizedBox(height: 20),

              // Account email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || !v.trim().contains('@'))
                    ? 'Enter a valid email address'
                    : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Text(
                  _isSubmitting
                      ? 'Signing in...'
                      : _selectedRole == AccountMode.wholesaleB2B
                      ? 'Sign In as B2B Partner'
                      : 'Sign In',
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  final q = widget.redirectTo != null
                      ? '?redirect=${Uri.encodeComponent(widget.redirectTo!)}'
                      : '';
                  context.push('/auth/register$q');
                },
                child: const Text('New to MotoCar Custom? Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
