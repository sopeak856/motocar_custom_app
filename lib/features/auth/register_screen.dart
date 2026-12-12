import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/motocar_api.dart';
import '../../core/data/session_storage.dart';
import '../../core/providers/app_state.dart';
import '../../core/theme/app_colors.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? redirectTo;

  const RegisterScreen({super.key, this.redirectTo});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _workshopController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  AccountMode _selectedRole = AccountMode.retailB2C;
  String _vehicleInterest = 'Both';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _workshopController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isB2B = _selectedRole == AccountMode.wholesaleB2B;
    setState(() => _isSubmitting = true);
    try {
      final token = await ref
          .read(motocarApiProvider)
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _passwordController.text,
            accountType: isB2B ? 'b2b' : 'b2c',
            vehicleInterest: isB2B ? null : _vehicleInterest,
            companyName: isB2B ? _workshopController.text.trim() : null,
          );
      if (!mounted) return;
      if (token != null && token.isNotEmpty) {
        await saveAuthToken(token);
        await saveAccountMode(isB2B ? 'b2b' : 'b2c');
        if (!mounted) return;
        ref.read(authTokenProvider.notifier).state = token;
        ref.read(accountModeProvider.notifier).state = _selectedRole;
        ref.read(isLoggedInProvider.notifier).state = true;
        context.go(widget.redirectTo ?? '/');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created. Please sign in.')),
        );
        final q = widget.redirectTo != null
            ? '?redirect=${Uri.encodeComponent(widget.redirectTo!)}'
            : '';
        context.go('/auth/login$q');
      }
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
    final isB2B = _selectedRole == AccountMode.wholesaleB2B;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.obsidianBg,
        title: const Text('Create Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<AccountMode>(
                segments: const [
                  ButtonSegment(
                    value: AccountMode.retailB2C,
                    label: Text('Retail Consumer'),
                  ),
                  ButtonSegment(
                    value: AccountMode.wholesaleB2B,
                    label: Text('B2B Garage Partner'),
                  ),
                ],
                selected: {_selectedRole},
                onSelectionChanged: (val) =>
                    setState(() => _selectedRole = val.first),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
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
              if (isB2B) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _workshopController,
                  decoration: const InputDecoration(
                    labelText: 'Workshop / Garage Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (isB2B && (v == null || v.trim().isEmpty))
                      ? 'Workshop name is required for B2B accounts'
                      : null,
                ),
              ],
              const SizedBox(height: 14),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixText: '+855 ',
                  hintText: '12 345 678',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 8)
                    ? 'Enter a valid Cambodia phone number'
                    : null,
              ),
              const SizedBox(height: 16),

              const Text(
                'Primary Vehicle Interest',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Motorcycle', label: Text('Motorcycle')),
                  ButtonSegment(value: 'Car & 4x4', label: Text('Car & 4x4')),
                  ButtonSegment(value: 'Both', label: Text('Both')),
                ],
                selected: {_vehicleInterest},
                onSelectionChanged: (val) =>
                    setState(() => _vehicleInterest = val.first),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: _isSubmitting ? null : _register,
                child: Text(
                  _isSubmitting
                      ? 'Creating Account...'
                      : isB2B
                      ? 'Apply for B2B Partner Account'
                      : 'Create Account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
