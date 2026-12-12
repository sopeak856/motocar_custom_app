import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AccountMode {
  retailB2C, // Retail consumer customer
  wholesaleB2B, // Wholesale commercial / partner garage workshop
}

class AccountModeNotifier extends StateNotifier<AccountMode> {
  AccountModeNotifier([super.initial = AccountMode.retailB2C]);

  void toggle() {
    state = state == AccountMode.retailB2C
        ? AccountMode.wholesaleB2B
        : AccountMode.retailB2C;
  }

  void toggleMode() => toggle();

  void setMode(AccountMode mode) {
    state = mode;
  }
}

final accountModeProvider =
    StateNotifierProvider<AccountModeNotifier, AccountMode>((ref) {
  return AccountModeNotifier();
});

final isWholesaleB2BProvider = Provider<bool>((ref) {
  return ref.watch(accountModeProvider) == AccountMode.wholesaleB2B;
});

final isRetailB2CProvider = Provider<bool>((ref) {
  return ref.watch(accountModeProvider) == AccountMode.retailB2C;
});
