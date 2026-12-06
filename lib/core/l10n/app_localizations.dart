import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In km, this message translates to:
  /// **'ម៉ូតូខា ខាសស្ទឹម'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In km, this message translates to:
  /// **'ទំព័រដើម'**
  String get home;

  /// No description provided for @shop.
  ///
  /// In km, this message translates to:
  /// **'ហាងគ្រឿងបន្លាស់'**
  String get shop;

  /// No description provided for @garages.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដៃគូ'**
  String get garages;

  /// No description provided for @track.
  ///
  /// In km, this message translates to:
  /// **'តាមដានការកម្ម៉ង់'**
  String get track;

  /// No description provided for @cart.
  ///
  /// In km, this message translates to:
  /// **'កន្ត្រកទំនិញ'**
  String get cart;

  /// No description provided for @auth.
  ///
  /// In km, this message translates to:
  /// **'គណនី'**
  String get auth;

  /// No description provided for @garageFitment.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋាន & ការត្រូវគ្នា'**
  String get garageFitment;

  /// No description provided for @searchPlaceholder.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរកគ្រឿងបន្លាស់ កង់ បំពង់ស៊ីមាំង...'**
  String get searchPlaceholder;

  /// No description provided for @selectVehicle.
  ///
  /// In km, this message translates to:
  /// **'ជ្រើសរើសយានយន្តដើម្បីផ្ទៀងផ្ទាត់'**
  String get selectVehicle;

  /// No description provided for @guaranteedFit.
  ///
  /// In km, this message translates to:
  /// **'ត្រូវគ្នា ១០០%'**
  String get guaranteedFit;

  /// No description provided for @fitmentCertified.
  ///
  /// In km, this message translates to:
  /// **'ត្រូវគ្នាកម្រិតវិជ្ជាជីវៈ'**
  String get fitmentCertified;

  /// No description provided for @inStock.
  ///
  /// In km, this message translates to:
  /// **'មានក្នុងស្តុក'**
  String get inStock;

  /// No description provided for @universalFit.
  ///
  /// In km, this message translates to:
  /// **'ប្រើប្រាស់ទូទៅ'**
  String get universalFit;

  /// No description provided for @customAuto.
  ///
  /// In km, this message translates to:
  /// **'កែច្នៃយានយន្ត'**
  String get customAuto;

  /// No description provided for @addToCart.
  ///
  /// In km, this message translates to:
  /// **'ដាក់ចូលកន្ត្រក'**
  String get addToCart;

  /// No description provided for @checkout.
  ///
  /// In km, this message translates to:
  /// **'ទូទាត់ប្រាក់'**
  String get checkout;

  /// No description provided for @retailB2C.
  ///
  /// In km, this message translates to:
  /// **'អតិថិជនទូទៅ (B2C)'**
  String get retailB2C;

  /// No description provided for @wholesaleB2B.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដុំ (B2B)'**
  String get wholesaleB2B;

  /// No description provided for @activeFitment.
  ///
  /// In km, this message translates to:
  /// **'យានយន្តសកម្ម'**
  String get activeFitment;

  /// No description provided for @bookInstall.
  ///
  /// In km, this message translates to:
  /// **'កក់ការដំឡើង'**
  String get bookInstall;

  /// No description provided for @certifiedGarage.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានទទួលស្គាល់'**
  String get certifiedGarage;

  /// No description provided for @noVehicleSelected.
  ///
  /// In km, this message translates to:
  /// **'មិនទាន់ជ្រើសរើសយានយន្ត'**
  String get noVehicleSelected;

  /// No description provided for @totalAmount.
  ///
  /// In km, this message translates to:
  /// **'សរុបទឹកប្រាក់'**
  String get totalAmount;

  /// No description provided for @liveTracking.
  ///
  /// In km, this message translates to:
  /// **'តាមដានការតម្លើងផ្ទាល់'**
  String get liveTracking;

  /// No description provided for @khmer.
  ///
  /// In km, this message translates to:
  /// **'ភាសាខ្មែរ'**
  String get khmer;

  /// No description provided for @english.
  ///
  /// In km, this message translates to:
  /// **'អង់គ្លេស'**
  String get english;

  /// No description provided for @chinese.
  ///
  /// In km, this message translates to:
  /// **'ចិនសាមញ្ញ'**
  String get chinese;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
