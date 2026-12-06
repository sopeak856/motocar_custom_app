import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class L10n {
  static const all = [
    Locale('km'), // Khmer (Default on MotoCar Custom web app)
    Locale('en'), // English
    Locale('zh'), // Simplified Chinese
  ];

  static String getLanguageName(String code) {
    switch (code) {
      case 'km':
        return 'ភាសាខ្មែរ (Khmer)';
      case 'zh':
        return '简体中文 (Chinese)';
      case 'en':
      default:
        return 'English';
    }
  }

  static String getLanguageFlag(String code) {
    switch (code) {
      case 'km':
        return '🇰🇭';
      case 'zh':
        return '🇨🇳';
      case 'en':
      default:
        return '🇺🇸';
    }
  }
}

class LocaleNotifier extends StateNotifier<Locale> {
  // Khmer (km) is the default language on the MotoCar Custom platform
  LocaleNotifier() : super(const Locale('km'));

  void setLocale(Locale locale) {
    if (L10n.all.contains(locale)) {
      state = locale;
    }
  }

  void setLanguageCode(String code) {
    final matching = L10n.all.firstWhere(
      (loc) => loc.languageCode == code,
      orElse: () => const Locale('km'),
    );
    state = matching;
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});
