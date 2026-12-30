// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'taraG';

  @override
  String get placeholderHome => 'Foundation ready';

  @override
  String get skip => 'Skip';

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get discover => 'Discover';

  @override
  String get organize => 'Organize';

  @override
  String get conquer => 'Conquer';

  @override
  String get compare => 'Compare';

  @override
  String get peak => 'Peak';

  @override
  String get trail => 'Trail';

  @override
  String get camp => 'Camp';

  @override
  String get viewpoint => 'Viewpoint';

  @override
  String get waterfall => 'Waterfall';

  @override
  String get landmark => 'Landmark';

  @override
  String get minor => 'Minor';

  @override
  String get major => 'Major';

  @override
  String get technical => 'Technical';

  @override
  String get climbQuestion => 'What do you climb?';

  @override
  String get homeQuestion => 'Where\'s home?';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get register => 'Register';

  @override
  String get signIn => 'Sign in';

  @override
  String get displayName => 'Display name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordConfirmation => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get agreeConsent => 'Agree';

  @override
  String get declineConsent => 'Not now';

  @override
  String get privacyNotice => 'Privacy notice';

  @override
  String get consentTitle => 'Location and summit evidence';

  @override
  String get consentBody =>
      'taraG uses your location and summit evidence to verify climbs. Raw GPS evidence is kept 12 months, then reduced to the verified result.';

  @override
  String get acceptTerms => 'I accept the terms';

  @override
  String get signOut => 'Sign out';

  @override
  String get invalidCredentials => 'Email or password is incorrect.';

  @override
  String get couldNotCreateAccount => 'Could not create the account.';

  @override
  String get tooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get offline => 'No network connection.';

  @override
  String get requestTimedOut => 'Request timed out.';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get sendReset => 'Send';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get token => 'Token';

  @override
  String get resetSent => 'If that email can be reset, we sent a token.';

  @override
  String get couldNotResetPassword => 'Could not reset the password.';

  @override
  String get retrySync => 'Retry';

  @override
  String get trackRecords => 'Track Records';

  @override
  String get logClimb => 'Log climb';

  @override
  String get manualVisit => 'Manual visit';

  @override
  String get gpsCheckIn => 'GPS check-in';

  @override
  String get captureGps => 'Check in with GPS';

  @override
  String get pendingUpload => 'Pending upload';

  @override
  String get verified => 'Verified';

  @override
  String get needsReview => 'Needs review';

  @override
  String get rejected => 'Rejected';

  @override
  String get notVerified => 'Not verified';

  @override
  String get savedManual => 'Visit saved';

  @override
  String get permissionDenied => 'Location permission denied';

  @override
  String get noRecords => 'No records yet';

  @override
  String get totalPoints => 'Total points';

  @override
  String get thisMonth => 'This month';

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get catalogEmpty => 'No destinations';

  @override
  String get unknownValue => 'unknown';

  @override
  String get yesValue => 'Yes';

  @override
  String get noValue => 'No';

  @override
  String get destinationNotFound => 'Destination not found.';

  @override
  String get category => 'Category';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get registration => 'Registration';

  @override
  String get guide => 'Guide';

  @override
  String get fees => 'Fees';

  @override
  String get accessStatus => 'Access status';

  @override
  String get lastChecked => 'Last checked';

  @override
  String get allCategories => 'All';

  @override
  String get allDifficulties => 'All';

  @override
  String get catalogTitlePrimary => 'Discover';

  @override
  String get catalogTitleSecondary => 'trails';

  @override
  String get statusNotRecentlyChecked => 'Status not recently checked';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusClosed => 'Closed';

  @override
  String get authGateTitlePrimary => 'taraG';

  @override
  String get authGateTitleSecondary => 'Account';

  @override
  String get registerTitlePrimary => 'Create';

  @override
  String get registerTitleSecondary => 'account';

  @override
  String get signInTitlePrimary => 'Sign';

  @override
  String get signInTitleSecondary => 'in';

  @override
  String get consentTitlePrimary => 'Location and';

  @override
  String get consentTitleSecondary => 'summit evidence';

  @override
  String get privacyTitlePrimary => 'Privacy';

  @override
  String get privacyTitleSecondary => 'notice';

  @override
  String get forgotTitlePrimary => 'Forgot';

  @override
  String get forgotTitleSecondary => 'password';

  @override
  String get resetTitlePrimary => 'Reset';

  @override
  String get resetTitleSecondary => 'password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get ncr => 'NCR';

  @override
  String get car => 'CAR';

  @override
  String get regionI => 'Region I';

  @override
  String get regionII => 'Region II';

  @override
  String get regionIII => 'Region III';

  @override
  String get regionIVA => 'Region IV-A';

  @override
  String get mimaropa => 'MIMAROPA';

  @override
  String get regionV => 'Region V';

  @override
  String get regionVI => 'Region VI';

  @override
  String get nir => 'NIR';

  @override
  String get regionVII => 'Region VII';

  @override
  String get regionVIII => 'Region VIII';

  @override
  String get regionIX => 'Region IX';

  @override
  String get regionX => 'Region X';

  @override
  String get regionXI => 'Region XI';

  @override
  String get regionXII => 'Region XII';

  @override
  String get regionXIII => 'Region XIII';

  @override
  String get barmm => 'BARMM';

  @override
  String get summitVerified => 'Summit verified';

  @override
  String get verifiedNoPoints => 'Verified · no points';

  @override
  String get done => 'Done';

  @override
  String get yourClimbsEmpty => 'Your climbs will appear here.';

  @override
  String get rankings => 'Rankings';

  @override
  String get globalScope => 'Global';

  @override
  String get regionalScope => 'Regional';

  @override
  String get howScoringWorks => 'How scoring works';

  @override
  String get scoringRulesSummary =>
      'Verified GPS climbs earn 100 pts (minor), 200 pts (major), or 300 pts (technical). One scored climb per mountain per month. Closed trails earn 0 pts; manual visits stay in history.';

  @override
  String get noRankingsYet =>
      'Rankings appear after the first verified climbs this month.';

  @override
  String get youLabel => 'You';

  @override
  String get unranked => 'Unranked';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get thisMonthsClimb => 'This month\'s climb';

  @override
  String get vsBestMonth => 'vs your best month';

  @override
  String get whatsNext => 'What\'s Next';

  @override
  String get yourNextClimb => 'Your next climb';

  @override
  String get pickForMe => 'Pick for me';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get noMatchHint => 'No climbs match. Try removing:';

  @override
  String get noClimbsMatch => 'No climbs match.';

  @override
  String get plannedClimbs => 'Planned climbs';

  @override
  String get trips => 'Trips';

  @override
  String get planTrip => 'Plan a trip';

  @override
  String get joinTrip => 'Join a trip';

  @override
  String get joinButton => 'Join';

  @override
  String get inviteLink => 'Invite link or code';

  @override
  String get createTripRoom => 'Create trip room';

  @override
  String get roomTitle => 'Title';

  @override
  String get pickDestination => 'Choose destination';

  @override
  String get tripDate => 'Date and time';

  @override
  String get maxSlots => 'Max slots';

  @override
  String get inviteExpiry => 'Invite expiry';

  @override
  String get expiry24Hours => '24 hours';

  @override
  String get expiry7Days => '7 days';

  @override
  String get lockRoom => 'Lock room';

  @override
  String get completeRoom => 'Complete room';

  @override
  String get cancelRoom => 'Cancel room';

  @override
  String get leaveRoom => 'Leave room';

  @override
  String get rotateInvite => 'New invite link';

  @override
  String get rotateInviteTitle => 'Replace the invite link?';

  @override
  String get rotateInviteBody => 'The current link will stop working.';

  @override
  String get copyInvite => 'Copy invite link';

  @override
  String get keepRoom => 'Keep room';

  @override
  String get moreActions => 'More actions';

  @override
  String get fewerSlots => 'Fewer slots';

  @override
  String get moreSlots => 'More slots';

  @override
  String get inviteExpires => 'Invite expires';

  @override
  String get inviteCopied => 'Invite link copied';

  @override
  String get addons => 'Add-ons';

  @override
  String get addAddon => 'Add add-on';

  @override
  String get addonName => 'Add-on name';

  @override
  String get capacityLabel => 'Capacity (optional)';

  @override
  String get selectAddon => 'Select';

  @override
  String get removeAddon => 'Remove';

  @override
  String get members => 'Members';

  @override
  String get confirmAttendance => 'Confirm attendance';

  @override
  String get attended => 'Attended';

  @override
  String get absent => 'Absent';

  @override
  String get pending => 'Pending';

  @override
  String get reportMember => 'Report';

  @override
  String get blockMember => 'Block';

  @override
  String get reportReason => 'Reason';

  @override
  String get reportSent => 'Report sent';

  @override
  String get userBlocked => 'User blocked';

  @override
  String get locked => 'Locked';

  @override
  String get completed => 'Completed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get noTripsYet => 'No trips yet.';

  @override
  String get tripFull => 'Full';

  @override
  String get host => 'Host';

  @override
  String get cancel => 'Cancel';

  @override
  String get communitySites => 'Community sites';

  @override
  String get submitSite => 'Submit a site';

  @override
  String get noSubmissionsYet => 'No submissions yet.';

  @override
  String get possibleDuplicate => 'Possible duplicate';

  @override
  String get withdrawSubmission => 'Withdraw';

  @override
  String get submissionPending => 'Pending';

  @override
  String get submissionInReview => 'In review';

  @override
  String get submissionApproved => 'Approved';

  @override
  String get submissionRejected => 'Rejected';

  @override
  String get submissionWithdrawn => 'Withdrawn';

  @override
  String get siteName => 'Site name';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get regionLabel => 'Region';

  @override
  String get elevationLabel => 'Elevation (m)';

  @override
  String get notesLabel => 'Notes';

  @override
  String get requiredField => 'Required';

  @override
  String get invalidValue => 'Check this value';

  @override
  String get registrationRequired => 'Registration required';

  @override
  String get guideRequired => 'Guide required';

  @override
  String get registrationDetails => 'Registration details';

  @override
  String get gpxAttach => 'Add GPX track';

  @override
  String get gpxRemove => 'Remove GPX track';

  @override
  String get gpxInvalid => 'Choose a GPX file up to 5 MB.';

  @override
  String get gpxProcessing => 'GPX processing';

  @override
  String get gpxFailed => 'GPX could not be read';

  @override
  String get withdrawTitle => 'Withdraw this submission?';

  @override
  String get keepSubmission => 'Keep';

  @override
  String get submissionSent => 'Submission sent for review';

  @override
  String get trailTwin => 'Trail Twin';

  @override
  String quarterMonths(String quarter) {
    String _temp0 = intl.Intl.selectLogic(quarter, {
      'Q1': 'Jan – Mar',
      'Q2': 'Apr – Jun',
      'Q3': 'Jul – Sep',
      'other': 'Oct – Dec',
    });
    return '$_temp0';
  }

  @override
  String get summitElevation => 'Summit elevation';

  @override
  String twinMatchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get verifiedSummits => 'Verified summits';

  @override
  String get activityDays => 'Active days';

  @override
  String get shareRecap => 'Share recap';

  @override
  String get recapShareCopied => 'Share link copied';

  @override
  String get trailTwinOptIn => 'Trail Twin matching';

  @override
  String get publicRecaps => 'Public recaps';

  @override
  String get trailTwinOptedOut => 'Trail Twin matching is turned off.';

  @override
  String get trailTwinInsufficient => 'No verified climbs this quarter.';

  @override
  String get trailTwinUnmatched => 'No Trail Twin match this quarter.';

  @override
  String get trailTwinNotReady => 'This recap isn\'t ready yet.';
}
