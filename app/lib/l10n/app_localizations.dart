import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AMBULINK'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Every Second Saves a Life.'**
  String get tagline;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Some features may not work.'**
  String get noInternet;

  /// No description provided for @configMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup required'**
  String get configMissingTitle;

  /// No description provided for @configMissingBody.
  ///
  /// In en, this message translates to:
  /// **'AMBULINK could not connect to its backend. Firebase is not configured for this build. See docs/SETUP.md.'**
  String get configMissingBody;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ambulance help, when every second counts'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Request a verified ambulance near you, track it live and share your trip with family.'**
  String get welcomeBody;

  /// No description provided for @welcomePoint1.
  ///
  /// In en, this message translates to:
  /// **'Verified ambulance drivers'**
  String get welcomePoint1;

  /// No description provided for @welcomePoint2.
  ///
  /// In en, this message translates to:
  /// **'Critical requests get top priority'**
  String get welcomePoint2;

  /// No description provided for @welcomePoint3.
  ///
  /// In en, this message translates to:
  /// **'Live tracking and direct calling'**
  String get welcomePoint3;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @emergencyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AMBULINK connects you with independent ambulance providers. It does not guarantee availability or arrival times and is not a medical service. In a life-threatening emergency call 102 immediately.'**
  String get emergencyDisclaimer;

  /// No description provided for @call102.
  ///
  /// In en, this message translates to:
  /// **'Call 102 (Ambulance)'**
  String get call102;

  /// No description provided for @callNumber.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String callNumber(String number);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your mobile number. We will send a one-time code by SMS.'**
  String get loginSubtitle;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'98XXXXXXXX'**
  String get mobileHint;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number'**
  String get invalidPhone;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendOtp;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleNeedsPhone.
  ///
  /// In en, this message translates to:
  /// **'A verified mobile number is required. After Google sign-in you will verify your number.'**
  String get googleNeedsPhone;

  /// No description provided for @troubleSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Can\'t access your account?'**
  String get troubleSigningIn;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpHint;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get invalidOtp;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @linkPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your mobile number'**
  String get linkPhoneTitle;

  /// No description provided for @linkPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'For safety, every AMBULINK account needs a verified mobile number so drivers and patients can reach each other.'**
  String get linkPhoneBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @authErrorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect or has expired.'**
  String get authErrorInvalidCode;

  /// No description provided for @authErrorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authErrorTooMany;

  /// No description provided for @authErrorPhoneInUse.
  ///
  /// In en, this message translates to:
  /// **'This number is already linked to another account. Sign in with the number instead.'**
  String get authErrorPhoneInUse;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Account recovery'**
  String get recoveryTitle;

  /// No description provided for @recoveryIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the option that fits your situation.'**
  String get recoveryIntro;

  /// No description provided for @recoveryLostGoogle.
  ///
  /// In en, this message translates to:
  /// **'Lost access to Google? Sign in with your registered mobile number instead. Your account is the same.'**
  String get recoveryLostGoogle;

  /// No description provided for @recoveryLostPhone.
  ///
  /// In en, this message translates to:
  /// **'Changed or lost your number? Sign in with Google if you linked it, then update your number in Profile.'**
  String get recoveryLostPhone;

  /// No description provided for @recoveryLostBoth.
  ///
  /// In en, this message translates to:
  /// **'Lost both? Send a recovery request and our support team will verify your identity.'**
  String get recoveryLostBoth;

  /// No description provided for @registeredPhone.
  ///
  /// In en, this message translates to:
  /// **'Registered mobile number'**
  String get registeredPhone;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Number we can reach you on now'**
  String get contactPhone;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @recoverySent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Reference: {ref}. Support will contact you.'**
  String recoverySent(String ref);

  /// No description provided for @chooseRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use AMBULINK?'**
  String get chooseRoleTitle;

  /// No description provided for @rolePatient.
  ///
  /// In en, this message translates to:
  /// **'I need an ambulance'**
  String get rolePatient;

  /// No description provided for @rolePatientDesc.
  ///
  /// In en, this message translates to:
  /// **'Request and track ambulances for yourself or someone else.'**
  String get rolePatientDesc;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'I am an ambulance driver'**
  String get roleDriver;

  /// No description provided for @roleDriverDesc.
  ///
  /// In en, this message translates to:
  /// **'Register your ambulance, get verified and receive nearby requests.'**
  String get roleDriverDesc;

  /// No description provided for @roleIsPermanent.
  ///
  /// In en, this message translates to:
  /// **'You can\'t switch roles yourself later. Contact support if you need to.'**
  String get roleIsPermanent;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @findAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Find ambulance'**
  String get findAmbulance;

  /// No description provided for @findAmbulanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Book for routine or urgent transport'**
  String get findAmbulanceDesc;

  /// No description provided for @emergency.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY'**
  String get emergency;

  /// No description provided for @emergencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Critical — notify nearby ambulances now'**
  String get emergencyDesc;

  /// No description provided for @activeBooking.
  ///
  /// In en, this message translates to:
  /// **'Active request'**
  String get activeBooking;

  /// No description provided for @viewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get viewTrip;

  /// No description provided for @bookingHistory.
  ///
  /// In en, this message translates to:
  /// **'Booking history'**
  String get bookingHistory;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get emergencyContacts;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @searchDestination.
  ///
  /// In en, this message translates to:
  /// **'Search hospital or place'**
  String get searchDestination;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Move the map to set the pin'**
  String get pickOnMap;

  /// No description provided for @setPickupHere.
  ///
  /// In en, this message translates to:
  /// **'Set pickup here'**
  String get setPickupHere;

  /// No description provided for @setDestinationHere.
  ///
  /// In en, this message translates to:
  /// **'Set destination here'**
  String get setDestinationHere;

  /// No description provided for @destinationOptionalCritical.
  ///
  /// In en, this message translates to:
  /// **'Destination (optional for critical)'**
  String get destinationOptionalCritical;

  /// No description provided for @ambulanceType.
  ///
  /// In en, this message translates to:
  /// **'Ambulance type'**
  String get ambulanceType;

  /// No description provided for @typeAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get typeAny;

  /// No description provided for @typeBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic (BLS)'**
  String get typeBasic;

  /// No description provided for @typeAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced (ALS)'**
  String get typeAdvanced;

  /// No description provided for @typeIcu.
  ///
  /// In en, this message translates to:
  /// **'ICU'**
  String get typeIcu;

  /// No description provided for @typeNeonatal.
  ///
  /// In en, this message translates to:
  /// **'Neonatal'**
  String get typeNeonatal;

  /// No description provided for @typeMortuary.
  ///
  /// In en, this message translates to:
  /// **'Mortuary'**
  String get typeMortuary;

  /// No description provided for @patientCondition.
  ///
  /// In en, this message translates to:
  /// **'Patient condition'**
  String get patientCondition;

  /// No description provided for @conditionNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get conditionNormal;

  /// No description provided for @conditionNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'Routine medical transportation'**
  String get conditionNormalDesc;

  /// No description provided for @conditionMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get conditionMedium;

  /// No description provided for @conditionMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'Urgent medical transportation'**
  String get conditionMediumDesc;

  /// No description provided for @conditionCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get conditionCritical;

  /// No description provided for @conditionCriticalDesc.
  ///
  /// In en, this message translates to:
  /// **'Immediate emergency assistance'**
  String get conditionCriticalDesc;

  /// No description provided for @notesForDriver.
  ///
  /// In en, this message translates to:
  /// **'Notes for the driver (floor, landmark, needs)'**
  String get notesForDriver;

  /// No description provided for @patientName.
  ///
  /// In en, this message translates to:
  /// **'Patient name'**
  String get patientName;

  /// No description provided for @contactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get contactNumber;

  /// No description provided for @nearbyAmbulances.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No ambulances visible nearby} =1{1 ambulance nearby} other{{count} ambulances nearby}}'**
  String nearbyAmbulances(int count);

  /// No description provided for @nearestEta.
  ///
  /// In en, this message translates to:
  /// **'Nearest about {minutes} min away (approx.)'**
  String nearestEta(int minutes);

  /// No description provided for @estimatedFare.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare'**
  String get estimatedFare;

  /// No description provided for @fareRange.
  ///
  /// In en, this message translates to:
  /// **'NPR {low} – {high}'**
  String fareRange(String low, String high);

  /// No description provided for @cashPayment.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash to the driver'**
  String get cashPayment;

  /// No description provided for @approxNote.
  ///
  /// In en, this message translates to:
  /// **'Approximate. Final amount is agreed with the driver.'**
  String get approxNote;

  /// No description provided for @requestAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Request ambulance'**
  String get requestAmbulance;

  /// No description provided for @requestCritical.
  ///
  /// In en, this message translates to:
  /// **'Request CRITICAL ambulance'**
  String get requestCritical;

  /// No description provided for @confirmRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send request?'**
  String get confirmRequestTitle;

  /// No description provided for @confirmCriticalBody.
  ///
  /// In en, this message translates to:
  /// **'Nearby verified ambulances will be alerted immediately. If the situation is life-threatening, also call 102.'**
  String get confirmCriticalBody;

  /// No description provided for @alreadyActive.
  ///
  /// In en, this message translates to:
  /// **'You already have an active request.'**
  String get alreadyActive;

  /// No description provided for @locationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to find ambulances near you.'**
  String get locationNeeded;

  /// No description provided for @locationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off.'**
  String get locationServicesOff;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get grantPermission;

  /// No description provided for @selectDestination.
  ///
  /// In en, this message translates to:
  /// **'Please choose a destination'**
  String get selectDestination;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergencyTitle;

  /// No description provided for @emergencyCallFirst.
  ///
  /// In en, this message translates to:
  /// **'Life-threatening? Call 102 now.'**
  String get emergencyCallFirst;

  /// No description provided for @emergencyCallFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Calling emergency services directly is the fastest way to get help. You can also alert nearby AMBULINK ambulances.'**
  String get emergencyCallFirstBody;

  /// No description provided for @sendingYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your current location will be shared with the driver who accepts.'**
  String get sendingYourLocation;

  /// No description provided for @police100.
  ///
  /// In en, this message translates to:
  /// **'Police 100'**
  String get police100;

  /// No description provided for @statusSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding an ambulance'**
  String get statusSearching;

  /// No description provided for @statusDriverAssigned.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned'**
  String get statusDriverAssigned;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get statusAccepted;

  /// No description provided for @statusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusOnTheWay;

  /// No description provided for @statusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived at pickup'**
  String get statusArrived;

  /// No description provided for @statusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Patient picked up'**
  String get statusPickedUp;

  /// No description provided for @statusReachedHospital.
  ///
  /// In en, this message translates to:
  /// **'Reached hospital'**
  String get statusReachedHospital;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @searchingDetail.
  ///
  /// In en, this message translates to:
  /// **'Alerting verified ambulances within {km} km…'**
  String searchingDetail(String km);

  /// No description provided for @searchingNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No ambulance has accepted yet. We keep searching and widen the area.'**
  String get searchingNoneYet;

  /// No description provided for @noDriverFound.
  ///
  /// In en, this message translates to:
  /// **'No ambulance was available. If this is an emergency, call 102 now.'**
  String get noDriverFound;

  /// No description provided for @etaApprox.
  ///
  /// In en, this message translates to:
  /// **'ETA about {minutes} min (approx.)'**
  String etaApprox(int minutes);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @yourDriver.
  ///
  /// In en, this message translates to:
  /// **'Your driver'**
  String get yourDriver;

  /// No description provided for @callDriver.
  ///
  /// In en, this message translates to:
  /// **'Call driver'**
  String get callDriver;

  /// No description provided for @callPatient.
  ///
  /// In en, this message translates to:
  /// **'Call patient'**
  String get callPatient;

  /// No description provided for @shareTrip.
  ///
  /// In en, this message translates to:
  /// **'Share with emergency contacts'**
  String get shareTrip;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'AMBULINK update: {status}. Pickup: {pickup}. Location: {link}'**
  String shareMessage(String status, String pickup, String link);

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling?'**
  String get cancelReasonTitle;

  /// No description provided for @reasonChangedMind.
  ///
  /// In en, this message translates to:
  /// **'Changed my mind'**
  String get reasonChangedMind;

  /// No description provided for @reasonOtherTransport.
  ///
  /// In en, this message translates to:
  /// **'Found other transport'**
  String get reasonOtherTransport;

  /// No description provided for @reasonDriverFar.
  ///
  /// In en, this message translates to:
  /// **'Driver is too far'**
  String get reasonDriverFar;

  /// No description provided for @reasonDriverNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Driver not responding'**
  String get reasonDriverNotResponding;

  /// No description provided for @reasonWrongLocation.
  ///
  /// In en, this message translates to:
  /// **'Wrong location'**
  String get reasonWrongLocation;

  /// No description provided for @reasonEmergencyServices.
  ///
  /// In en, this message translates to:
  /// **'Called emergency services'**
  String get reasonEmergencyServices;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @cancelledBySystem.
  ///
  /// In en, this message translates to:
  /// **'No ambulance accepted in time.'**
  String get cancelledBySystem;

  /// No description provided for @rateTrip.
  ///
  /// In en, this message translates to:
  /// **'Rate your trip'**
  String get rateTrip;

  /// No description provided for @rateComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get rateComment;

  /// No description provided for @thanksForRating.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback'**
  String get thanksForRating;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get tripDetails;

  /// No description provided for @requestedAt.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requestedAt;

  /// No description provided for @fare.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get fare;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String paid(String amount);

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookings;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'Add family members to share your trip with them in an emergency.'**
  String get noContacts;

  /// No description provided for @maxContacts.
  ///
  /// In en, this message translates to:
  /// **'You can save up to 5 contacts.'**
  String get maxContacts;

  /// No description provided for @driverRegistration.
  ///
  /// In en, this message translates to:
  /// **'Driver registration'**
  String get driverRegistration;

  /// No description provided for @stepPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get stepPersonal;

  /// No description provided for @stepLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get stepLicence;

  /// No description provided for @stepAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get stepAmbulance;

  /// No description provided for @stepServiceArea.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get stepServiceArea;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @licenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Driving licence number'**
  String get licenceNumber;

  /// No description provided for @licenceExpiry.
  ///
  /// In en, this message translates to:
  /// **'Licence expiry date'**
  String get licenceExpiry;

  /// No description provided for @licencePhoto.
  ///
  /// In en, this message translates to:
  /// **'Licence photo'**
  String get licencePhoto;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Ambulance registration number'**
  String get registrationNumber;

  /// No description provided for @registrationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ba 1 Ja 1234'**
  String get registrationHint;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle make / model'**
  String get vehicleModel;

  /// No description provided for @vehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Vehicle photo'**
  String get vehiclePhoto;

  /// No description provided for @bluebook.
  ///
  /// In en, this message translates to:
  /// **'Bluebook (registration certificate)'**
  String get bluebook;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance document'**
  String get insurance;

  /// No description provided for @permit.
  ///
  /// In en, this message translates to:
  /// **'Route / operating permit'**
  String get permit;

  /// No description provided for @serviceArea.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get serviceArea;

  /// No description provided for @noServiceAreas.
  ///
  /// In en, this message translates to:
  /// **'No service areas are configured yet. Please contact support.'**
  String get noServiceAreas;

  /// No description provided for @emergencyContactName.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact name'**
  String get emergencyContactName;

  /// No description provided for @emergencyContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact number'**
  String get emergencyContactPhone;

  /// No description provided for @submitForVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get submitForVerification;

  /// No description provided for @reviewInfo.
  ///
  /// In en, this message translates to:
  /// **'An administrator will check your documents. You can receive patient requests only after approval.'**
  String get reviewInfo;

  /// No description provided for @verificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get verificationPending;

  /// No description provided for @verificationPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your documents are being reviewed. We\'ll notify you when you\'re approved.'**
  String get verificationPendingBody;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Verification needs changes'**
  String get verificationRejected;

  /// No description provided for @verificationApproved.
  ///
  /// In en, this message translates to:
  /// **'Verified driver'**
  String get verificationApproved;

  /// No description provided for @fixAndResubmit.
  ///
  /// In en, this message translates to:
  /// **'Update documents'**
  String get fixAndResubmit;

  /// No description provided for @completeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Complete registration'**
  String get completeRegistration;

  /// No description provided for @completeRegistrationBody.
  ///
  /// In en, this message translates to:
  /// **'Add your licence and ambulance documents to get verified.'**
  String get completeRegistrationBody;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @goOnline.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get goOnline;

  /// No description provided for @goOffline.
  ///
  /// In en, this message translates to:
  /// **'Go offline'**
  String get goOffline;

  /// No description provided for @onlineHint.
  ///
  /// In en, this message translates to:
  /// **'You are visible to nearby patients and will receive requests.'**
  String get onlineHint;

  /// No description provided for @offlineHint.
  ///
  /// In en, this message translates to:
  /// **'Go online to receive patient requests.'**
  String get offlineHint;

  /// No description provided for @mustBeVerified.
  ///
  /// In en, this message translates to:
  /// **'You can go online after your account is verified.'**
  String get mustBeVerified;

  /// No description provided for @backgroundLocationNotice.
  ///
  /// In en, this message translates to:
  /// **'While online, AMBULINK shares your location in the background so patients can find and track you. A notification is shown while sharing.'**
  String get backgroundLocationNotice;

  /// No description provided for @incomingRequests.
  ///
  /// In en, this message translates to:
  /// **'Incoming requests'**
  String get incomingRequests;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests right now'**
  String get noRequests;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get reject;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String expiresIn(int seconds);

  /// No description provided for @awayKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String awayKm(String km);

  /// No description provided for @requestTaken.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get requestTaken;

  /// No description provided for @currentTrip.
  ///
  /// In en, this message translates to:
  /// **'Current trip'**
  String get currentTrip;

  /// No description provided for @navigateToPickup.
  ///
  /// In en, this message translates to:
  /// **'Navigate to pickup'**
  String get navigateToPickup;

  /// No description provided for @navigateToDestination.
  ///
  /// In en, this message translates to:
  /// **'Navigate to destination'**
  String get navigateToDestination;

  /// No description provided for @markOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Start — on the way'**
  String get markOnTheWay;

  /// No description provided for @markArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived at patient'**
  String get markArrived;

  /// No description provided for @markPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Patient picked up'**
  String get markPickedUp;

  /// No description provided for @markReachedHospital.
  ///
  /// In en, this message translates to:
  /// **'Reached hospital'**
  String get markReachedHospital;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Complete trip'**
  String get markCompleted;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Can\'t continue'**
  String get withdraw;

  /// No description provided for @withdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'The request will be sent to other ambulances. Use this only if you truly cannot continue.'**
  String get withdrawConfirm;

  /// No description provided for @withdrawReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (e.g. vehicle breakdown)'**
  String get withdrawReason;

  /// No description provided for @cashCollection.
  ///
  /// In en, this message translates to:
  /// **'Cash collection'**
  String get cashCollection;

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received (NPR)'**
  String get amountReceived;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @completedTrips.
  ///
  /// In en, this message translates to:
  /// **'Completed trips'**
  String get completedTrips;

  /// No description provided for @cashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash collected'**
  String get cashCollected;

  /// No description provided for @patientNotes.
  ///
  /// In en, this message translates to:
  /// **'Patient notes'**
  String get patientNotes;

  /// No description provided for @noDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination not set — ask the patient'**
  String get noDestination;

  /// No description provided for @patientLocationLive.
  ///
  /// In en, this message translates to:
  /// **'Patient live location'**
  String get patientLocationLive;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @nepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get nepali;

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationPermission;

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationPermission;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get notAllowed;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About AMBULINK'**
  String get about;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & safety'**
  String get privacy;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your live location is shared only with the driver assigned to your request and authorised AMBULINK administrators. Drivers share their location only while online.'**
  String get privacyBody;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get support;

  /// No description provided for @complaintCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get complaintCategory;

  /// No description provided for @complaintMessage.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get complaintMessage;

  /// No description provided for @complaintSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Our team will review it.'**
  String get complaintSent;

  /// No description provided for @catService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get catService;

  /// No description provided for @catDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get catDriver;

  /// No description provided for @catPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get catPatient;

  /// No description provided for @catPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get catPayment;

  /// No description provided for @catApp.
  ///
  /// In en, this message translates to:
  /// **'App problem'**
  String get catApp;

  /// No description provided for @catSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get catSafety;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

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

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @bloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get bloodGroup;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @accountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get accountSuspended;

  /// No description provided for @accountSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account has been suspended. Please contact AMBULINK support.'**
  String get accountSuspendedBody;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of AMBULINK?'**
  String get signOutConfirm;

  /// No description provided for @bookForSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Book for someone else'**
  String get bookForSomeoneElse;

  /// No description provided for @bookForSomeoneElseDesc.
  ///
  /// In en, this message translates to:
  /// **'The rider will call this person, not you'**
  String get bookForSomeoneElseDesc;

  /// No description provided for @passenger.
  ///
  /// In en, this message translates to:
  /// **'Passenger'**
  String get passenger;

  /// No description provided for @passengerName.
  ///
  /// In en, this message translates to:
  /// **'Passenger name'**
  String get passengerName;

  /// No description provided for @passengerPhone.
  ///
  /// In en, this message translates to:
  /// **'Passenger phone'**
  String get passengerPhone;

  /// No description provided for @bookedBy.
  ///
  /// In en, this message translates to:
  /// **'Booked by {who}'**
  String bookedBy(String who);

  /// No description provided for @sender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get sender;

  /// No description provided for @senderName.
  ///
  /// In en, this message translates to:
  /// **'Sender name'**
  String get senderName;

  /// No description provided for @senderPhone.
  ///
  /// In en, this message translates to:
  /// **'Sender phone'**
  String get senderPhone;

  /// No description provided for @senderDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank if you hand over the parcel yourself'**
  String get senderDefaultHint;

  /// No description provided for @itemValue.
  ///
  /// In en, this message translates to:
  /// **'Item value'**
  String get itemValue;

  /// No description provided for @itemValueHint.
  ///
  /// In en, this message translates to:
  /// **'Price of the goods, so the courier knows how carefully to carry it'**
  String get itemValueHint;

  /// No description provided for @senderPays.
  ///
  /// In en, this message translates to:
  /// **'Sender pays'**
  String get senderPays;

  /// No description provided for @serviceDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get serviceDelivery;

  /// No description provided for @serviceDeliveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Send a parcel'**
  String get serviceDeliveryDesc;

  /// No description provided for @sendParcel.
  ///
  /// In en, this message translates to:
  /// **'Send a parcel'**
  String get sendParcel;

  /// No description provided for @deliveryBy.
  ///
  /// In en, this message translates to:
  /// **'By {vehicle}'**
  String deliveryBy(String vehicle);

  /// No description provided for @sendBy.
  ///
  /// In en, this message translates to:
  /// **'Send by {vehicle}'**
  String sendBy(String vehicle);

  /// No description provided for @deliveryBikeDesc.
  ///
  /// In en, this message translates to:
  /// **'Small and medium parcels · fastest'**
  String get deliveryBikeDesc;

  /// No description provided for @deliveryCarDesc.
  ///
  /// In en, this message translates to:
  /// **'Any size, including large items'**
  String get deliveryCarDesc;

  /// No description provided for @deliveryRules.
  ///
  /// In en, this message translates to:
  /// **'No cash, jewellery, medicines without prescription, illegal or dangerous items. The courier may check the parcel.'**
  String get deliveryRules;

  /// No description provided for @parcelSize.
  ///
  /// In en, this message translates to:
  /// **'Parcel size'**
  String get parcelSize;

  /// No description provided for @parcelSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get parcelSmall;

  /// No description provided for @parcelSmallDesc.
  ///
  /// In en, this message translates to:
  /// **'Fits in a bag: documents, phone, food (up to 5 kg)'**
  String get parcelSmallDesc;

  /// No description provided for @parcelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get parcelMedium;

  /// No description provided for @parcelMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'A box on a bike (up to 15 kg)'**
  String get parcelMediumDesc;

  /// No description provided for @parcelLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get parcelLarge;

  /// No description provided for @parcelLargeDesc.
  ///
  /// In en, this message translates to:
  /// **'Needs a car (up to 50 kg)'**
  String get parcelLargeDesc;

  /// No description provided for @whatAreYouSending.
  ///
  /// In en, this message translates to:
  /// **'What are you sending?'**
  String get whatAreYouSending;

  /// No description provided for @whatAreYouSendingHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. documents, clothes, food'**
  String get whatAreYouSendingHint;

  /// No description provided for @receiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiver;

  /// No description provided for @receiverName.
  ///
  /// In en, this message translates to:
  /// **'Receiver name'**
  String get receiverName;

  /// No description provided for @receiverPhone.
  ///
  /// In en, this message translates to:
  /// **'Receiver phone'**
  String get receiverPhone;

  /// No description provided for @whoPays.
  ///
  /// In en, this message translates to:
  /// **'Who pays the fare?'**
  String get whoPays;

  /// No description provided for @payerMe.
  ///
  /// In en, this message translates to:
  /// **'I pay'**
  String get payerMe;

  /// No description provided for @payerReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver pays'**
  String get payerReceiver;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'{who}'**
  String paidBy(String who);

  /// No description provided for @noteForCourier.
  ///
  /// In en, this message translates to:
  /// **'Note for courier'**
  String get noteForCourier;

  /// No description provided for @callReceiver.
  ///
  /// In en, this message translates to:
  /// **'Call receiver'**
  String get callReceiver;

  /// No description provided for @yourCourier.
  ///
  /// In en, this message translates to:
  /// **'Your courier'**
  String get yourCourier;

  /// No description provided for @deliveryStatusSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding a courier…'**
  String get deliveryStatusSearching;

  /// No description provided for @deliveryStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Courier accepted'**
  String get deliveryStatusAccepted;

  /// No description provided for @deliveryStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Courier coming to pick up'**
  String get deliveryStatusOnTheWay;

  /// No description provided for @deliveryStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Courier at pickup'**
  String get deliveryStatusArrived;

  /// No description provided for @deliveryStatusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Parcel picked up'**
  String get deliveryStatusPickedUp;

  /// No description provided for @deliveryStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveryStatusDelivered;

  /// No description provided for @deliverySearchingNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Asking couriers near you. This usually takes under a minute.'**
  String get deliverySearchingNoneYet;

  /// No description provided for @noCourierFound.
  ///
  /// In en, this message translates to:
  /// **'No courier accepted this time. Please try again.'**
  String get noCourierFound;

  /// No description provided for @markParcelCollected.
  ///
  /// In en, this message translates to:
  /// **'Parcel collected'**
  String get markParcelCollected;

  /// No description provided for @markParcelDelivered.
  ///
  /// In en, this message translates to:
  /// **'Parcel delivered'**
  String get markParcelDelivered;

  /// No description provided for @serviceAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get serviceAmbulance;

  /// No description provided for @serviceAmbulanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Emergency & medical'**
  String get serviceAmbulanceDesc;

  /// No description provided for @serviceRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get serviceRide;

  /// No description provided for @serviceRideDesc.
  ///
  /// In en, this message translates to:
  /// **'Bike & car taxi'**
  String get serviceRideDesc;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @bookRide.
  ///
  /// In en, this message translates to:
  /// **'Book a ride'**
  String get bookRide;

  /// No description provided for @dropLocation.
  ///
  /// In en, this message translates to:
  /// **'Drop location'**
  String get dropLocation;

  /// No description provided for @selectDrop.
  ///
  /// In en, this message translates to:
  /// **'Choose where you want to go'**
  String get selectDrop;

  /// No description provided for @setDropHere.
  ///
  /// In en, this message translates to:
  /// **'Set drop here'**
  String get setDropHere;

  /// No description provided for @chooseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Choose a vehicle'**
  String get chooseVehicle;

  /// No description provided for @rideBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get rideBike;

  /// No description provided for @rideBikeDesc.
  ///
  /// In en, this message translates to:
  /// **'1 passenger · fastest in traffic'**
  String get rideBikeDesc;

  /// No description provided for @rideCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get rideCar;

  /// No description provided for @rideCarDesc.
  ///
  /// In en, this message translates to:
  /// **'Up to 4 passengers · comfortable'**
  String get rideCarDesc;

  /// No description provided for @noneNearbyNow.
  ///
  /// In en, this message translates to:
  /// **'none nearby right now'**
  String get noneNearbyNow;

  /// No description provided for @passengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get passengers;

  /// No description provided for @passengersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} passengers'**
  String passengersCount(int count);

  /// No description provided for @noteForRider.
  ///
  /// In en, this message translates to:
  /// **'Note for rider'**
  String get noteForRider;

  /// No description provided for @bookVehicle.
  ///
  /// In en, this message translates to:
  /// **'Book {vehicle}'**
  String bookVehicle(String vehicle);

  /// No description provided for @rideRequest.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} ride'**
  String rideRequest(String vehicle);

  /// No description provided for @rideCashInfo.
  ///
  /// In en, this message translates to:
  /// **'Pay the fare in cash to the rider at the end of the trip. The fare is shown before you book.'**
  String get rideCashInfo;

  /// No description provided for @rideSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'For a medical emergency use Ambulance, not Ride.'**
  String get rideSafetyNote;

  /// No description provided for @rideStatusSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding a rider…'**
  String get rideStatusSearching;

  /// No description provided for @rideStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Rider accepted'**
  String get rideStatusAccepted;

  /// No description provided for @rideStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Rider on the way'**
  String get rideStatusOnTheWay;

  /// No description provided for @rideStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Rider has arrived'**
  String get rideStatusArrived;

  /// No description provided for @rideStatusStarted.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get rideStatusStarted;

  /// No description provided for @rideSearchingNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Asking riders near you. This usually takes under a minute.'**
  String get rideSearchingNoneYet;

  /// No description provided for @noRiderFound.
  ///
  /// In en, this message translates to:
  /// **'No rider accepted this time. Please try again.'**
  String get noRiderFound;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @yourRider.
  ///
  /// In en, this message translates to:
  /// **'Your rider'**
  String get yourRider;

  /// No description provided for @markRideStarted.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get markRideStarted;

  /// No description provided for @markRideCompleted.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get markRideCompleted;

  /// No description provided for @stepVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get stepVehicle;

  /// No description provided for @whatDoYouDrive.
  ///
  /// In en, this message translates to:
  /// **'What do you drive?'**
  String get whatDoYouDrive;

  /// No description provided for @vehicleAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get vehicleAmbulance;

  /// No description provided for @ambulanceDriverNote.
  ///
  /// In en, this message translates to:
  /// **'You will receive ambulance requests only.'**
  String get ambulanceDriverNote;

  /// No description provided for @rideDriverNote.
  ///
  /// In en, this message translates to:
  /// **'You will receive ride requests for this vehicle only. Licence, bluebook and insurance are required.'**
  String get rideDriverNote;

  /// No description provided for @vehicleModelColour.
  ///
  /// In en, this message translates to:
  /// **'Vehicle model and colour'**
  String get vehicleModelColour;

  /// No description provided for @bikeModelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Honda Shine, black'**
  String get bikeModelHint;

  /// No description provided for @carModelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hyundai i10, white'**
  String get carModelHint;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your AmbuLink account, profile, emergency contacts and driver documents. Past trips are kept without your name and phone number. This cannot be undone.'**
  String get deleteAccountConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get accountDeleted;

  /// No description provided for @earningsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get earningsToday;

  /// No description provided for @earningsMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get earningsMonth;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @caseMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get caseMedical;

  /// No description provided for @caseMedicalDesc.
  ///
  /// In en, this message translates to:
  /// **'Illness, pregnancy, breathing or heart problem'**
  String get caseMedicalDesc;

  /// No description provided for @caseAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get caseAccident;

  /// No description provided for @caseAccidentDesc.
  ///
  /// In en, this message translates to:
  /// **'Road accident, fall or injury'**
  String get caseAccidentDesc;

  /// No description provided for @howManyInjured.
  ///
  /// In en, this message translates to:
  /// **'How many people are injured?'**
  String get howManyInjured;

  /// No description provided for @injuredPeople.
  ///
  /// In en, this message translates to:
  /// **'{count} injured'**
  String injuredPeople(int count);

  /// No description provided for @whoNeedsAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Who needs the ambulance?'**
  String get whoNeedsAmbulance;

  /// No description provided for @forMyself.
  ///
  /// In en, this message translates to:
  /// **'Myself'**
  String get forMyself;

  /// No description provided for @forMyselfDesc.
  ///
  /// In en, this message translates to:
  /// **'I am the patient'**
  String get forMyselfDesc;

  /// No description provided for @forSomeoneIKnow.
  ///
  /// In en, this message translates to:
  /// **'Family or friend'**
  String get forSomeoneIKnow;

  /// No description provided for @forSomeoneIKnowDesc.
  ///
  /// In en, this message translates to:
  /// **'Someone I know'**
  String get forSomeoneIKnowDesc;

  /// No description provided for @forBystander.
  ///
  /// In en, this message translates to:
  /// **'Someone I don't know'**
  String get forBystander;

  /// No description provided for @forBystanderDesc.
  ///
  /// In en, this message translates to:
  /// **'I am at the scene, e.g. I saw a road accident'**
  String get forBystanderDesc;

  /// No description provided for @requesterSharedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your number is shared with the driver so they can call you and find the exact spot.'**
  String get requesterSharedNotice;

  /// No description provided for @patientNameUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank if you do not know the name'**
  String get patientNameUnknownHint;

  /// No description provided for @requestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by: {who}'**
  String requestedBy(String who);

  /// No description provided for @requesterLabel.
  ///
  /// In en, this message translates to:
  /// **'Requester'**
  String get requesterLabel;

  /// No description provided for @sawAccident.
  ///
  /// In en, this message translates to:
  /// **'Saw an accident?'**
  String get sawAccident;

  /// No description provided for @sawAccidentDesc.
  ///
  /// In en, this message translates to:
  /// **'Call an ambulance for someone else, even a stranger'**
  String get sawAccidentDesc;

  /// No description provided for @drivingExperience.
  ///
  /// In en, this message translates to:
  /// **'Driving experience'**
  String get drivingExperience;

  /// No description provided for @experienceLt1.
  ///
  /// In en, this message translates to:
  /// **'Less than 1 year'**
  String get experienceLt1;

  /// No description provided for @experienceYears.
  ///
  /// In en, this message translates to:
  /// **'{range} years'**
  String experienceYears(String range);

  /// No description provided for @licenceExpired.
  ///
  /// In en, this message translates to:
  /// **'Your driving licence has expired. Renew it before registering.'**
  String get licenceExpired;

  /// No description provided for @bluebookValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Bluebook valid until (renewal date)'**
  String get bluebookValidUntil;

  /// No description provided for @bluebookExpired.
  ///
  /// In en, this message translates to:
  /// **'The ambulance bluebook has expired. Renew it before registering.'**
  String get bluebookExpired;

  /// No description provided for @patientMode.
  ///
  /// In en, this message translates to:
  /// **'Patient mode'**
  String get patientMode;

  /// No description provided for @driverMode.
  ///
  /// In en, this message translates to:
  /// **'Driver mode'**
  String get driverMode;

  /// No description provided for @yourNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome! What's your name?'**
  String get yourNameTitle;

  /// No description provided for @modeSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'You start in Patient mode. If you drive an ambulance, switch to Driver mode from the home screen any time and register with your licence and bluebook.'**
  String get modeSwitchHint;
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
