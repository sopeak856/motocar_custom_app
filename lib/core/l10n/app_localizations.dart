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

  /// No description provided for @language.
  ///
  /// In km, this message translates to:
  /// **'ភាសា'**
  String get language;

  /// No description provided for @homeMenuTooltip.
  ///
  /// In km, this message translates to:
  /// **'បើកម៉ឺនុយ និងការកំណត់'**
  String get homeMenuTooltip;

  /// No description provided for @searchPartsTooltip.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរកគ្រឿងបន្លាស់'**
  String get searchPartsTooltip;

  /// No description provided for @cartTooltip.
  ///
  /// In km, this message translates to:
  /// **'កន្ត្រកទំនិញ'**
  String get cartTooltip;

  /// No description provided for @fitmentBadge.
  ///
  /// In km, this message translates to:
  /// **'ធានាការត្រូវគ្នាយ៉ាងជាក់លាក់'**
  String get fitmentBadge;

  /// No description provided for @heroHeadline.
  ///
  /// In km, this message translates to:
  /// **'គ្រឿងបន្លាស់សមត្ថភាពខ្ពស់\nរចនាតាមតម្រូវការរបស់អ្នក'**
  String get heroHeadline;

  /// No description provided for @heroDescription.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរកបំពង់ស៊ីមាំង កង់ ហ្វ្រាំង និងប្រព័ន្ធជើងក្រោមដែលបានផ្ទៀងផ្ទាត់ ១០០٪។'**
  String get heroDescription;

  /// No description provided for @allVehicles.
  ///
  /// In km, this message translates to:
  /// **'ទាំងអស់'**
  String get allVehicles;

  /// No description provided for @bikes.
  ///
  /// In km, this message translates to:
  /// **'ម៉ូតូ'**
  String get bikes;

  /// No description provided for @cars.
  ///
  /// In km, this message translates to:
  /// **'រថយន្ត'**
  String get cars;

  /// No description provided for @fourByFour.
  ///
  /// In km, this message translates to:
  /// **'៤x៤'**
  String get fourByFour;

  /// No description provided for @make.
  ///
  /// In km, this message translates to:
  /// **'ម៉ាក'**
  String get make;

  /// No description provided for @allMakes.
  ///
  /// In km, this message translates to:
  /// **'គ្រប់ម៉ាក'**
  String get allMakes;

  /// No description provided for @year.
  ///
  /// In km, this message translates to:
  /// **'ឆ្នាំ'**
  String get year;

  /// No description provided for @modelTrim.
  ///
  /// In km, this message translates to:
  /// **'ម៉ូដែល / កំណែ'**
  String get modelTrim;

  /// No description provided for @modelExample.
  ///
  /// In km, this message translates to:
  /// **'ឧ. CB650R, Ranger Raptor, Supra'**
  String get modelExample;

  /// No description provided for @findCompatibleParts.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរកគ្រឿងបន្លាស់ដែលត្រូវគ្នា'**
  String get findCompatibleParts;

  /// No description provided for @verifiedParts.
  ///
  /// In km, this message translates to:
  /// **'គ្រឿងបន្លាស់បានផ្ទៀងផ្ទាត់'**
  String get verifiedParts;

  /// No description provided for @genuineBrands.
  ///
  /// In km, this message translates to:
  /// **'ម៉ាកដើម'**
  String get genuineBrands;

  /// No description provided for @partnerGaragesStat.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដៃគូ'**
  String get partnerGaragesStat;

  /// No description provided for @cambodiaWide.
  ///
  /// In km, this message translates to:
  /// **'ទូទាំងប្រទេសកម្ពុជា'**
  String get cambodiaWide;

  /// No description provided for @boltOnFit.
  ///
  /// In km, this message translates to:
  /// **'ដំឡើងបានភ្លាម'**
  String get boltOnFit;

  /// No description provided for @guaranteed.
  ///
  /// In km, this message translates to:
  /// **'ធានា'**
  String get guaranteed;

  /// No description provided for @shopTuningCategory.
  ///
  /// In km, this message translates to:
  /// **'ទិញតាមប្រភេទកែច្នៃ'**
  String get shopTuningCategory;

  /// No description provided for @viewAll.
  ///
  /// In km, this message translates to:
  /// **'មើលទាំងអស់'**
  String get viewAll;

  /// No description provided for @topRatedPerformanceParts.
  ///
  /// In km, this message translates to:
  /// **'គ្រឿងបន្លាស់សមត្ថភាពខ្ពស់ពេញនិយម'**
  String get topRatedPerformanceParts;

  /// No description provided for @certifiedPartnerGarages.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដៃគូដែលបានទទួលស្គាល់'**
  String get certifiedPartnerGarages;

  /// No description provided for @allGarages.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានទាំងអស់'**
  String get allGarages;

  /// No description provided for @noProductsAvailable.
  ///
  /// In km, this message translates to:
  /// **'មិនមានផលិតផលទេ។'**
  String get noProductsAvailable;

  /// No description provided for @unableToLoadProducts.
  ///
  /// In km, this message translates to:
  /// **'មិនអាចផ្ទុកផលិតផលបានទេ៖ {error}'**
  String unableToLoadProducts(String error);

  /// No description provided for @retry.
  ///
  /// In km, this message translates to:
  /// **'ព្យាយាមម្ដងទៀត'**
  String get retry;

  /// No description provided for @bookingInquirySent.
  ///
  /// In km, this message translates to:
  /// **'បានផ្ញើសំណើកក់ទៅ {garage}'**
  String bookingInquirySent(String garage);

  /// No description provided for @exhaustSystems.
  ///
  /// In km, this message translates to:
  /// **'ប្រព័ន្ធបំពង់ស៊ីមាំង'**
  String get exhaustSystems;

  /// No description provided for @forgedWheels.
  ///
  /// In km, this message translates to:
  /// **'កង់បង្កើតដោយការច្នៃ'**
  String get forgedWheels;

  /// No description provided for @coiloversAndBags.
  ///
  /// In km, this message translates to:
  /// **'ប្រព័ន្ធស៊ុបផិនសិន'**
  String get coiloversAndBags;

  /// No description provided for @bigBrakeKits.
  ///
  /// In km, this message translates to:
  /// **'ឈុតហ្វ្រាំងធំ'**
  String get bigBrakeKits;

  /// No description provided for @aeroAndCarbon.
  ///
  /// In km, this message translates to:
  /// **'អេរ៉ូ និងកាបូន'**
  String get aeroAndCarbon;

  /// No description provided for @b2bWholesaleWorkshops.
  ///
  /// In km, this message translates to:
  /// **'លក់ដុំ B2B និងសម្រាប់យានដ្ឋាន'**
  String get b2bWholesaleWorkshops;

  /// No description provided for @garageOwnerQuestion.
  ///
  /// In km, this message translates to:
  /// **'តើអ្នកជាម្ចាស់យានដ្ឋាន ជាងកែច្នៃ ឬអ្នកចែកចាយមែនទេ?'**
  String get garageOwnerQuestion;

  /// No description provided for @b2bDescription.
  ///
  /// In km, this message translates to:
  /// **'ទទួលបានតម្លៃពាណិជ្ជកម្ម ការបញ្ចេញទំនិញគយលឿនពីជប៉ុន/អាល្លឺម៉ង់ និងការបែងចែកគ្រឿងបន្លាស់ដោយផ្ទាល់។'**
  String get b2bDescription;

  /// No description provided for @wholesaleDiscount.
  ///
  /// In km, this message translates to:
  /// **'បញ្ចុះតម្លៃលក់ដុំរហូតដល់ ២៥% ពីតម្លៃរាយ'**
  String get wholesaleDiscount;

  /// No description provided for @consolidatedFreight.
  ///
  /// In km, this message translates to:
  /// **'ដឹកជញ្ជូនតាមអាកាស និងសមុទ្រមកភ្នំពេញ'**
  String get consolidatedFreight;

  /// No description provided for @dedicatedSupport.
  ///
  /// In km, this message translates to:
  /// **'ជំនួយបច្ចេកទេស និងធានាការត្រូវគ្នា'**
  String get dedicatedSupport;

  /// No description provided for @b2bWholesaleActive.
  ///
  /// In km, this message translates to:
  /// **'បានបើករបៀបលក់ដុំ B2B'**
  String get b2bWholesaleActive;

  /// No description provided for @switchToWholesale.
  ///
  /// In km, this message translates to:
  /// **'ប្ដូរទៅរបៀបលក់ដុំ B2B'**
  String get switchToWholesale;

  /// No description provided for @b2bActivatedMessage.
  ///
  /// In km, this message translates to:
  /// **'បានបើករបៀបលក់ដុំ B2B! ឥឡូវនេះអាចមើលតម្លៃដៃគូបាន។'**
  String get b2bActivatedMessage;

  /// No description provided for @retailModeMessage.
  ///
  /// In km, this message translates to:
  /// **'បានប្ដូរត្រឡប់ទៅរបៀបលក់រាយ B2C។'**
  String get retailModeMessage;

  /// No description provided for @darkMode.
  ///
  /// In km, this message translates to:
  /// **'របៀបងងឹត'**
  String get darkMode;

  /// No description provided for @b2bGarageMode.
  ///
  /// In km, this message translates to:
  /// **'របៀបយានដ្ឋាន B2B'**
  String get b2bGarageMode;

  /// No description provided for @wholesalePricingActive.
  ///
  /// In km, this message translates to:
  /// **'កំពុងប្រើតម្លៃលក់ដុំ'**
  String get wholesalePricingActive;

  /// No description provided for @retailB2cMsrp.
  ///
  /// In km, this message translates to:
  /// **'តម្លៃរាយ B2C'**
  String get retailB2cMsrp;

  /// No description provided for @filters.
  ///
  /// In km, this message translates to:
  /// **'តម្រង'**
  String get filters;

  /// No description provided for @filtersCount.
  ///
  /// In km, this message translates to:
  /// **'តម្រង ({count})'**
  String filtersCount(int count);

  /// No description provided for @sortFeatured.
  ///
  /// In km, this message translates to:
  /// **'តម្រៀប៖ លេចធ្លោ'**
  String get sortFeatured;

  /// No description provided for @priceLowToHigh.
  ///
  /// In km, this message translates to:
  /// **'តម្លៃ៖ ពីទាបទៅខ្ពស់'**
  String get priceLowToHigh;

  /// No description provided for @priceHighToLow.
  ///
  /// In km, this message translates to:
  /// **'តម្លៃ៖ ពីខ្ពស់ទៅទាប'**
  String get priceHighToLow;

  /// No description provided for @topRated.
  ///
  /// In km, this message translates to:
  /// **'វាយតម្លៃខ្ពស់'**
  String get topRated;

  /// No description provided for @noMatchingParts.
  ///
  /// In km, this message translates to:
  /// **'រកមិនឃើញគ្រឿងបន្លាស់ដែលត្រូវគ្នាទេ'**
  String get noMatchingParts;

  /// No description provided for @resetFilters.
  ///
  /// In km, this message translates to:
  /// **'កំណត់តម្រងឡើងវិញ'**
  String get resetFilters;

  /// No description provided for @filterParts.
  ///
  /// In km, this message translates to:
  /// **'តម្រងគ្រឿងបន្លាស់'**
  String get filterParts;

  /// No description provided for @clearAll.
  ///
  /// In km, this message translates to:
  /// **'សម្អាតទាំងអស់'**
  String get clearAll;

  /// No description provided for @categories.
  ///
  /// In km, this message translates to:
  /// **'ប្រភេទ'**
  String get categories;

  /// No description provided for @brands.
  ///
  /// In km, this message translates to:
  /// **'ម៉ាក'**
  String get brands;

  /// No description provided for @applyFilters.
  ///
  /// In km, this message translates to:
  /// **'អនុវត្តតម្រង'**
  String get applyFilters;

  /// No description provided for @accountProfile.
  ///
  /// In km, this message translates to:
  /// **'ប្រវត្តិរូបគណនី'**
  String get accountProfile;

  /// No description provided for @motoCarAccess.
  ///
  /// In km, this message translates to:
  /// **'ចូលប្រើ MotoCar'**
  String get motoCarAccess;

  /// No description provided for @motoCarMember.
  ///
  /// In km, this message translates to:
  /// **'សមាជិក MotoCar'**
  String get motoCarMember;

  /// No description provided for @signedInPhone.
  ///
  /// In km, this message translates to:
  /// **'បានចូលដោយប្រើលេខទូរស័ព្ទរបស់អ្នក'**
  String get signedInPhone;

  /// No description provided for @activeB2bAccount.
  ///
  /// In km, this message translates to:
  /// **'កំពុងប្រើ៖ គណនីយានដ្ឋានលក់ដុំ B2B'**
  String get activeB2bAccount;

  /// No description provided for @activeB2cAccount.
  ///
  /// In km, this message translates to:
  /// **'កំពុងប្រើ៖ គណនីអតិថិជនរាយ B2C'**
  String get activeB2cAccount;

  /// No description provided for @viewCartBuilds.
  ///
  /// In km, this message translates to:
  /// **'មើលកន្ត្រក និងគម្រោងកែច្នៃ'**
  String get viewCartBuilds;

  /// No description provided for @switchRetailMode.
  ///
  /// In km, this message translates to:
  /// **'ប្ដូរទៅរបៀបលក់រាយ B2C'**
  String get switchRetailMode;

  /// No description provided for @switchWholesaleMode.
  ///
  /// In km, this message translates to:
  /// **'ប្ដូរទៅរបៀបលក់ដុំ B2B'**
  String get switchWholesaleMode;

  /// No description provided for @logOut.
  ///
  /// In km, this message translates to:
  /// **'ចាកចេញ'**
  String get logOut;

  /// No description provided for @cartSignInTitle.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនីដើម្បីមើលកន្ត្រក'**
  String get cartSignInTitle;

  /// No description provided for @cartSignInSubtitle.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនី ឬបង្កើតគណនី ដើម្បីរក្សាទុកការផ្គូផ្គងយានយន្ត និងបន្តទូទាត់។'**
  String get cartSignInSubtitle;

  /// No description provided for @selectAccountType.
  ///
  /// In km, this message translates to:
  /// **'ជ្រើសរើសប្រភេទគណនី'**
  String get selectAccountType;

  /// No description provided for @retailEnthusiast.
  ///
  /// In km, this message translates to:
  /// **'អ្នកចូលចិត្តយានយន្ត'**
  String get retailEnthusiast;

  /// No description provided for @carBikeOwners.
  ///
  /// In km, this message translates to:
  /// **'ម្ចាស់រថយន្ត និងម៉ូតូ'**
  String get carBikeOwners;

  /// No description provided for @wholesaleTrade.
  ///
  /// In km, this message translates to:
  /// **'ពាណិជ្ជកម្មលក់ដុំ'**
  String get wholesaleTrade;

  /// No description provided for @garagesSpeedShops.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋាន និងហាងកែច្នៃ'**
  String get garagesSpeedShops;

  /// No description provided for @wholesaleBenefits.
  ///
  /// In km, this message translates to:
  /// **'អត្ថប្រយោជន៍លក់ដុំ៖ បញ្ចុះតម្លៃរហូតដល់ ២៥% ឥណទាន ៣០ ថ្ងៃ និងដឹកជញ្ជូនតាមអាកាសអាទិភាព។'**
  String get wholesaleBenefits;

  /// No description provided for @retailBenefits.
  ///
  /// In km, this message translates to:
  /// **'អត្ថប្រយោជន៍អតិថិជន៖ ធានាការត្រូវគ្នា ១០០% ដំឡើងនៅយានដ្ឋានដែលទទួលស្គាល់ និងមានជំនួយផ្ទាល់។'**
  String get retailBenefits;

  /// No description provided for @signIn.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនី'**
  String get signIn;

  /// No description provided for @registerGarage.
  ///
  /// In km, this message translates to:
  /// **'ចុះឈ្មោះយានដ្ឋាន'**
  String get registerGarage;

  /// No description provided for @createAccount.
  ///
  /// In km, this message translates to:
  /// **'បង្កើតគណនី'**
  String get createAccount;

  /// No description provided for @workshopBusinessEmail.
  ///
  /// In km, this message translates to:
  /// **'អ៊ីមែលអាជីវកម្មយានដ្ឋាន'**
  String get workshopBusinessEmail;

  /// No description provided for @emailAddress.
  ///
  /// In km, this message translates to:
  /// **'អាសយដ្ឋានអ៊ីមែល'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In km, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @workshopEmailHint.
  ///
  /// In km, this message translates to:
  /// **'garage@speedshop.kh'**
  String get workshopEmailHint;

  /// No description provided for @password.
  ///
  /// In km, this message translates to:
  /// **'ពាក្យសម្ងាត់'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In km, this message translates to:
  /// **'បញ្ចូលពាក្យសម្ងាត់របស់អ្នក'**
  String get enterPassword;

  /// No description provided for @demoQuickFill.
  ///
  /// In km, this message translates to:
  /// **'បំពេញគណនីសាកល្បង ({type})'**
  String demoQuickFill(String type);

  /// No description provided for @forgotPassword.
  ///
  /// In km, this message translates to:
  /// **'ភ្លេចពាក្យសម្ងាត់?'**
  String get forgotPassword;

  /// No description provided for @passwordResetSent.
  ///
  /// In km, this message translates to:
  /// **'បានផ្ញើតំណកំណត់ពាក្យសម្ងាត់ឡើងវិញ!'**
  String get passwordResetSent;

  /// No description provided for @signInTradePortal.
  ///
  /// In km, this message translates to:
  /// **'ចូលទៅកាន់ផតថលពាណិជ្ជកម្ម'**
  String get signInTradePortal;

  /// No description provided for @signInContinueCart.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនី និងបន្តទៅកន្ត្រក'**
  String get signInContinueCart;

  /// No description provided for @signInMotoCar.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនី MotoCar'**
  String get signInMotoCar;

  /// No description provided for @workshopBusinessName.
  ///
  /// In km, this message translates to:
  /// **'ឈ្មោះយានដ្ឋាន / អាជីវកម្ម'**
  String get workshopBusinessName;

  /// No description provided for @taxPatentId.
  ///
  /// In km, this message translates to:
  /// **'លេខប៉ាតង់ពន្ធ / អត្តសញ្ញាណអាជីវកម្ម'**
  String get taxPatentId;

  /// No description provided for @authorizedContact.
  ///
  /// In km, this message translates to:
  /// **'អ្នកទំនាក់ទំនងដែលមានសិទ្ធិ'**
  String get authorizedContact;

  /// No description provided for @commercialEmail.
  ///
  /// In km, this message translates to:
  /// **'អ៊ីមែលពាណិជ្ជកម្ម'**
  String get commercialEmail;

  /// No description provided for @workshopAddress.
  ///
  /// In km, this message translates to:
  /// **'អាសយដ្ឋានយានដ្ឋាន'**
  String get workshopAddress;

  /// No description provided for @serviceBayCapacity.
  ///
  /// In km, this message translates to:
  /// **'ចំនួនកន្លែងជួសជុល'**
  String get serviceBayCapacity;

  /// No description provided for @fullName.
  ///
  /// In km, this message translates to:
  /// **'ឈ្មោះពេញ'**
  String get fullName;

  /// No description provided for @mobilePhone.
  ///
  /// In km, this message translates to:
  /// **'លេខទូរស័ព្ទ'**
  String get mobilePhone;

  /// No description provided for @primaryVehicle.
  ///
  /// In km, this message translates to:
  /// **'ម៉ាក / ម៉ូដែលយានយន្តចម្បង'**
  String get primaryVehicle;

  /// No description provided for @confirmPassword.
  ///
  /// In km, this message translates to:
  /// **'បញ្ជាក់ពាក្យសម្ងាត់'**
  String get confirmPassword;

  /// No description provided for @minimumPasswordHint.
  ///
  /// In km, this message translates to:
  /// **'យ៉ាងតិច ៨ តួអក្សរ'**
  String get minimumPasswordHint;

  /// No description provided for @reenterPassword.
  ///
  /// In km, this message translates to:
  /// **'បញ្ចូលពាក្យសម្ងាត់ម្ដងទៀត'**
  String get reenterPassword;

  /// No description provided for @submitWholesaleApplication.
  ///
  /// In km, this message translates to:
  /// **'ដាក់ពាក្យស្នើសុំជាដៃគូលក់ដុំ'**
  String get submitWholesaleApplication;

  /// No description provided for @createEnthusiastAccount.
  ///
  /// In km, this message translates to:
  /// **'បង្កើតគណនីអ្នកចូលចិត្តយានយន្ត'**
  String get createEnthusiastAccount;

  /// No description provided for @signedInB2b.
  ///
  /// In km, this message translates to:
  /// **'បានចូលជាដៃគូយានដ្ឋានលក់ដុំដែលបានផ្ទៀងផ្ទាត់'**
  String get signedInB2b;

  /// No description provided for @signedInB2c.
  ///
  /// In km, this message translates to:
  /// **'បានចូលជាអ្នកបើកបរអតិថិជនរាយ'**
  String get signedInB2c;

  /// No description provided for @certifiedInstallers.
  ///
  /// In km, this message translates to:
  /// **'អ្នកដំឡើងដែលបានទទួលស្គាល់'**
  String get certifiedInstallers;

  /// No description provided for @partnerGaragesPhnomPenh.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដៃគូនៅភ្នំពេញ'**
  String get partnerGaragesPhnomPenh;

  /// No description provided for @motorcycle.
  ///
  /// In km, this message translates to:
  /// **'ម៉ូតូ'**
  String get motorcycle;

  /// No description provided for @car4x4.
  ///
  /// In km, this message translates to:
  /// **'រថយន្ត / ៤x៤'**
  String get car4x4;

  /// No description provided for @both.
  ///
  /// In km, this message translates to:
  /// **'ទាំងពីរ'**
  String get both;

  /// No description provided for @certified.
  ///
  /// In km, this message translates to:
  /// **'បានទទួលស្គាល់'**
  String get certified;

  /// No description provided for @certifiedGarageBadge.
  ///
  /// In km, this message translates to:
  /// **'យានដ្ឋានដែលបានទទួលស្គាល់'**
  String get certifiedGarageBadge;

  /// No description provided for @bookInstallationBay.
  ///
  /// In km, this message translates to:
  /// **'កក់កន្លែងដំឡើង'**
  String get bookInstallationBay;

  /// No description provided for @exhaustFitting.
  ///
  /// In km, this message translates to:
  /// **'ដំឡើងបំពង់ស៊ីមាំង'**
  String get exhaustFitting;

  /// No description provided for @ecuRemapping.
  ///
  /// In km, this message translates to:
  /// **'កែសម្រួល ECU'**
  String get ecuRemapping;

  /// No description provided for @trackPrep.
  ///
  /// In km, this message translates to:
  /// **'រៀបចំសម្រាប់ប្រណាំង'**
  String get trackPrep;

  /// No description provided for @coiloverLiftKits.
  ///
  /// In km, this message translates to:
  /// **'ឈុតលើកកម្ពស់ Coilover'**
  String get coiloverLiftKits;

  /// No description provided for @beadlockMounting.
  ///
  /// In km, this message translates to:
  /// **'ដំឡើងកង់ Beadlock'**
  String get beadlockMounting;

  /// No description provided for @brakeUpgrades.
  ///
  /// In km, this message translates to:
  /// **'កែលម្អប្រព័ន្ធហ្វ្រាំង'**
  String get brakeUpgrades;

  /// No description provided for @carbonAeroFitment.
  ///
  /// In km, this message translates to:
  /// **'ដំឡើងគ្រឿងអេរ៉ូកាបូន'**
  String get carbonAeroFitment;

  /// No description provided for @dynoTuning.
  ///
  /// In km, this message translates to:
  /// **'កែសម្រួលលើម៉ាស៊ីន Dyno'**
  String get dynoTuning;

  /// No description provided for @customWiring.
  ///
  /// In km, this message translates to:
  /// **'ខ្សែភ្លើងតាមតម្រូវការ'**
  String get customWiring;

  /// No description provided for @bookAtGarage.
  ///
  /// In km, this message translates to:
  /// **'កក់នៅ {garage}'**
  String bookAtGarage(String garage);

  /// No description provided for @vehicle.
  ///
  /// In km, this message translates to:
  /// **'យានយន្ត'**
  String get vehicle;

  /// No description provided for @serviceType.
  ///
  /// In km, this message translates to:
  /// **'ប្រភេទសេវាកម្ម'**
  String get serviceType;

  /// No description provided for @certifiedInstallation.
  ///
  /// In km, this message translates to:
  /// **'ដំឡើងគ្រឿងបន្លាស់ដែលបានបញ្ជាក់ (+\$25)'**
  String get certifiedInstallation;

  /// No description provided for @dynoEcuCalibration.
  ///
  /// In km, this message translates to:
  /// **'ក្រិតតាម Dyno និង ECU'**
  String get dynoEcuCalibration;

  /// No description provided for @suspensionAlignment.
  ///
  /// In km, this message translates to:
  /// **'រៀបចំស៊ុបផិនសិន និងតម្រឹមកង់'**
  String get suspensionAlignment;

  /// No description provided for @date.
  ///
  /// In km, this message translates to:
  /// **'កាលបរិច្ឆេទ'**
  String get date;

  /// No description provided for @preferredBaySlot.
  ///
  /// In km, this message translates to:
  /// **'ម៉ោងកក់កន្លែងជួសជុល'**
  String get preferredBaySlot;

  /// No description provided for @orderFitmentNotes.
  ///
  /// In km, this message translates to:
  /// **'លេខបញ្ជាទិញ ឬកំណត់ចំណាំការផ្គូផ្គង (ស្រេចចិត្ត)'**
  String get orderFitmentNotes;

  /// No description provided for @fitmentNotesHint.
  ///
  /// In km, this message translates to:
  /// **'ឧ. MCC-2026-10482 ដំឡើងបំពង់ស៊ីមាំង'**
  String get fitmentNotesHint;

  /// No description provided for @confirmWorkshopBooking.
  ///
  /// In km, this message translates to:
  /// **'បញ្ជាក់ការកក់យានដ្ឋាន'**
  String get confirmWorkshopBooking;

  /// No description provided for @bookingConfirmed.
  ///
  /// In km, this message translates to:
  /// **'បានកក់ {garage} ម៉ោង {slot} ({vehicle})'**
  String bookingConfirmed(String garage, String slot, String vehicle);

  /// No description provided for @call.
  ///
  /// In km, this message translates to:
  /// **'ហៅទូរស័ព្ទ'**
  String get call;

  /// No description provided for @workshopNameHint.
  ///
  /// In km, this message translates to:
  /// **'ឧ. Apex Precision Tuning Garage'**
  String get workshopNameHint;

  /// No description provided for @taxIdHint.
  ///
  /// In km, this message translates to:
  /// **'ឧ. KHM-TAX-2024-8891'**
  String get taxIdHint;

  /// No description provided for @contactNameHint.
  ///
  /// In km, this message translates to:
  /// **'ឈ្មោះម្ចាស់ ឬជាងបច្ចេកទេស'**
  String get contactNameHint;

  /// No description provided for @commercialEmailHint.
  ///
  /// In km, this message translates to:
  /// **'parts@yourgarage.com'**
  String get commercialEmailHint;

  /// No description provided for @workshopAddressHint.
  ///
  /// In km, this message translates to:
  /// **'ផ្លូវ សង្កាត់/ខណ្ឌ និងទីក្រុង'**
  String get workshopAddressHint;

  /// No description provided for @bayCapacityHint.
  ///
  /// In km, this message translates to:
  /// **'ឧ. កន្លែងជួសជុលយានយន្ត ៤ និងកន្លែង Dyno ១'**
  String get bayCapacityHint;

  /// No description provided for @enterNameHint.
  ///
  /// In km, this message translates to:
  /// **'បញ្ចូលឈ្មោះរបស់អ្នក'**
  String get enterNameHint;

  /// No description provided for @primaryVehicleHint.
  ///
  /// In km, this message translates to:
  /// **'ឧ. Honda CB650R / Ford Raptor'**
  String get primaryVehicleHint;

  /// No description provided for @buyNow.
  ///
  /// In km, this message translates to:
  /// **'ទិញភ្លាមៗ'**
  String get buyNow;

  /// No description provided for @viewDetail.
  ///
  /// In km, this message translates to:
  /// **'មើលលម្អិត'**
  String get viewDetail;

  /// No description provided for @trackShipment.
  ///
  /// In km, this message translates to:
  /// **'តាមដានការដឹកជញ្ជូន'**
  String get trackShipment;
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
