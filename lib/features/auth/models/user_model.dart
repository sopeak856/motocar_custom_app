import '../../../core/providers/account_mode_provider.dart';

// UserMode is an alias for AccountMode to maintain full compatibility
typedef UserMode = AccountMode;

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? companyName;
  final String? taxId;
  final AccountMode accountMode;
  final bool isAuthenticated;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.companyName,
    this.taxId,
    this.accountMode = AccountMode.retailB2C,
    this.isAuthenticated = false,
  });

  bool get isB2B => accountMode == AccountMode.wholesaleB2B;
  AccountMode get userMode => accountMode;

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? companyName,
    String? taxId,
    AccountMode? accountMode,
    bool? isAuthenticated,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      companyName: companyName ?? this.companyName,
      taxId: taxId ?? this.taxId,
      accountMode: accountMode ?? this.accountMode,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  factory UserProfile.guest() {
    return const UserProfile(
      id: 'guest',
      name: 'Guest Driver',
      email: '',
      accountMode: AccountMode.retailB2C,
      isAuthenticated: false,
    );
  }
}
