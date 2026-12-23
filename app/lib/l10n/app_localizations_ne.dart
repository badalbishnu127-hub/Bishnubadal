// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appName => 'AMBULINK';

  @override
  String get tagline => 'हरेक सेकेन्डले जीवन बचाउँछ।';

  @override
  String get continueLabel => 'जारी राख्नुहोस्';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get confirm => 'पुष्टि गर्नुहोस्';

  @override
  String get save => 'सेभ गर्नुहोस्';

  @override
  String get retry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get close => 'बन्द गर्नुहोस्';

  @override
  String get next => 'अर्को';

  @override
  String get back => 'पछाडि';

  @override
  String get submit => 'पेश गर्नुहोस्';

  @override
  String get edit => 'सम्पादन';

  @override
  String get delete => 'मेटाउनुहोस्';

  @override
  String get yes => 'हो';

  @override
  String get no => 'होइन';

  @override
  String get loading => 'लोड हुँदैछ…';

  @override
  String get required => 'आवश्यक';

  @override
  String get optional => 'ऐच्छिक';

  @override
  String get somethingWentWrong =>
      'केही गडबड भयो। कृपया फेरि प्रयास गर्नुहोस्।';

  @override
  String get noInternet => 'इन्टरनेट जडान छैन। केही सुविधा काम नगर्न सक्छन्।';

  @override
  String get configMissingTitle => 'सेटअप आवश्यक';

  @override
  String get configMissingBody =>
      'AMBULINK ब्याकएन्डसँग जोडिन सकेन। यो बिल्डमा Firebase कन्फिगर गरिएको छैन। docs/SETUP.md हेर्नुहोस्।';

  @override
  String get welcomeTitle => 'हरेक सेकेन्ड महत्त्वपूर्ण हुँदा एम्बुलेन्स सहयोग';

  @override
  String get welcomeBody =>
      'नजिकको प्रमाणित एम्बुलेन्स बोलाउनुहोस्, लाइभ ट्र्याक गर्नुहोस् र परिवारसँग यात्रा साझा गर्नुहोस्।';

  @override
  String get welcomePoint1 => 'प्रमाणित एम्बुलेन्स चालकहरू';

  @override
  String get welcomePoint2 => 'गम्भीर अनुरोधलाई सर्वोच्च प्राथमिकता';

  @override
  String get welcomePoint3 => 'लाइभ ट्र्याकिङ र सिधा फोन';

  @override
  String get getStarted => 'सुरु गर्नुहोस्';

  @override
  String get emergencyDisclaimer =>
      'AMBULINK ले तपाईंलाई स्वतन्त्र एम्बुलेन्स सेवा प्रदायकसँग जोड्छ। यसले उपलब्धता वा आगमन समयको ग्यारेन्टी गर्दैन र यो चिकित्सा सेवा होइन। जीवन जोखिममा भए तुरुन्त १०२ मा फोन गर्नुहोस्।';

  @override
  String get call102 => '१०२ मा फोन गर्नुहोस् (एम्बुलेन्स)';

  @override
  String callNumber(String number) {
    return '$number मा फोन गर्नुहोस्';
  }

  @override
  String get loginTitle => 'साइन इन';

  @override
  String get loginSubtitle =>
      'आफ्नो मोबाइल नम्बर प्रयोग गर्नुहोस्। हामी SMS मार्फत एक पटकको कोड पठाउँछौं।';

  @override
  String get mobileNumber => 'मोबाइल नम्बर';

  @override
  String get mobileHint => '98XXXXXXXX';

  @override
  String get invalidPhone => 'सही मोबाइल नम्बर लेख्नुहोस्';

  @override
  String get sendOtp => 'कोड पठाउनुहोस्';

  @override
  String get orDivider => 'वा';

  @override
  String get continueWithGoogle => 'Google बाट जारी राख्नुहोस्';

  @override
  String get googleNeedsPhone =>
      'प्रमाणित मोबाइल नम्बर अनिवार्य छ। Google साइन इनपछि तपाईंले नम्बर प्रमाणित गर्नुहुनेछ।';

  @override
  String get troubleSigningIn => 'खातामा पहुँच छैन?';

  @override
  String get otpTitle => 'प्रमाणीकरण कोड लेख्नुहोस्';

  @override
  String otpSubtitle(String phone) {
    return 'हामीले $phone मा ६ अंकको कोड पठायौं';
  }

  @override
  String get otpHint => '६ अंकको कोड';

  @override
  String get invalidOtp => '६ अंकको कोड लेख्नुहोस्';

  @override
  String get verify => 'प्रमाणित गर्नुहोस्';

  @override
  String get resendCode => 'कोड फेरि पठाउनुहोस्';

  @override
  String resendIn(int seconds) {
    return '$seconds सेकेन्डमा फेरि पठाउनुहोस्';
  }

  @override
  String get changeNumber => 'नम्बर परिवर्तन';

  @override
  String get linkPhoneTitle => 'मोबाइल नम्बर प्रमाणित गर्नुहोस्';

  @override
  String get linkPhoneBody =>
      'सुरक्षाका लागि, चालक र बिरामीले एकअर्कालाई सम्पर्क गर्न सकून् भनेर हरेक AMBULINK खातामा प्रमाणित मोबाइल नम्बर चाहिन्छ।';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get authErrorInvalidCode => 'कोड गलत छ वा म्याद सकियो।';

  @override
  String get authErrorTooMany =>
      'धेरै प्रयास भयो। केही समय पर्खेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get authErrorPhoneInUse =>
      'यो नम्बर अर्को खातासँग जोडिएको छ। सोही नम्बरबाट साइन इन गर्नुहोस्।';

  @override
  String get authErrorGeneric => 'साइन इन असफल भयो। फेरि प्रयास गर्नुहोस्।';

  @override
  String get recoveryTitle => 'खाता पुनःप्राप्ति';

  @override
  String get recoveryIntro => 'तपाईंको अवस्था अनुसार विकल्प छान्नुहोस्।';

  @override
  String get recoveryLostGoogle =>
      'Google मा पहुँच छैन? दर्ता गरिएको मोबाइल नम्बरबाट साइन इन गर्नुहोस्। खाता उही हो।';

  @override
  String get recoveryLostPhone =>
      'नम्बर फेरियो वा हरायो? जोडिएको भए Google बाट साइन इन गरी प्रोफाइलमा नम्बर अपडेट गर्नुहोस्।';

  @override
  String get recoveryLostBoth =>
      'दुवै हरायो? पुनःप्राप्ति अनुरोध पठाउनुहोस्, सहयोग टोलीले तपाईंको पहिचान प्रमाणित गर्नेछ।';

  @override
  String get registeredPhone => 'दर्ता गरिएको मोबाइल नम्बर';

  @override
  String get contactPhone => 'अहिले सम्पर्क गर्न मिल्ने नम्बर';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get emailOptional => 'इमेल (ऐच्छिक)';

  @override
  String get details => 'विवरण';

  @override
  String get sendRequest => 'अनुरोध पठाउनुहोस्';

  @override
  String recoverySent(String ref) {
    return 'अनुरोध पठाइयो। सन्दर्भ: $ref। सहयोग टोलीले सम्पर्क गर्नेछ।';
  }

  @override
  String get chooseRoleTitle => 'तपाईं AMBULINK कसरी प्रयोग गर्नुहुन्छ?';

  @override
  String get rolePatient => 'मलाई एम्बुलेन्स चाहिन्छ';

  @override
  String get rolePatientDesc =>
      'आफ्नो वा अरूका लागि एम्बुलेन्स बोलाउनुहोस् र ट्र्याक गर्नुहोस्।';

  @override
  String get roleDriver => 'म एम्बुलेन्स चालक हुँ';

  @override
  String get roleDriverDesc =>
      'एम्बुलेन्स दर्ता गर्नुहोस्, प्रमाणित हुनुहोस् र नजिकका अनुरोध पाउनुहोस्।';

  @override
  String get roleIsPermanent =>
      'पछि आफैं भूमिका परिवर्तन गर्न मिल्दैन। आवश्यक परे सहयोगमा सम्पर्क गर्नुहोस्।';

  @override
  String hello(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get findAmbulance => 'एम्बुलेन्स खोज्नुहोस्';

  @override
  String get findAmbulanceDesc =>
      'सामान्य वा जरुरी यात्राका लागि बुक गर्नुहोस्';

  @override
  String get emergency => 'आपतकाल';

  @override
  String get emergencyDesc => 'गम्भीर — नजिकका एम्बुलेन्सलाई अहिले नै सूचना';

  @override
  String get activeBooking => 'सक्रिय अनुरोध';

  @override
  String get viewTrip => 'यात्रा हेर्नुहोस्';

  @override
  String get bookingHistory => 'बुकिङ इतिहास';

  @override
  String get emergencyContacts => 'आपतकालीन सम्पर्क';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get settings => 'सेटिङ';

  @override
  String get home => 'गृह';

  @override
  String get trips => 'यात्राहरू';

  @override
  String get earnings => 'आम्दानी';

  @override
  String get notifications => 'सूचनाहरू';

  @override
  String get noNotifications => 'अहिलेसम्म कुनै सूचना छैन';

  @override
  String get pickup => 'पिकअप';

  @override
  String get destination => 'गन्तव्य';

  @override
  String get currentLocation => 'हालको स्थान';

  @override
  String get useMyLocation => 'मेरो स्थान प्रयोग गर्नुहोस्';

  @override
  String get searchDestination => 'अस्पताल वा ठाउँ खोज्नुहोस्';

  @override
  String get pickOnMap => 'पिन राख्न नक्सा सार्नुहोस्';

  @override
  String get setPickupHere => 'यहाँ पिकअप राख्नुहोस्';

  @override
  String get setDestinationHere => 'यहाँ गन्तव्य राख्नुहोस्';

  @override
  String get destinationOptionalCritical => 'गन्तव्य (गम्भीरका लागि ऐच्छिक)';

  @override
  String get ambulanceType => 'एम्बुलेन्सको प्रकार';

  @override
  String get typeAny => 'जुनसुकै';

  @override
  String get typeBasic => 'आधारभूत (BLS)';

  @override
  String get typeAdvanced => 'उन्नत (ALS)';

  @override
  String get typeIcu => 'ICU';

  @override
  String get typeNeonatal => 'नवजात शिशु';

  @override
  String get typeMortuary => 'शव वाहन';

  @override
  String get patientCondition => 'बिरामीको अवस्था';

  @override
  String get conditionNormal => 'सामान्य';

  @override
  String get conditionNormalDesc => 'नियमित चिकित्सा यातायात';

  @override
  String get conditionMedium => 'मध्यम';

  @override
  String get conditionMediumDesc => 'जरुरी चिकित्सा यातायात';

  @override
  String get conditionCritical => 'गम्भीर';

  @override
  String get conditionCriticalDesc => 'तत्काल आपतकालीन सहायता';

  @override
  String get notesForDriver => 'चालकका लागि नोट (तल्ला, चिनारी, आवश्यकता)';

  @override
  String get patientName => 'बिरामीको नाम';

  @override
  String get contactNumber => 'सम्पर्क नम्बर';

  @override
  String nearbyAmbulances(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'नजिकै $count एम्बुलेन्स',
      one: 'नजिकै १ एम्बुलेन्स',
      zero: 'नजिकै कुनै एम्बुलेन्स देखिएन',
    );
    return '$_temp0';
  }

  @override
  String nearestEta(int minutes) {
    return 'सबैभन्दा नजिकको करिब $minutes मिनेट टाढा (अनुमानित)';
  }

  @override
  String get estimatedFare => 'अनुमानित भाडा';

  @override
  String fareRange(String low, String high) {
    return 'रु $low – $high';
  }

  @override
  String get cashPayment => 'चालकलाई नगद भुक्तानी';

  @override
  String get approxNote => 'अनुमानित। अन्तिम रकम चालकसँग तय हुन्छ।';

  @override
  String get requestAmbulance => 'एम्बुलेन्स अनुरोध गर्नुहोस्';

  @override
  String get requestCritical => 'गम्भीर एम्बुलेन्स अनुरोध';

  @override
  String get confirmRequestTitle => 'अनुरोध पठाउने?';

  @override
  String get confirmCriticalBody =>
      'नजिकका प्रमाणित एम्बुलेन्सलाई तुरुन्त सूचना जानेछ। जीवन जोखिममा भए १०२ मा पनि फोन गर्नुहोस्।';

  @override
  String get alreadyActive => 'तपाईंको एउटा अनुरोध पहिले नै सक्रिय छ।';

  @override
  String get locationNeeded => 'नजिकका एम्बुलेन्स खोज्न स्थान अनुमति आवश्यक छ।';

  @override
  String get locationServicesOff => 'स्थान सेवा बन्द छ।';

  @override
  String get openSettings => 'सेटिङ खोल्नुहोस्';

  @override
  String get grantPermission => 'स्थान अनुमति दिनुहोस्';

  @override
  String get selectDestination => 'कृपया गन्तव्य छान्नुहोस्';

  @override
  String get emergencyTitle => 'आपतकाल';

  @override
  String get emergencyCallFirst =>
      'जीवन जोखिममा? अहिले नै १०२ मा फोन गर्नुहोस्।';

  @override
  String get emergencyCallFirstBody =>
      'आपतकालीन सेवामा सिधै फोन गर्नु सहयोग पाउने सबैभन्दा छिटो तरिका हो। तपाईं नजिकका AMBULINK एम्बुलेन्सलाई पनि सूचना दिन सक्नुहुन्छ।';

  @override
  String get sendingYourLocation =>
      'स्वीकार गर्ने चालकसँग तपाईंको हालको स्थान साझा हुनेछ।';

  @override
  String get police100 => 'प्रहरी १००';

  @override
  String get statusSearching => 'एम्बुलेन्स खोज्दै';

  @override
  String get statusDriverAssigned => 'चालक तोकियो';

  @override
  String get statusAccepted => 'अनुरोध स्वीकार भयो';

  @override
  String get statusOnTheWay => 'बाटोमा';

  @override
  String get statusArrived => 'पिकअपमा आइपुग्यो';

  @override
  String get statusPickedUp => 'बिरामी लिइयो';

  @override
  String get statusReachedHospital => 'अस्पताल पुगियो';

  @override
  String get statusCompleted => 'यात्रा सम्पन्न';

  @override
  String get statusCancelled => 'रद्द भयो';

  @override
  String searchingDetail(String km) {
    return '$km कि.मी. भित्रका प्रमाणित एम्बुलेन्सलाई सूचना दिँदै…';
  }

  @override
  String get searchingNoneYet =>
      'अहिलेसम्म कुनै एम्बुलेन्सले स्वीकार गरेको छैन। हामी खोजी जारी राख्दै क्षेत्र बढाउँदैछौं।';

  @override
  String get noDriverFound =>
      'कुनै एम्बुलेन्स उपलब्ध भएन। आपतकाल हो भने अहिले नै १०२ मा फोन गर्नुहोस्।';

  @override
  String etaApprox(int minutes) {
    return 'करिब $minutes मिनेटमा आइपुग्ने (अनुमानित)';
  }

  @override
  String distanceKm(String km) {
    return '$km कि.मी.';
  }

  @override
  String get yourDriver => 'तपाईंको चालक';

  @override
  String get callDriver => 'चालकलाई फोन';

  @override
  String get callPatient => 'बिरामीलाई फोन';

  @override
  String get shareTrip => 'आपतकालीन सम्पर्कसँग साझा गर्नुहोस्';

  @override
  String shareMessage(String status, String pickup, String link) {
    return 'AMBULINK अपडेट: $status। पिकअप: $pickup। स्थान: $link';
  }

  @override
  String get cancelRequest => 'अनुरोध रद्द गर्नुहोस्';

  @override
  String get cancelReasonTitle => 'किन रद्द गर्दै हुनुहुन्छ?';

  @override
  String get reasonChangedMind => 'विचार बदलियो';

  @override
  String get reasonOtherTransport => 'अर्को साधन भेटियो';

  @override
  String get reasonDriverFar => 'चालक धेरै टाढा छ';

  @override
  String get reasonDriverNotResponding => 'चालकले जवाफ दिएन';

  @override
  String get reasonWrongLocation => 'गलत स्थान';

  @override
  String get reasonEmergencyServices => 'आपतकालीन सेवामा फोन गरें';

  @override
  String get reasonOther => 'अन्य';

  @override
  String get cancelledBySystem => 'समयमै कुनै एम्बुलेन्सले स्वीकार गरेन।';

  @override
  String get rateTrip => 'यात्राको मूल्याङ्कन गर्नुहोस्';

  @override
  String get rateComment => 'टिप्पणी (ऐच्छिक)';

  @override
  String get thanksForRating => 'प्रतिक्रियाका लागि धन्यवाद';

  @override
  String get vehicle => 'सवारी';

  @override
  String get rating => 'मूल्याङ्कन';

  @override
  String get tripDetails => 'यात्रा विवरण';

  @override
  String get requestedAt => 'अनुरोध गरिएको';

  @override
  String get fare => 'भाडा';

  @override
  String paid(String amount) {
    return '$amount भुक्तानी';
  }

  @override
  String get noBookings => 'अहिलेसम्म कुनै बुकिङ छैन';

  @override
  String get reportProblem => 'समस्या रिपोर्ट गर्नुहोस्';

  @override
  String get addContact => 'सम्पर्क थप्नुहोस्';

  @override
  String get contactName => 'नाम';

  @override
  String get relation => 'नाता';

  @override
  String get noContacts =>
      'आपतकालमा यात्रा साझा गर्न परिवारका सदस्यहरू थप्नुहोस्।';

  @override
  String get maxContacts => 'तपाईं ५ वटासम्म सम्पर्क राख्न सक्नुहुन्छ।';

  @override
  String get driverRegistration => 'चालक दर्ता';

  @override
  String get stepPersonal => 'व्यक्तिगत';

  @override
  String get stepLicence => 'लाइसेन्स';

  @override
  String get stepAmbulance => 'एम्बुलेन्स';

  @override
  String get stepServiceArea => 'सेवा क्षेत्र';

  @override
  String get stepReview => 'समीक्षा';

  @override
  String get profilePhoto => 'प्रोफाइल फोटो';

  @override
  String get takePhoto => 'फोटो खिच्नुहोस्';

  @override
  String get chooseFromGallery => 'ग्यालरीबाट छान्नुहोस्';

  @override
  String get uploading => 'अपलोड हुँदैछ…';

  @override
  String get uploaded => 'अपलोड भयो';

  @override
  String get licenceNumber => 'सवारी चालक अनुमतिपत्र नम्बर';

  @override
  String get licenceExpiry => 'लाइसेन्सको म्याद';

  @override
  String get licencePhoto => 'लाइसेन्सको फोटो';

  @override
  String get registrationNumber => 'एम्बुलेन्स दर्ता नम्बर';

  @override
  String get registrationHint => 'जस्तै: बा १ ज १२३४';

  @override
  String get vehicleModel => 'सवारीको ब्रान्ड / मोडेल';

  @override
  String get vehiclePhoto => 'सवारीको फोटो';

  @override
  String get bluebook => 'ब्लुबुक (दर्ता प्रमाणपत्र)';

  @override
  String get insurance => 'बीमा कागजात';

  @override
  String get permit => 'रुट / सञ्चालन अनुमतिपत्र';

  @override
  String get serviceArea => 'सेवा क्षेत्र';

  @override
  String get noServiceAreas =>
      'अहिलेसम्म सेवा क्षेत्र तोकिएको छैन। सहयोगमा सम्पर्क गर्नुहोस्।';

  @override
  String get emergencyContactName => 'आपतकालीन सम्पर्कको नाम';

  @override
  String get emergencyContactPhone => 'आपतकालीन सम्पर्क नम्बर';

  @override
  String get submitForVerification => 'प्रमाणीकरणका लागि पेश गर्नुहोस्';

  @override
  String get reviewInfo =>
      'प्रशासकले तपाईंका कागजात जाँच गर्नुहुनेछ। स्वीकृति पछि मात्र बिरामीको अनुरोध पाउनुहुनेछ।';

  @override
  String get verificationPending => 'प्रमाणीकरण बाँकी';

  @override
  String get verificationPendingBody =>
      'तपाईंका कागजात समीक्षामा छन्। स्वीकृत भएपछि सूचना दिइनेछ।';

  @override
  String get verificationRejected => 'प्रमाणीकरणमा सुधार आवश्यक';

  @override
  String get verificationApproved => 'प्रमाणित चालक';

  @override
  String get fixAndResubmit => 'कागजात अपडेट गर्नुहोस्';

  @override
  String get completeRegistration => 'दर्ता पूरा गर्नुहोस्';

  @override
  String get completeRegistrationBody =>
      'प्रमाणित हुन लाइसेन्स र एम्बुलेन्सका कागजात थप्नुहोस्।';

  @override
  String get online => 'अनलाइन';

  @override
  String get offline => 'अफलाइन';

  @override
  String get goOnline => 'अनलाइन हुनुहोस्';

  @override
  String get goOffline => 'अफलाइन हुनुहोस्';

  @override
  String get onlineHint =>
      'तपाईं नजिकका बिरामीलाई देखिनुहुन्छ र अनुरोध पाउनुहुनेछ।';

  @override
  String get offlineHint => 'बिरामीको अनुरोध पाउन अनलाइन हुनुहोस्।';

  @override
  String get mustBeVerified =>
      'खाता प्रमाणित भएपछि मात्र अनलाइन हुन सक्नुहुन्छ।';

  @override
  String get backgroundLocationNotice =>
      'अनलाइन हुँदा, बिरामीले तपाईंलाई भेट्टाउन र ट्र्याक गर्न सकून् भनेर AMBULINK ले पृष्ठभूमिमा तपाईंको स्थान साझा गर्छ। साझा हुँदा सूचना देखिन्छ।';

  @override
  String get incomingRequests => 'आएका अनुरोधहरू';

  @override
  String get noRequests => 'अहिले कुनै अनुरोध छैन';

  @override
  String get accept => 'स्वीकार';

  @override
  String get reject => 'अस्वीकार';

  @override
  String expiresIn(int seconds) {
    return '${seconds}s';
  }

  @override
  String awayKm(String km) {
    return '$km कि.मी. टाढा';
  }

  @override
  String get requestTaken => 'यो अनुरोध अब उपलब्ध छैन।';

  @override
  String get currentTrip => 'हालको यात्रा';

  @override
  String get navigateToPickup => 'पिकअपसम्म नेभिगेट';

  @override
  String get navigateToDestination => 'गन्तव्यसम्म नेभिगेट';

  @override
  String get markOnTheWay => 'सुरु — बाटोमा';

  @override
  String get markArrived => 'बिरामीकहाँ आइपुगें';

  @override
  String get markPickedUp => 'बिरामी लिइयो';

  @override
  String get markReachedHospital => 'अस्पताल पुगियो';

  @override
  String get markCompleted => 'यात्रा सम्पन्न';

  @override
  String get withdraw => 'जारी राख्न सक्दिनँ';

  @override
  String get withdrawConfirm =>
      'अनुरोध अन्य एम्बुलेन्समा पठाइनेछ। साँच्चै जारी राख्न नसक्दा मात्र प्रयोग गर्नुहोस्।';

  @override
  String get withdrawReason => 'कारण (जस्तै: गाडी बिग्रियो)';

  @override
  String get cashCollection => 'नगद संकलन';

  @override
  String get amountReceived => 'प्राप्त रकम (रु)';

  @override
  String get recordPayment => 'भुक्तानी रेकर्ड गर्नुहोस्';

  @override
  String get completedTrips => 'सम्पन्न यात्रा';

  @override
  String get cashCollected => 'संकलित नगद';

  @override
  String get patientNotes => 'बिरामीको नोट';

  @override
  String get noDestination => 'गन्तव्य तोकिएको छैन — बिरामीलाई सोध्नुहोस्';

  @override
  String get patientLocationLive => 'बिरामीको लाइभ स्थान';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get notificationPermission => 'सूचना';

  @override
  String get locationPermission => 'स्थान';

  @override
  String get allowed => 'अनुमति छ';

  @override
  String get notAllowed => 'अनुमति छैन';

  @override
  String get about => 'AMBULINK बारे';

  @override
  String get privacy => 'गोपनीयता र सुरक्षा';

  @override
  String get privacyBody =>
      'तपाईंको लाइभ स्थान तपाईंको अनुरोधमा तोकिएको चालक र अधिकृत AMBULINK प्रशासकसँग मात्र साझा हुन्छ। चालकले अनलाइन हुँदा मात्र आफ्नो स्थान साझा गर्छन्।';

  @override
  String get support => 'सहयोग';

  @override
  String get complaintCategory => 'वर्ग';

  @override
  String get complaintMessage => 'समस्या वर्णन गर्नुहोस्';

  @override
  String get complaintSent => 'धन्यवाद। हाम्रो टोलीले समीक्षा गर्नेछ।';

  @override
  String get catService => 'सेवा';

  @override
  String get catDriver => 'चालक';

  @override
  String get catPatient => 'बिरामी';

  @override
  String get catPayment => 'भुक्तानी';

  @override
  String get catApp => 'एप समस्या';

  @override
  String get catSafety => 'सुरक्षा';

  @override
  String get catOther => 'अन्य';

  @override
  String version(String v) {
    return 'संस्करण $v';
  }

  @override
  String get displayName => 'नाम';

  @override
  String get email => 'इमेल';

  @override
  String get phone => 'फोन';

  @override
  String get bloodGroup => 'रक्त समूह';

  @override
  String get profileSaved => 'प्रोफाइल सेभ भयो';

  @override
  String get accountSuspended => 'खाता निलम्बित';

  @override
  String get accountSuspendedBody =>
      'तपाईंको खाता निलम्बित गरिएको छ। कृपया AMBULINK सहयोगमा सम्पर्क गर्नुहोस्।';

  @override
  String get signOutConfirm => 'AMBULINK बाट साइन आउट गर्ने?';

  @override
  String get bookForSomeoneElse => 'अरू कसैको लागि बुक गर्नुहोस्';

  @override
  String get bookForSomeoneElseDesc => 'चालकले तपाईंलाई होइन, यो व्यक्तिलाई फोन गर्नुहुन्छ';

  @override
  String get passenger => 'यात्री';

  @override
  String get passengerName => 'यात्रीको नाम';

  @override
  String get passengerPhone => 'यात्रीको फोन';

  @override
  String bookedBy(String who) {
    return 'बुक गर्ने: $who';
  }

  @override
  String get sender => 'पठाउने';

  @override
  String get senderName => 'पठाउनेको नाम';

  @override
  String get senderPhone => 'पठाउनेको फोन';

  @override
  String get senderDefaultHint => 'पार्सल आफैं दिने भए खाली छोड्नुहोस्';

  @override
  String get itemValue => 'सामानको मूल्य';

  @override
  String get itemValueHint => 'सामानको मूल्य, ताकि कुरियरले कति ध्यान दिने थाहा पाऊन्';

  @override
  String get senderPays => 'पठाउनेले तिर्छ';

  @override
  String get serviceDelivery => 'डेलिभरी';

  @override
  String get serviceDeliveryDesc => 'सामान पठाउनुहोस्';

  @override
  String get sendParcel => 'सामान पठाउनुहोस्';

  @override
  String deliveryBy(String vehicle) {
    return '$vehicle बाट';
  }

  @override
  String sendBy(String vehicle) {
    return '$vehicle बाट पठाउनुहोस्';
  }

  @override
  String get deliveryBikeDesc => 'सानो र मध्यम पार्सल · छिटो';

  @override
  String get deliveryCarDesc => 'ठूलो सामानसहित जुनसुकै साइज';

  @override
  String get deliveryRules => 'नगद, गहना, प्रेस्क्रिप्सन बिनाको औषधि, अवैध वा खतरनाक सामान पठाउन पाइँदैन। कुरियरले पार्सल जाँच्न सक्छ।';

  @override
  String get parcelSize => 'पार्सलको साइज';

  @override
  String get parcelSmall => 'सानो';

  @override
  String get parcelSmallDesc => 'झोलामा अट्ने: कागजात, फोन, खाना (५ केजीसम्म)';

  @override
  String get parcelMedium => 'मध्यम';

  @override
  String get parcelMediumDesc => 'बाइकमा राख्न मिल्ने बाकस (१५ केजीसम्म)';

  @override
  String get parcelLarge => 'ठूलो';

  @override
  String get parcelLargeDesc => 'कार चाहिन्छ (५० केजीसम्म)';

  @override
  String get whatAreYouSending => 'के पठाउँदै हुनुहुन्छ?';

  @override
  String get whatAreYouSendingHint => 'जस्तै कागजात, कपडा, खाना';

  @override
  String get receiver => 'प्रापक';

  @override
  String get receiverName => 'प्रापकको नाम';

  @override
  String get receiverPhone => 'प्रापकको फोन';

  @override
  String get whoPays => 'भाडा कसले तिर्ने?';

  @override
  String get payerMe => 'म तिर्छु';

  @override
  String get payerReceiver => 'प्रापकले तिर्छ';

  @override
  String paidBy(String who) {
    return '$who';
  }

  @override
  String get noteForCourier => 'कुरियरलाई सन्देश';

  @override
  String get callReceiver => 'प्रापकलाई फोन गर्नुहोस्';

  @override
  String get yourCourier => 'तपाईंको कुरियर';

  @override
  String get deliveryStatusSearching => 'कुरियर खोज्दै…';

  @override
  String get deliveryStatusAccepted => 'कुरियरले स्वीकार गर्नुभयो';

  @override
  String get deliveryStatusOnTheWay => 'कुरियर लिन आउँदै';

  @override
  String get deliveryStatusArrived => 'कुरियर पिकअपमा आइपुग्नुभयो';

  @override
  String get deliveryStatusPickedUp => 'पार्सल लिइयो';

  @override
  String get deliveryStatusDelivered => 'पुर्‍याइयो';

  @override
  String get deliverySearchingNoneYet => 'नजिकका कुरियरलाई सोध्दैछौं। प्रायः एक मिनेटभित्र हुन्छ।';

  @override
  String get noCourierFound => 'यस पटक कुनै कुरियरले स्वीकार गरेनन्। फेरि प्रयास गर्नुहोस्।';

  @override
  String get markParcelCollected => 'पार्सल लिएँ';

  @override
  String get markParcelDelivered => 'पार्सल पुर्‍याएँ';

  @override
  String get serviceAmbulance => 'एम्बुलेन्स';

  @override
  String get serviceAmbulanceDesc => 'आपतकालीन र उपचार';

  @override
  String get serviceRide => 'राइड';

  @override
  String get serviceRideDesc => 'बाइक र कार ट्याक्सी';

  @override
  String get whereTo => 'कहाँ जाने?';

  @override
  String get bookRide => 'राइड बुक गर्नुहोस्';

  @override
  String get dropLocation => 'झर्ने ठाउँ';

  @override
  String get selectDrop => 'कहाँ जाने हो छान्नुहोस्';

  @override
  String get setDropHere => 'झर्ने ठाउँ यहाँ राख्नुहोस्';

  @override
  String get chooseVehicle => 'सवारी छान्नुहोस्';

  @override
  String get rideBike => 'बाइक';

  @override
  String get rideBikeDesc => '१ यात्री · जाममा छिटो';

  @override
  String get rideCar => 'कार';

  @override
  String get rideCarDesc => '४ जनासम्म · आरामदायी';

  @override
  String get noneNearbyNow => 'अहिले नजिक छैन';

  @override
  String get passengers => 'यात्री संख्या';

  @override
  String passengersCount(int count) {
    return '$count जना यात्री';
  }

  @override
  String get noteForRider => 'चालकलाई सन्देश';

  @override
  String bookVehicle(String vehicle) {
    return '$vehicle बुक गर्नुहोस्';
  }

  @override
  String rideRequest(String vehicle) {
    return '$vehicle राइड';
  }

  @override
  String get rideCashInfo => 'यात्राको अन्त्यमा भाडा चालकलाई नगदमा तिर्नुहोस्। बुक गर्नुअघि भाडा देखिन्छ।';

  @override
  String get rideSafetyNote => 'उपचारको आपतकालमा राइड होइन, एम्बुलेन्स प्रयोग गर्नुहोस्।';

  @override
  String get rideStatusSearching => 'चालक खोज्दै…';

  @override
  String get rideStatusAccepted => 'चालकले स्वीकार गर्नुभयो';

  @override
  String get rideStatusOnTheWay => 'चालक आउँदै हुनुहुन्छ';

  @override
  String get rideStatusArrived => 'चालक आइपुग्नुभयो';

  @override
  String get rideStatusStarted => 'यात्रा सुरु भयो';

  @override
  String get rideSearchingNoneYet => 'नजिकका चालकलाई सोध्दैछौं। प्रायः एक मिनेटभित्र हुन्छ।';

  @override
  String get noRiderFound => 'यस पटक कुनै चालकले स्वीकार गरेनन्। फेरि प्रयास गर्नुहोस्।';

  @override
  String get tryAgain => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get yourRider => 'तपाईंको चालक';

  @override
  String get markRideStarted => 'यात्रा सुरु गर्नुहोस्';

  @override
  String get markRideCompleted => 'यात्रा सकियो';

  @override
  String get stepVehicle => 'सवारी';

  @override
  String get whatDoYouDrive => 'तपाईं के चलाउनुहुन्छ?';

  @override
  String get vehicleAmbulance => 'एम्बुलेन्स';

  @override
  String get ambulanceDriverNote => 'तपाईंले एम्बुलेन्स अनुरोध मात्र पाउनुहुन्छ।';

  @override
  String get rideDriverNote => 'तपाईंले यो सवारीको राइड अनुरोध मात्र पाउनुहुन्छ। लाइसेन्स, ब्लुबुक र बीमा अनिवार्य छ।';

  @override
  String get vehicleModelColour => 'सवारीको मोडेल र रङ';

  @override
  String get bikeModelHint => 'जस्तै Honda Shine, कालो';

  @override
  String get carModelHint => 'जस्तै Hyundai i10, सेतो';

  @override
  String get deleteAccount => 'खाता मेटाउनुहोस्';

  @override
  String get deleteAccountConfirm => 'यसले तपाईंको AmbuLink खाता, प्रोफाइल, आपतकालीन सम्पर्क र चालक कागजात सधैंका लागि मेटाउँछ। पुराना यात्राहरू तपाईंको नाम र फोन नम्बर बिना राखिन्छन्। यो फिर्ता गर्न सकिँदैन।';

  @override
  String get accountDeleted => 'तपाईंको खाता मेटाइयो';

  @override
  String get earningsToday => 'आज';

  @override
  String get earningsMonth => 'यो महिना';

  @override
  String get whatHappened => 'के भयो?';

  @override
  String get caseMedical => 'स्वास्थ्य समस्या';

  @override
  String get caseMedicalDesc => 'बिरामी, सुत्केरी, सास वा मुटुको समस्या';

  @override
  String get caseAccident => 'दुर्घटना';

  @override
  String get caseAccidentDesc => 'सडक दुर्घटना, लडेको वा चोटपटक';

  @override
  String get howManyInjured => 'कति जना घाइते छन्?';

  @override
  String injuredPeople(int count) {
    return '$count जना घाइते';
  }

  @override
  String get whoNeedsAmbulance => 'एम्बुलेन्स कसलाई चाहिएको हो?';

  @override
  String get forMyself => 'म आफैंलाई';

  @override
  String get forMyselfDesc => 'बिरामी म नै हुँ';

  @override
  String get forSomeoneIKnow => 'परिवार वा साथी';

  @override
  String get forSomeoneIKnowDesc => 'मैले चिनेको व्यक्ति';

  @override
  String get forBystander => 'नचिनेको व्यक्ति';

  @override
  String get forBystanderDesc => 'म घटनास्थलमा छु, जस्तै सडक दुर्घटना देखें';

  @override
  String get requesterSharedNotice => 'चालकले फोन गरेर ठ्याक्कै ठाउँ पत्ता लगाउन सकून् भनेर तपाईंको नम्बर चालकलाई दिइन्छ।';

  @override
  String get patientNameUnknownHint => 'नाम थाहा छैन भने खाली छोड्नुहोस्';

  @override
  String requestedBy(String who) {
    return 'अनुरोध गर्ने: $who';
  }

  @override
  String get requesterLabel => 'अनुरोध गर्ने';

  @override
  String get sawAccident => 'दुर्घटना देख्नुभयो?';

  @override
  String get sawAccidentDesc => 'अरूका लागि, नचिनेको व्यक्तिका लागि पनि एम्बुलेन्स बोलाउनुहोस्';

  @override
  String get drivingExperience => 'सवारी चलाएको अनुभव';

  @override
  String get experienceLt1 => '१ वर्षभन्दा कम';

  @override
  String experienceYears(String range) {
    return '$range वर्ष';
  }

  @override
  String get licenceExpired => 'तपाईंको सवारी चालक अनुमतिपत्रको म्याद सकिएको छ। दर्ता गर्नुअघि नवीकरण गर्नुहोस्।';

  @override
  String get bluebookValidUntil => 'ब्लुबुक मान्य मिति (नवीकरण मिति)';

  @override
  String get bluebookExpired => 'एम्बुलेन्सको ब्लुबुकको म्याद सकिएको छ। दर्ता गर्नुअघि नवीकरण गर्नुहोस्।';

  @override
  String get patientMode => 'बिरामी मोड';

  @override
  String get driverMode => 'चालक मोड';

  @override
  String get yourNameTitle => 'स्वागत छ! तपाईंको नाम के हो?';

  @override
  String get modeSwitchHint => 'तपाईं बिरामी मोडबाट सुरु गर्नुहुन्छ। एम्बुलेन्स चलाउनुहुन्छ भने होम स्क्रिनबाट जुनसुकै बेला चालक मोडमा जानुहोस् र लाइसेन्स तथा ब्लुबुकसहित दर्ता गर्नुहोस्।';
}
