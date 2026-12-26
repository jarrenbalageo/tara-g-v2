import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'taraG'**
  String get appTitle;

  /// No description provided for @placeholderHome.
  ///
  /// In en, this message translates to:
  /// **'Foundation ready'**
  String get placeholderHome;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @organize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organize;

  /// No description provided for @conquer.
  ///
  /// In en, this message translates to:
  /// **'Conquer'**
  String get conquer;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @peak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peak;

  /// No description provided for @trail.
  ///
  /// In en, this message translates to:
  /// **'Trail'**
  String get trail;

  /// No description provided for @camp.
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get camp;

  /// No description provided for @viewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get viewpoint;

  /// No description provided for @waterfall.
  ///
  /// In en, this message translates to:
  /// **'Waterfall'**
  String get waterfall;

  /// No description provided for @landmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmark;

  /// No description provided for @minor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get minor;

  /// No description provided for @major.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get major;

  /// No description provided for @technical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get technical;

  /// No description provided for @climbQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do you climb?'**
  String get climbQuestion;

  /// No description provided for @homeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where\'s home?'**
  String get homeQuestion;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @ncr.
  ///
  /// In en, this message translates to:
  /// **'NCR'**
  String get ncr;

  /// No description provided for @car.
  ///
  /// In en, this message translates to:
  /// **'CAR'**
  String get car;

  /// No description provided for @regionI.
  ///
  /// In en, this message translates to:
  /// **'Region I'**
  String get regionI;

  /// No description provided for @regionII.
  ///
  /// In en, this message translates to:
  /// **'Region II'**
  String get regionII;

  /// No description provided for @regionIII.
  ///
  /// In en, this message translates to:
  /// **'Region III'**
  String get regionIII;

  /// No description provided for @regionIVA.
  ///
  /// In en, this message translates to:
  /// **'Region IV-A'**
  String get regionIVA;

  /// No description provided for @mimaropa.
  ///
  /// In en, this message translates to:
  /// **'MIMAROPA'**
  String get mimaropa;

  /// No description provided for @regionV.
  ///
  /// In en, this message translates to:
  /// **'Region V'**
  String get regionV;

  /// No description provided for @regionVI.
  ///
  /// In en, this message translates to:
  /// **'Region VI'**
  String get regionVI;

  /// No description provided for @nir.
  ///
  /// In en, this message translates to:
  /// **'NIR'**
  String get nir;

  /// No description provided for @regionVII.
  ///
  /// In en, this message translates to:
  /// **'Region VII'**
  String get regionVII;

  /// No description provided for @regionVIII.
  ///
  /// In en, this message translates to:
  /// **'Region VIII'**
  String get regionVIII;

  /// No description provided for @regionIX.
  ///
  /// In en, this message translates to:
  /// **'Region IX'**
  String get regionIX;

  /// No description provided for @regionX.
  ///
  /// In en, this message translates to:
  /// **'Region X'**
  String get regionX;

  /// No description provided for @regionXI.
  ///
  /// In en, this message translates to:
  /// **'Region XI'**
  String get regionXI;

  /// No description provided for @regionXII.
  ///
  /// In en, this message translates to:
  /// **'Region XII'**
  String get regionXII;

  /// No description provided for @regionXIII.
  ///
  /// In en, this message translates to:
  /// **'Region XIII'**
  String get regionXIII;

  /// No description provided for @barmm.
  ///
  /// In en, this message translates to:
  /// **'BARMM'**
  String get barmm;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
