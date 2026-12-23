// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AMBULINK';

  @override
  String get tagline => 'Every Second Saves a Life.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get submit => 'Submit';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loading => 'Loading…';

  @override
  String get required => 'Required';

  @override
  String get optional => 'Optional';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get noInternet =>
      'No internet connection. Some features may not work.';

  @override
  String get configMissingTitle => 'Setup required';

  @override
  String get configMissingBody =>
      'AMBULINK could not connect to its backend. Firebase is not configured for this build. See docs/SETUP.md.';

  @override
  String get welcomeTitle => 'Ambulance help, when every second counts';

  @override
  String get welcomeBody =>
      'Request a verified ambulance near you, track it live and share your trip with family.';

  @override
  String get welcomePoint1 => 'Verified ambulance drivers';

  @override
  String get welcomePoint2 => 'Critical requests get top priority';

  @override
  String get welcomePoint3 => 'Live tracking and direct calling';

  @override
  String get getStarted => 'Get started';

  @override
  String get emergencyDisclaimer =>
      'AMBULINK connects you with independent ambulance providers. It does not guarantee availability or arrival times and is not a medical service. In a life-threatening emergency call 102 immediately.';

  @override
  String get call102 => 'Call 102 (Ambulance)';

  @override
  String callNumber(String number) {
    return 'Call $number';
  }

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Use your mobile number. We will send a one-time code by SMS.';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get mobileHint => '98XXXXXXXX';

  @override
  String get invalidPhone => 'Enter a valid mobile number';

  @override
  String get sendOtp => 'Send code';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleNeedsPhone =>
      'A verified mobile number is required. After Google sign-in you will verify your number.';

  @override
  String get troubleSigningIn => 'Can\'t access your account?';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String otpSubtitle(String phone) {
    return 'We sent a 6-digit code to $phone';
  }

  @override
  String get otpHint => '6-digit code';

  @override
  String get invalidOtp => 'Enter the 6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get linkPhoneTitle => 'Verify your mobile number';

  @override
  String get linkPhoneBody =>
      'For safety, every AMBULINK account needs a verified mobile number so drivers and patients can reach each other.';

  @override
  String get signOut => 'Sign out';

  @override
  String get authErrorInvalidCode => 'The code is incorrect or has expired.';

  @override
  String get authErrorTooMany =>
      'Too many attempts. Please wait and try again.';

  @override
  String get authErrorPhoneInUse =>
      'This number is already linked to another account. Sign in with the number instead.';

  @override
  String get authErrorGeneric => 'Sign-in failed. Please try again.';

  @override
  String get recoveryTitle => 'Account recovery';

  @override
  String get recoveryIntro => 'Choose the option that fits your situation.';

  @override
  String get recoveryLostGoogle =>
      'Lost access to Google? Sign in with your registered mobile number instead. Your account is the same.';

  @override
  String get recoveryLostPhone =>
      'Changed or lost your number? Sign in with Google if you linked it, then update your number in Profile.';

  @override
  String get recoveryLostBoth =>
      'Lost both? Send a recovery request and our support team will verify your identity.';

  @override
  String get registeredPhone => 'Registered mobile number';

  @override
  String get contactPhone => 'Number we can reach you on now';

  @override
  String get fullName => 'Full name';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get details => 'Details';

  @override
  String get sendRequest => 'Send request';

  @override
  String recoverySent(String ref) {
    return 'Request sent. Reference: $ref. Support will contact you.';
  }

  @override
  String get chooseRoleTitle => 'How will you use AMBULINK?';

  @override
  String get rolePatient => 'I need an ambulance';

  @override
  String get rolePatientDesc =>
      'Request and track ambulances for yourself or someone else.';

  @override
  String get roleDriver => 'I am an ambulance driver';

  @override
  String get roleDriverDesc =>
      'Register your ambulance, get verified and receive nearby requests.';

  @override
  String get roleIsPermanent =>
      'You can\'t switch roles yourself later. Contact support if you need to.';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get findAmbulance => 'Find ambulance';

  @override
  String get findAmbulanceDesc => 'Book for routine or urgent transport';

  @override
  String get emergency => 'EMERGENCY';

  @override
  String get emergencyDesc => 'Critical — notify nearby ambulances now';

  @override
  String get activeBooking => 'Active request';

  @override
  String get viewTrip => 'View trip';

  @override
  String get bookingHistory => 'Booking history';

  @override
  String get emergencyContacts => 'Emergency contacts';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get home => 'Home';

  @override
  String get trips => 'Trips';

  @override
  String get earnings => 'Earnings';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get pickup => 'Pickup';

  @override
  String get destination => 'Destination';

  @override
  String get currentLocation => 'Current location';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get searchDestination => 'Search hospital or place';

  @override
  String get pickOnMap => 'Move the map to set the pin';

  @override
  String get setPickupHere => 'Set pickup here';

  @override
  String get setDestinationHere => 'Set destination here';

  @override
  String get destinationOptionalCritical =>
      'Destination (optional for critical)';

  @override
  String get ambulanceType => 'Ambulance type';

  @override
  String get typeAny => 'Any';

  @override
  String get typeBasic => 'Basic (BLS)';

  @override
  String get typeAdvanced => 'Advanced (ALS)';

  @override
  String get typeIcu => 'ICU';

  @override
  String get typeNeonatal => 'Neonatal';

  @override
  String get typeMortuary => 'Mortuary';

  @override
  String get patientCondition => 'Patient condition';

  @override
  String get conditionNormal => 'Normal';

  @override
  String get conditionNormalDesc => 'Routine medical transportation';

  @override
  String get conditionMedium => 'Medium';

  @override
  String get conditionMediumDesc => 'Urgent medical transportation';

  @override
  String get conditionCritical => 'Critical';

  @override
  String get conditionCriticalDesc => 'Immediate emergency assistance';

  @override
  String get notesForDriver => 'Notes for the driver (floor, landmark, needs)';

  @override
  String get patientName => 'Patient name';

  @override
  String get contactNumber => 'Contact number';

  @override
  String nearbyAmbulances(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ambulances nearby',
      one: '1 ambulance nearby',
      zero: 'No ambulances visible nearby',
    );
    return '$_temp0';
  }

  @override
  String nearestEta(int minutes) {
    return 'Nearest about $minutes min away (approx.)';
  }

  @override
  String get estimatedFare => 'Estimated fare';

  @override
  String fareRange(String low, String high) {
    return 'NPR $low – $high';
  }

  @override
  String get cashPayment => 'Pay in cash to the driver';

  @override
  String get approxNote =>
      'Approximate. Final amount is agreed with the driver.';

  @override
  String get requestAmbulance => 'Request ambulance';

  @override
  String get requestCritical => 'Request CRITICAL ambulance';

  @override
  String get confirmRequestTitle => 'Send request?';

  @override
  String get confirmCriticalBody =>
      'Nearby verified ambulances will be alerted immediately. If the situation is life-threatening, also call 102.';

  @override
  String get alreadyActive => 'You already have an active request.';

  @override
  String get locationNeeded =>
      'Location permission is needed to find ambulances near you.';

  @override
  String get locationServicesOff => 'Location services are turned off.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get grantPermission => 'Allow location';

  @override
  String get selectDestination => 'Please choose a destination';

  @override
  String get emergencyTitle => 'Emergency';

  @override
  String get emergencyCallFirst => 'Life-threatening? Call 102 now.';

  @override
  String get emergencyCallFirstBody =>
      'Calling emergency services directly is the fastest way to get help. You can also alert nearby AMBULINK ambulances.';

  @override
  String get sendingYourLocation =>
      'Your current location will be shared with the driver who accepts.';

  @override
  String get police100 => 'Police 100';

  @override
  String get statusSearching => 'Finding an ambulance';

  @override
  String get statusDriverAssigned => 'Driver assigned';

  @override
  String get statusAccepted => 'Request accepted';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusArrived => 'Arrived at pickup';

  @override
  String get statusPickedUp => 'Patient picked up';

  @override
  String get statusReachedHospital => 'Reached hospital';

  @override
  String get statusCompleted => 'Trip completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String searchingDetail(String km) {
    return 'Alerting verified ambulances within $km km…';
  }

  @override
  String get searchingNoneYet =>
      'No ambulance has accepted yet. We keep searching and widen the area.';

  @override
  String get noDriverFound =>
      'No ambulance was available. If this is an emergency, call 102 now.';

  @override
  String etaApprox(int minutes) {
    return 'ETA about $minutes min (approx.)';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get yourDriver => 'Your driver';

  @override
  String get callDriver => 'Call driver';

  @override
  String get callPatient => 'Call patient';

  @override
  String get shareTrip => 'Share with emergency contacts';

  @override
  String shareMessage(String status, String pickup, String link) {
    return 'AMBULINK update: $status. Pickup: $pickup. Location: $link';
  }

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get cancelReasonTitle => 'Why are you cancelling?';

  @override
  String get reasonChangedMind => 'Changed my mind';

  @override
  String get reasonOtherTransport => 'Found other transport';

  @override
  String get reasonDriverFar => 'Driver is too far';

  @override
  String get reasonDriverNotResponding => 'Driver not responding';

  @override
  String get reasonWrongLocation => 'Wrong location';

  @override
  String get reasonEmergencyServices => 'Called emergency services';

  @override
  String get reasonOther => 'Other';

  @override
  String get cancelledBySystem => 'No ambulance accepted in time.';

  @override
  String get rateTrip => 'Rate your trip';

  @override
  String get rateComment => 'Comment (optional)';

  @override
  String get thanksForRating => 'Thank you for your feedback';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get rating => 'Rating';

  @override
  String get tripDetails => 'Trip details';

  @override
  String get requestedAt => 'Requested';

  @override
  String get fare => 'Fare';

  @override
  String paid(String amount) {
    return 'Paid $amount';
  }

  @override
  String get noBookings => 'No bookings yet';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get addContact => 'Add contact';

  @override
  String get contactName => 'Name';

  @override
  String get relation => 'Relation';

  @override
  String get noContacts =>
      'Add family members to share your trip with them in an emergency.';

  @override
  String get maxContacts => 'You can save up to 5 contacts.';

  @override
  String get driverRegistration => 'Driver registration';

  @override
  String get stepPersonal => 'Personal';

  @override
  String get stepLicence => 'Licence';

  @override
  String get stepAmbulance => 'Ambulance';

  @override
  String get stepServiceArea => 'Service area';

  @override
  String get stepReview => 'Review';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get uploading => 'Uploading…';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get licenceNumber => 'Driving licence number';

  @override
  String get licenceExpiry => 'Licence expiry date';

  @override
  String get licencePhoto => 'Licence photo';

  @override
  String get registrationNumber => 'Ambulance registration number';

  @override
  String get registrationHint => 'e.g. Ba 1 Ja 1234';

  @override
  String get vehicleModel => 'Vehicle make / model';

  @override
  String get vehiclePhoto => 'Vehicle photo';

  @override
  String get bluebook => 'Bluebook (registration certificate)';

  @override
  String get insurance => 'Insurance document';

  @override
  String get permit => 'Route / operating permit';

  @override
  String get serviceArea => 'Service area';

  @override
  String get noServiceAreas =>
      'No service areas are configured yet. Please contact support.';

  @override
  String get emergencyContactName => 'Emergency contact name';

  @override
  String get emergencyContactPhone => 'Emergency contact number';

  @override
  String get submitForVerification => 'Submit for verification';

  @override
  String get reviewInfo =>
      'An administrator will check your documents. You can receive patient requests only after approval.';

  @override
  String get verificationPending => 'Verification pending';

  @override
  String get verificationPendingBody =>
      'Your documents are being reviewed. We\'ll notify you when you\'re approved.';

  @override
  String get verificationRejected => 'Verification needs changes';

  @override
  String get verificationApproved => 'Verified driver';

  @override
  String get fixAndResubmit => 'Update documents';

  @override
  String get completeRegistration => 'Complete registration';

  @override
  String get completeRegistrationBody =>
      'Add your licence and ambulance documents to get verified.';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get goOnline => 'Go online';

  @override
  String get goOffline => 'Go offline';

  @override
  String get onlineHint =>
      'You are visible to nearby patients and will receive requests.';

  @override
  String get offlineHint => 'Go online to receive patient requests.';

  @override
  String get mustBeVerified =>
      'You can go online after your account is verified.';

  @override
  String get backgroundLocationNotice =>
      'While online, AMBULINK shares your location in the background so patients can find and track you. A notification is shown while sharing.';

  @override
  String get incomingRequests => 'Incoming requests';

  @override
  String get noRequests => 'No requests right now';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Decline';

  @override
  String expiresIn(int seconds) {
    return '${seconds}s';
  }

  @override
  String awayKm(String km) {
    return '$km km away';
  }

  @override
  String get requestTaken => 'This request is no longer available.';

  @override
  String get currentTrip => 'Current trip';

  @override
  String get navigateToPickup => 'Navigate to pickup';

  @override
  String get navigateToDestination => 'Navigate to destination';

  @override
  String get markOnTheWay => 'Start — on the way';

  @override
  String get markArrived => 'Arrived at patient';

  @override
  String get markPickedUp => 'Patient picked up';

  @override
  String get markReachedHospital => 'Reached hospital';

  @override
  String get markCompleted => 'Complete trip';

  @override
  String get withdraw => 'Can\'t continue';

  @override
  String get withdrawConfirm =>
      'The request will be sent to other ambulances. Use this only if you truly cannot continue.';

  @override
  String get withdrawReason => 'Reason (e.g. vehicle breakdown)';

  @override
  String get cashCollection => 'Cash collection';

  @override
  String get amountReceived => 'Amount received (NPR)';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get completedTrips => 'Completed trips';

  @override
  String get cashCollected => 'Cash collected';

  @override
  String get patientNotes => 'Patient notes';

  @override
  String get noDestination => 'Destination not set — ask the patient';

  @override
  String get patientLocationLive => 'Patient live location';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get notificationPermission => 'Notifications';

  @override
  String get locationPermission => 'Location';

  @override
  String get allowed => 'Allowed';

  @override
  String get notAllowed => 'Not allowed';

  @override
  String get about => 'About AMBULINK';

  @override
  String get privacy => 'Privacy & safety';

  @override
  String get privacyBody =>
      'Your live location is shared only with the driver assigned to your request and authorised AMBULINK administrators. Drivers share their location only while online.';

  @override
  String get support => 'Help & support';

  @override
  String get complaintCategory => 'Category';

  @override
  String get complaintMessage => 'Describe the problem';

  @override
  String get complaintSent => 'Thanks. Our team will review it.';

  @override
  String get catService => 'Service';

  @override
  String get catDriver => 'Driver';

  @override
  String get catPatient => 'Patient';

  @override
  String get catPayment => 'Payment';

  @override
  String get catApp => 'App problem';

  @override
  String get catSafety => 'Safety';

  @override
  String get catOther => 'Other';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get displayName => 'Display name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get bloodGroup => 'Blood group';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get accountSuspended => 'Account suspended';

  @override
  String get accountSuspendedBody =>
      'Your account has been suspended. Please contact AMBULINK support.';

  @override
  String get signOutConfirm => 'Sign out of AMBULINK?';

  @override
  String get bookForSomeoneElse => 'Book for someone else';

  @override
  String get bookForSomeoneElseDesc => 'The rider will call this person, not you';

  @override
  String get passenger => 'Passenger';

  @override
  String get passengerName => 'Passenger name';

  @override
  String get passengerPhone => 'Passenger phone';

  @override
  String bookedBy(String who) {
    return 'Booked by $who';
  }

  @override
  String get sender => 'Sender';

  @override
  String get senderName => 'Sender name';

  @override
  String get senderPhone => 'Sender phone';

  @override
  String get senderDefaultHint => 'Leave blank if you hand over the parcel yourself';

  @override
  String get itemValue => 'Item value';

  @override
  String get itemValueHint => 'Price of the goods, so the courier knows how carefully to carry it';

  @override
  String get senderPays => 'Sender pays';

  @override
  String get serviceDelivery => 'Delivery';

  @override
  String get serviceDeliveryDesc => 'Send a parcel';

  @override
  String get sendParcel => 'Send a parcel';

  @override
  String deliveryBy(String vehicle) {
    return 'By $vehicle';
  }

  @override
  String sendBy(String vehicle) {
    return 'Send by $vehicle';
  }

  @override
  String get deliveryBikeDesc => 'Small and medium parcels · fastest';

  @override
  String get deliveryCarDesc => 'Any size, including large items';

  @override
  String get deliveryRules => 'No cash, jewellery, medicines without prescription, illegal or dangerous items. The courier may check the parcel.';

  @override
  String get parcelSize => 'Parcel size';

  @override
  String get parcelSmall => 'Small';

  @override
  String get parcelSmallDesc => 'Fits in a bag: documents, phone, food (up to 5 kg)';

  @override
  String get parcelMedium => 'Medium';

  @override
  String get parcelMediumDesc => 'A box on a bike (up to 15 kg)';

  @override
  String get parcelLarge => 'Large';

  @override
  String get parcelLargeDesc => 'Needs a car (up to 50 kg)';

  @override
  String get whatAreYouSending => 'What are you sending?';

  @override
  String get whatAreYouSendingHint => 'e.g. documents, clothes, food';

  @override
  String get receiver => 'Receiver';

  @override
  String get receiverName => 'Receiver name';

  @override
  String get receiverPhone => 'Receiver phone';

  @override
  String get whoPays => 'Who pays the fare?';

  @override
  String get payerMe => 'I pay';

  @override
  String get payerReceiver => 'Receiver pays';

  @override
  String paidBy(String who) {
    return '$who';
  }

  @override
  String get noteForCourier => 'Note for courier';

  @override
  String get callReceiver => 'Call receiver';

  @override
  String get yourCourier => 'Your courier';

  @override
  String get deliveryStatusSearching => 'Finding a courier…';

  @override
  String get deliveryStatusAccepted => 'Courier accepted';

  @override
  String get deliveryStatusOnTheWay => 'Courier coming to pick up';

  @override
  String get deliveryStatusArrived => 'Courier at pickup';

  @override
  String get deliveryStatusPickedUp => 'Parcel picked up';

  @override
  String get deliveryStatusDelivered => 'Delivered';

  @override
  String get deliverySearchingNoneYet => 'Asking couriers near you. This usually takes under a minute.';

  @override
  String get noCourierFound => 'No courier accepted this time. Please try again.';

  @override
  String get markParcelCollected => 'Parcel collected';

  @override
  String get markParcelDelivered => 'Parcel delivered';

  @override
  String get serviceAmbulance => 'Ambulance';

  @override
  String get serviceAmbulanceDesc => 'Emergency & medical';

  @override
  String get serviceRide => 'Ride';

  @override
  String get serviceRideDesc => 'Bike & car taxi';

  @override
  String get whereTo => 'Where to?';

  @override
  String get bookRide => 'Book a ride';

  @override
  String get dropLocation => 'Drop location';

  @override
  String get selectDrop => 'Choose where you want to go';

  @override
  String get setDropHere => 'Set drop here';

  @override
  String get chooseVehicle => 'Choose a vehicle';

  @override
  String get rideBike => 'Bike';

  @override
  String get rideBikeDesc => '1 passenger · fastest in traffic';

  @override
  String get rideCar => 'Car';

  @override
  String get rideCarDesc => 'Up to 4 passengers · comfortable';

  @override
  String get noneNearbyNow => 'none nearby right now';

  @override
  String get passengers => 'Passengers';

  @override
  String passengersCount(int count) {
    return '$count passengers';
  }

  @override
  String get noteForRider => 'Note for rider';

  @override
  String bookVehicle(String vehicle) {
    return 'Book $vehicle';
  }

  @override
  String rideRequest(String vehicle) {
    return '$vehicle ride';
  }

  @override
  String get rideCashInfo => 'Pay the fare in cash to the rider at the end of the trip. The fare is shown before you book.';

  @override
  String get rideSafetyNote => 'For a medical emergency use Ambulance, not Ride.';

  @override
  String get rideStatusSearching => 'Finding a rider…';

  @override
  String get rideStatusAccepted => 'Rider accepted';

  @override
  String get rideStatusOnTheWay => 'Rider on the way';

  @override
  String get rideStatusArrived => 'Rider has arrived';

  @override
  String get rideStatusStarted => 'Trip started';

  @override
  String get rideSearchingNoneYet => 'Asking riders near you. This usually takes under a minute.';

  @override
  String get noRiderFound => 'No rider accepted this time. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get yourRider => 'Your rider';

  @override
  String get markRideStarted => 'Start trip';

  @override
  String get markRideCompleted => 'End trip';

  @override
  String get stepVehicle => 'Vehicle';

  @override
  String get whatDoYouDrive => 'What do you drive?';

  @override
  String get vehicleAmbulance => 'Ambulance';

  @override
  String get ambulanceDriverNote => 'You will receive ambulance requests only.';

  @override
  String get rideDriverNote => 'You will receive ride requests for this vehicle only. Licence, bluebook and insurance are required.';

  @override
  String get vehicleModelColour => 'Vehicle model and colour';

  @override
  String get bikeModelHint => 'e.g. Honda Shine, black';

  @override
  String get carModelHint => 'e.g. Hyundai i10, white';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm => 'This permanently deletes your AmbuLink account, profile, emergency contacts and driver documents. Past trips are kept without your name and phone number. This cannot be undone.';

  @override
  String get accountDeleted => 'Your account has been deleted';

  @override
  String get earningsToday => 'Today';

  @override
  String get earningsMonth => 'This month';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get caseMedical => 'Medical';

  @override
  String get caseMedicalDesc => 'Illness, pregnancy, breathing or heart problem';

  @override
  String get caseAccident => 'Accident';

  @override
  String get caseAccidentDesc => 'Road accident, fall or injury';

  @override
  String get howManyInjured => 'How many people are injured?';

  @override
  String injuredPeople(int count) {
    return '$count injured';
  }

  @override
  String get whoNeedsAmbulance => 'Who needs the ambulance?';

  @override
  String get forMyself => 'Myself';

  @override
  String get forMyselfDesc => 'I am the patient';

  @override
  String get forSomeoneIKnow => 'Family or friend';

  @override
  String get forSomeoneIKnowDesc => 'Someone I know';

  @override
  String get forBystander => 'Someone I don\'t know';

  @override
  String get forBystanderDesc => 'I am at the scene, e.g. I saw a road accident';

  @override
  String get requesterSharedNotice => 'Your number is shared with the driver so they can call you and find the exact spot.';

  @override
  String get patientNameUnknownHint => 'Leave blank if you do not know the name';

  @override
  String requestedBy(String who) {
    return 'Requested by: $who';
  }

  @override
  String get requesterLabel => 'Requester';

  @override
  String get sawAccident => 'Saw an accident?';

  @override
  String get sawAccidentDesc => 'Call an ambulance for someone else, even a stranger';

  @override
  String get drivingExperience => 'Driving experience';

  @override
  String get experienceLt1 => 'Less than 1 year';

  @override
  String experienceYears(String range) {
    return '$range years';
  }

  @override
  String get licenceExpired => 'Your driving licence has expired. Renew it before registering.';

  @override
  String get bluebookValidUntil => 'Bluebook valid until (renewal date)';

  @override
  String get bluebookExpired => 'The ambulance bluebook has expired. Renew it before registering.';

  @override
  String get patientMode => 'Patient mode';

  @override
  String get driverMode => 'Driver mode';

  @override
  String get yourNameTitle => 'Welcome! What\'s your name?';

  @override
  String get modeSwitchHint => 'You start in Patient mode. If you drive an ambulance, switch to Driver mode from the home screen any time and register with your licence and bluebook.';
}
