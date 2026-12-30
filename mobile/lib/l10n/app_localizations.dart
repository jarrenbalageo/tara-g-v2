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

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get passwordConfirmation;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @agreeConsent.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agreeConsent;

  /// No description provided for @declineConsent.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get declineConsent;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyNotice;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Location and summit evidence'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'taraG uses your location and summit evidence to verify climbs. Raw GPS evidence is kept 12 months, then reduced to the verified result.'**
  String get consentBody;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms'**
  String get acceptTerms;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @couldNotCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account.'**
  String get couldNotCreateAccount;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManyAttempts;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'No network connection.'**
  String get offline;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Request timed out.'**
  String get requestTimedOut;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @sendReset.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendReset;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @token.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get token;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If that email can be reset, we sent a token.'**
  String get resetSent;

  /// No description provided for @couldNotResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the password.'**
  String get couldNotResetPassword;

  /// No description provided for @retrySync.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retrySync;

  /// No description provided for @trackRecords.
  ///
  /// In en, this message translates to:
  /// **'Track Records'**
  String get trackRecords;

  /// No description provided for @logClimb.
  ///
  /// In en, this message translates to:
  /// **'Log climb'**
  String get logClimb;

  /// No description provided for @manualVisit.
  ///
  /// In en, this message translates to:
  /// **'Manual visit'**
  String get manualVisit;

  /// No description provided for @gpsCheckIn.
  ///
  /// In en, this message translates to:
  /// **'GPS check-in'**
  String get gpsCheckIn;

  /// No description provided for @captureGps.
  ///
  /// In en, this message translates to:
  /// **'Check in with GPS'**
  String get captureGps;

  /// No description provided for @pendingUpload.
  ///
  /// In en, this message translates to:
  /// **'Pending upload'**
  String get pendingUpload;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @needsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get needsReview;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get notVerified;

  /// No description provided for @savedManual.
  ///
  /// In en, this message translates to:
  /// **'Visit saved'**
  String get savedManual;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get permissionDenied;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecords;

  /// No description provided for @totalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get totalPoints;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @catalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalogTitle;

  /// No description provided for @catalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No destinations'**
  String get catalogEmpty;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get unknownValue;

  /// No description provided for @yesValue.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesValue;

  /// No description provided for @noValue.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noValue;

  /// No description provided for @destinationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Destination not found.'**
  String get destinationNotFound;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @registration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registration;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get guide;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @accessStatus.
  ///
  /// In en, this message translates to:
  /// **'Access status'**
  String get accessStatus;

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked'**
  String get lastChecked;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @allDifficulties.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allDifficulties;

  /// No description provided for @catalogTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get catalogTitlePrimary;

  /// No description provided for @catalogTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'trails'**
  String get catalogTitleSecondary;

  /// No description provided for @statusNotRecentlyChecked.
  ///
  /// In en, this message translates to:
  /// **'Status not recently checked'**
  String get statusNotRecentlyChecked;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @authGateTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'taraG'**
  String get authGateTitlePrimary;

  /// No description provided for @authGateTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authGateTitleSecondary;

  /// No description provided for @registerTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get registerTitlePrimary;

  /// No description provided for @registerTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get registerTitleSecondary;

  /// No description provided for @signInTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signInTitlePrimary;

  /// No description provided for @signInTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get signInTitleSecondary;

  /// No description provided for @consentTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Location and'**
  String get consentTitlePrimary;

  /// No description provided for @consentTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'summit evidence'**
  String get consentTitleSecondary;

  /// No description provided for @privacyTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitlePrimary;

  /// No description provided for @privacyTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'notice'**
  String get privacyTitleSecondary;

  /// No description provided for @forgotTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get forgotTitlePrimary;

  /// No description provided for @forgotTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'password'**
  String get forgotTitleSecondary;

  /// No description provided for @resetTitlePrimary.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetTitlePrimary;

  /// No description provided for @resetTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'password'**
  String get resetTitleSecondary;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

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

  /// No description provided for @summitVerified.
  ///
  /// In en, this message translates to:
  /// **'Summit verified'**
  String get summitVerified;

  /// No description provided for @verifiedNoPoints.
  ///
  /// In en, this message translates to:
  /// **'Verified · no points'**
  String get verifiedNoPoints;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @yourClimbsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your climbs will appear here.'**
  String get yourClimbsEmpty;

  /// No description provided for @rankings.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get rankings;

  /// No description provided for @globalScope.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get globalScope;

  /// No description provided for @regionalScope.
  ///
  /// In en, this message translates to:
  /// **'Regional'**
  String get regionalScope;

  /// No description provided for @howScoringWorks.
  ///
  /// In en, this message translates to:
  /// **'How scoring works'**
  String get howScoringWorks;

  /// No description provided for @scoringRulesSummary.
  ///
  /// In en, this message translates to:
  /// **'Verified GPS climbs earn 100 pts (minor), 200 pts (major), or 300 pts (technical). One scored climb per mountain per month. Closed trails earn 0 pts; manual visits stay in history.'**
  String get scoringRulesSummary;

  /// No description provided for @noRankingsYet.
  ///
  /// In en, this message translates to:
  /// **'Rankings appear after the first verified climbs this month.'**
  String get noRankingsYet;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @unranked.
  ///
  /// In en, this message translates to:
  /// **'Unranked'**
  String get unranked;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @thisMonthsClimb.
  ///
  /// In en, this message translates to:
  /// **'This month\'s climb'**
  String get thisMonthsClimb;

  /// No description provided for @vsBestMonth.
  ///
  /// In en, this message translates to:
  /// **'vs your best month'**
  String get vsBestMonth;

  /// No description provided for @whatsNext.
  ///
  /// In en, this message translates to:
  /// **'What\'s Next'**
  String get whatsNext;

  /// No description provided for @yourNextClimb.
  ///
  /// In en, this message translates to:
  /// **'Your next climb'**
  String get yourNextClimb;

  /// No description provided for @pickForMe.
  ///
  /// In en, this message translates to:
  /// **'Pick for me'**
  String get pickForMe;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @noMatchHint.
  ///
  /// In en, this message translates to:
  /// **'No climbs match. Try removing:'**
  String get noMatchHint;

  /// No description provided for @noClimbsMatch.
  ///
  /// In en, this message translates to:
  /// **'No climbs match.'**
  String get noClimbsMatch;

  /// No description provided for @plannedClimbs.
  ///
  /// In en, this message translates to:
  /// **'Planned climbs'**
  String get plannedClimbs;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @planTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get planTrip;

  /// No description provided for @joinTrip.
  ///
  /// In en, this message translates to:
  /// **'Join a trip'**
  String get joinTrip;

  /// No description provided for @joinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinButton;

  /// No description provided for @inviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invite link or code'**
  String get inviteLink;

  /// No description provided for @createTripRoom.
  ///
  /// In en, this message translates to:
  /// **'Create trip room'**
  String get createTripRoom;

  /// No description provided for @roomTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get roomTitle;

  /// No description provided for @pickDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose destination'**
  String get pickDestination;

  /// No description provided for @tripDate.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get tripDate;

  /// No description provided for @maxSlots.
  ///
  /// In en, this message translates to:
  /// **'Max slots'**
  String get maxSlots;

  /// No description provided for @inviteExpiry.
  ///
  /// In en, this message translates to:
  /// **'Invite expiry'**
  String get inviteExpiry;

  /// No description provided for @expiry24Hours.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get expiry24Hours;

  /// No description provided for @expiry7Days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get expiry7Days;

  /// No description provided for @lockRoom.
  ///
  /// In en, this message translates to:
  /// **'Lock room'**
  String get lockRoom;

  /// No description provided for @completeRoom.
  ///
  /// In en, this message translates to:
  /// **'Complete room'**
  String get completeRoom;

  /// No description provided for @cancelRoom.
  ///
  /// In en, this message translates to:
  /// **'Cancel room'**
  String get cancelRoom;

  /// No description provided for @leaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get leaveRoom;

  /// No description provided for @rotateInvite.
  ///
  /// In en, this message translates to:
  /// **'New invite link'**
  String get rotateInvite;

  /// No description provided for @rotateInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the invite link?'**
  String get rotateInviteTitle;

  /// No description provided for @rotateInviteBody.
  ///
  /// In en, this message translates to:
  /// **'The current link will stop working.'**
  String get rotateInviteBody;

  /// No description provided for @copyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy invite link'**
  String get copyInvite;

  /// No description provided for @keepRoom.
  ///
  /// In en, this message translates to:
  /// **'Keep room'**
  String get keepRoom;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @fewerSlots.
  ///
  /// In en, this message translates to:
  /// **'Fewer slots'**
  String get fewerSlots;

  /// No description provided for @moreSlots.
  ///
  /// In en, this message translates to:
  /// **'More slots'**
  String get moreSlots;

  /// No description provided for @inviteExpires.
  ///
  /// In en, this message translates to:
  /// **'Invite expires'**
  String get inviteExpires;

  /// No description provided for @inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied'**
  String get inviteCopied;

  /// No description provided for @addons.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get addons;

  /// No description provided for @addAddon.
  ///
  /// In en, this message translates to:
  /// **'Add add-on'**
  String get addAddon;

  /// No description provided for @addonName.
  ///
  /// In en, this message translates to:
  /// **'Add-on name'**
  String get addonName;

  /// No description provided for @capacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity (optional)'**
  String get capacityLabel;

  /// No description provided for @selectAddon.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAddon;

  /// No description provided for @removeAddon.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAddon;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @confirmAttendance.
  ///
  /// In en, this message translates to:
  /// **'Confirm attendance'**
  String get confirmAttendance;

  /// No description provided for @attended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get attended;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @reportMember.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportMember;

  /// No description provided for @blockMember.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockMember;

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReason;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get reportSent;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get userBlocked;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @noTripsYet.
  ///
  /// In en, this message translates to:
  /// **'No trips yet.'**
  String get noTripsYet;

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get tripFull;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @communitySites.
  ///
  /// In en, this message translates to:
  /// **'Community sites'**
  String get communitySites;

  /// No description provided for @submitSite.
  ///
  /// In en, this message translates to:
  /// **'Submit a site'**
  String get submitSite;

  /// No description provided for @noSubmissionsYet.
  ///
  /// In en, this message translates to:
  /// **'No submissions yet.'**
  String get noSubmissionsYet;

  /// No description provided for @possibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get possibleDuplicate;

  /// No description provided for @withdrawSubmission.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawSubmission;

  /// No description provided for @submissionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get submissionPending;

  /// No description provided for @submissionInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get submissionInReview;

  /// No description provided for @submissionApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get submissionApproved;

  /// No description provided for @submissionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get submissionRejected;

  /// No description provided for @submissionWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get submissionWithdrawn;

  /// No description provided for @siteName.
  ///
  /// In en, this message translates to:
  /// **'Site name'**
  String get siteName;

  /// No description provided for @latitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitudeLabel;

  /// No description provided for @regionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionLabel;

  /// No description provided for @elevationLabel.
  ///
  /// In en, this message translates to:
  /// **'Elevation (m)'**
  String get elevationLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Check this value'**
  String get invalidValue;

  /// No description provided for @registrationRequired.
  ///
  /// In en, this message translates to:
  /// **'Registration required'**
  String get registrationRequired;

  /// No description provided for @guideRequired.
  ///
  /// In en, this message translates to:
  /// **'Guide required'**
  String get guideRequired;

  /// No description provided for @registrationDetails.
  ///
  /// In en, this message translates to:
  /// **'Registration details'**
  String get registrationDetails;

  /// No description provided for @gpxAttach.
  ///
  /// In en, this message translates to:
  /// **'Add GPX track'**
  String get gpxAttach;

  /// No description provided for @gpxRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove GPX track'**
  String get gpxRemove;

  /// No description provided for @gpxInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a GPX file up to 5 MB.'**
  String get gpxInvalid;

  /// No description provided for @gpxProcessing.
  ///
  /// In en, this message translates to:
  /// **'GPX processing'**
  String get gpxProcessing;

  /// No description provided for @gpxFailed.
  ///
  /// In en, this message translates to:
  /// **'GPX could not be read'**
  String get gpxFailed;

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this submission?'**
  String get withdrawTitle;

  /// No description provided for @keepSubmission.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepSubmission;

  /// No description provided for @submissionSent.
  ///
  /// In en, this message translates to:
  /// **'Submission sent for review'**
  String get submissionSent;

  /// No description provided for @trailTwin.
  ///
  /// In en, this message translates to:
  /// **'Trail Twin'**
  String get trailTwin;

  /// No description provided for @quarterMonths.
  ///
  /// In en, this message translates to:
  /// **'{quarter, select, Q1{Jan – Mar} Q2{Apr – Jun} Q3{Jul – Sep} other{Oct – Dec}}'**
  String quarterMonths(String quarter);

  /// No description provided for @summitElevation.
  ///
  /// In en, this message translates to:
  /// **'Summit elevation'**
  String get summitElevation;

  /// No description provided for @twinMatchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String twinMatchPercent(int percent);

  /// No description provided for @verifiedSummits.
  ///
  /// In en, this message translates to:
  /// **'Verified summits'**
  String get verifiedSummits;

  /// No description provided for @activityDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get activityDays;

  /// No description provided for @shareRecap.
  ///
  /// In en, this message translates to:
  /// **'Share recap'**
  String get shareRecap;

  /// No description provided for @recapShareCopied.
  ///
  /// In en, this message translates to:
  /// **'Share link copied'**
  String get recapShareCopied;

  /// No description provided for @trailTwinOptIn.
  ///
  /// In en, this message translates to:
  /// **'Trail Twin matching'**
  String get trailTwinOptIn;

  /// No description provided for @publicRecaps.
  ///
  /// In en, this message translates to:
  /// **'Public recaps'**
  String get publicRecaps;

  /// No description provided for @trailTwinOptedOut.
  ///
  /// In en, this message translates to:
  /// **'Trail Twin matching is turned off.'**
  String get trailTwinOptedOut;

  /// No description provided for @trailTwinInsufficient.
  ///
  /// In en, this message translates to:
  /// **'No verified climbs this quarter.'**
  String get trailTwinInsufficient;

  /// No description provided for @trailTwinUnmatched.
  ///
  /// In en, this message translates to:
  /// **'No Trail Twin match this quarter.'**
  String get trailTwinUnmatched;

  /// No description provided for @trailTwinNotReady.
  ///
  /// In en, this message translates to:
  /// **'This recap isn\'t ready yet.'**
  String get trailTwinNotReady;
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
