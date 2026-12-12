import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../../../core/providers/account_mode_provider.dart';

class AuthNotifier extends StateNotifier<UserProfile> {
  final Ref ref;

  AuthNotifier(this.ref)
    : super(
        UserProfile.guest().copyWith(
          accountMode: ref.read(accountModeProvider),
        ),
      ) {
    // Listen to accountModeProvider changes and synchronize user profile state
    ref.listen<AccountMode>(accountModeProvider, (prev, next) {
      if (state.accountMode != next) {
        state = state.copyWith(accountMode: next);
      }
    });
  }

  void signIn({
    required String email,
    required String name,
    AccountMode mode = AccountMode.retailB2C,
    String? companyName,
    String? taxId,
  }) {
    ref.read(accountModeProvider.notifier).setMode(mode);
    state = UserProfile(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      companyName: companyName,
      taxId: taxId,
      accountMode: mode,
      isAuthenticated: true,
    );
  }

  void signOut() {
    ref.read(accountModeProvider.notifier).setMode(AccountMode.retailB2C);
    state = UserProfile.guest();
  }

  void setUserMode(AccountMode mode) {
    ref.read(accountModeProvider.notifier).setMode(mode);
    state = state.copyWith(accountMode: mode);
  }

  void toggleUserMode() {
    ref.read(accountModeProvider.notifier).toggle();
    final newMode = state.accountMode == AccountMode.retailB2C
        ? AccountMode.wholesaleB2B
        : AccountMode.retailB2C;
    state = state.copyWith(accountMode: newMode);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserProfile>((ref) {
  return AuthNotifier(ref);
});

final isB2BProvider = Provider<bool>((ref) {
  return ref.watch(accountModeProvider) == AccountMode.wholesaleB2B;
});
