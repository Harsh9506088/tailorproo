// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'TailorPro';

  @override
  String get loginSubtitle => 'अपनी दुकान मैनेज करने के लिए लॉगिन करें';

  @override
  String get loginWelcomeBack => 'वापसी पर स्वागत है';

  @override
  String get loginInstruction =>
      'जारी रखने के लिए अपना मोबाइल नंबर और पासवर्ड डालें';

  @override
  String get mobileNumberLabel => 'मोबाइल नंबर';

  @override
  String get mobileNumberHint => '98765 43210';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get passwordHint => 'अपना पासवर्ड डालें';

  @override
  String get loginButton => 'लॉगिन करें';

  @override
  String get agreeToTermsPrefix => 'जारी रखने पर, आप हमारी ';

  @override
  String get termsAndPrivacy => 'शर्तों और गोपनीयता नीति';

  @override
  String get noAccountPrefix => 'खाता नहीं है? ';

  @override
  String get signUp => 'साइन अप करें';

  @override
  String get errPleaseEnterMobile => 'कृपया अपना मोबाइल नंबर डालें';

  @override
  String get errValidMobile10Digit => '10 अंकों का सही नंबर डालें';

  @override
  String get errValidMobile => 'मान्य मोबाइल नंबर डालें';

  @override
  String get errPleaseEnterPassword => 'कृपया अपना पासवर्ड डालें';

  @override
  String get errPasswordMinLength => 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए';

  @override
  String get errSomethingWentWrong => 'कुछ गलत हो गया';

  @override
  String get signupHeaderTitle => 'अपना दुकान खाता बनाएं';

  @override
  String get shopNameLabel => 'दुकान का नाम';

  @override
  String get shopNameHint => 'अपनी दुकान का नाम डालें';

  @override
  String get ownerNameLabel => 'मालिक का नाम';

  @override
  String get ownerNameHint => 'मालिक का नाम डालें';

  @override
  String get createPasswordHint => 'पासवर्ड बनाएं';

  @override
  String get addressLabel => 'पता';

  @override
  String get addressHint => 'अपनी दुकान का पता डालें';

  @override
  String get signupButton => 'साइन अप करें';

  @override
  String get alreadyHaveAccountPrefix => 'पहले से खाता है? ';

  @override
  String get loginLink => 'लॉगिन करें';

  @override
  String get takePhoto => 'फोटो लें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String errPleaseEnterField(String field) {
    return 'कृपया अपना $field डालें';
  }

  @override
  String get errPleaseEnterPasswordSignup => 'कृपया एक पासवर्ड डालें';

  @override
  String get navHome => 'होम';

  @override
  String get navOrders => 'ऑर्डर';

  @override
  String get navCustomers => 'ग्राहक';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get homeGreeting => 'नमस्ते';

  @override
  String get homeSubtitle => 'आप क्या करना चाहते हैं?';

  @override
  String get actionNewOrder => 'नया ऑर्डर';

  @override
  String get actionAddCustomer => 'ग्राहक जोड़ें';

  @override
  String get actionCustomers => 'ग्राहक';

  @override
  String get actionMeasurement => 'माप';

  @override
  String get statTotalOrders => 'कुल ऑर्डर';

  @override
  String get statTotalCustomers => 'कुल ग्राहक';

  @override
  String get dashboardLoadErrorTitle => 'डैशबोर्ड लोड नहीं हो सका';

  @override
  String get sessionExpired =>
      'आपका लॉगिन समाप्त हो गया है। कृपया फिर से लॉगिन करें।';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get showingLastKnownNumbers =>
      'पिछले ज्ञात आंकड़े दिखाए जा रहे हैं — रिफ्रेश करने के लिए टैप करें';

  @override
  String get todaysDelivery => 'आज की डिलीवरी';

  @override
  String get noDeliveriesToday => 'आज कोई डिलीवरी नहीं है';

  @override
  String dueDateLabel(String date) {
    return 'देय $date';
  }

  @override
  String orderedDateLabel(String date) {
    return 'ऑर्डर किया $date';
  }

  @override
  String balanceDueLabel(String amount) {
    return 'शेष राशि ₹$amount';
  }

  @override
  String get fullyPaid => 'पूरा भुगतान हो गया';

  @override
  String get profileTitle => 'प्रोफाइल';

  @override
  String get failedToLoadProfile => 'प्रोफाइल लोड करने में विफल';

  @override
  String get phoneLabel => 'फोन';

  @override
  String get shopIdLabel => 'दुकान आईडी';

  @override
  String get statusLabel => 'स्थिति';

  @override
  String get activeStatus => 'सक्रिय';

  @override
  String get inactiveStatus => 'निष्क्रिय';

  @override
  String get editProfile => 'प्रोफाइल संपादित करें';

  @override
  String get errSelectCustomer => 'कृपया एक ग्राहक चुनें';

  @override
  String get errAddGarmentCategory => 'कृपया कम से कम एक श्रेणी जोड़ें';

  @override
  String get errSelectDeliveryDate => 'कृपया डिलीवरी की तारीख चुनें';

  @override
  String get errValidTotalAmount => 'कृपया सही कुल राशि डालें';

  @override
  String errNoMeasurementTemplate(String garment) {
    return '$garment के लिए माप टेम्पलेट नहीं है — पहले एक जोड़ें';
  }

  @override
  String errValidUnitPriceFor(String garment) {
    return '$garment के लिए सही यूनिट मूल्य डालें';
  }

  @override
  String get speechNotAvailable => 'आवाज़ पहचान उपलब्ध नहीं है';

  @override
  String failedToPickImage(String error) {
    return 'फोटो चुनने में विफल: $error';
  }

  @override
  String get newCategoryTitle => 'नई श्रेणी';

  @override
  String get categoryNameHint => 'जैसे कुर्ता, ब्लेज़र, ब्लाउज़';

  @override
  String get shortDescriptionOptionalHint => 'संक्षिप्त विवरण (वैकल्पिक)';

  @override
  String get categoryLabel => 'श्रेणी';

  @override
  String get addCategoryButton => 'श्रेणी जोड़ें';

  @override
  String categoryAddedSuccess(String name) {
    return '$name सफलतापूर्वक जोड़ा गया';
  }

  @override
  String get failedToAddCategory => 'श्रेणी जोड़ने में विफल';

  @override
  String get addMeasurementFieldTitle => 'माप फ़ील्ड जोड़ें';

  @override
  String forGarmentLabel(String garment) {
    return '$garment के लिए';
  }

  @override
  String get fieldNameHint => 'जैसे छाती';

  @override
  String get unitInch => 'इंच';

  @override
  String get unitCm => 'सेमी';

  @override
  String get saveMeasurementFieldButton => 'माप फ़ील्ड सहेजें';

  @override
  String get errEnterFieldName => 'कृपया फ़ील्ड का नाम डालें';

  @override
  String get measurementFieldAddedSuccess => 'माप फ़ील्ड सफलतापूर्वक जोड़ी गई';

  @override
  String get failedToAddMeasurementField => 'माप फ़ील्ड जोड़ने में विफल';

  @override
  String get newOrderTitle => 'नया ऑर्डर';

  @override
  String orderCreatedSuccess(String number) {
    return 'ऑर्डर $number सफलतापूर्वक बनाया गया';
  }

  @override
  String orderUpdatedSuccess(String number) {
    return 'ऑर्डर $number सफलतापूर्वक अपडेट किया गया';
  }

  @override
  String get failedToCreateOrder => 'ऑर्डर बनाने में विफल';

  @override
  String get failedToUpdateOrder => 'ऑर्डर अपडेट करने में विफल';

  @override
  String get sectionCustomer => 'ग्राहक';

  @override
  String get sectionCategorySizes => 'श्रेणी और माप';

  @override
  String get sectionReferencePhoto => 'संदर्भ फोटो';

  @override
  String get sectionPriority => 'प्राथमिकता';

  @override
  String get sectionDeliveryPayment => 'डिलीवरी और भुगतान';

  @override
  String get sectionNotes => 'नोट्स';

  @override
  String get selectCustomerButton => 'ग्राहक चुनें';

  @override
  String get changeLabel => 'बदलें';

  @override
  String get failedToLoadCategories => 'श्रेणियाँ लोड करने में विफल';

  @override
  String get addChipLabel => 'जोड़ें';

  @override
  String get unitPriceLabel => 'यूनिट मूल्य';

  @override
  String get unitPriceHint => 'जैसे 750';

  @override
  String get descriptionOptionalLabel => 'विवरण (वैकल्पिक)';

  @override
  String get descriptionHint => 'जैसे कॉटन कपड़ा';

  @override
  String get noSizesYet => 'अभी तक कोई माप नहीं — नीचे एक जोड़ें।';

  @override
  String get checkingPreviousMeasurements => 'पिछले माप जाँचे जा रहे हैं...';

  @override
  String get addReferencePhotoHint => 'डिज़ाइन / संदर्भ फोटो जोड़ें';

  @override
  String get deliveryDateLabel => 'डिलीवरी की तारीख';

  @override
  String get selectDeliveryDateHint => 'डिलीवरी की तारीख चुनें';

  @override
  String get totalAmountLabel => 'कुल राशि';

  @override
  String get totalAmountHint => 'जैसे 2500';

  @override
  String get advanceAmountLabel => 'एडवांस राशि';

  @override
  String get advanceAmountHint => 'जैसे 500';

  @override
  String get discountAmountOptionalLabel => 'छूट राशि (वैकल्पिक)';

  @override
  String get discountAmountHint => 'जैसे 100';

  @override
  String get specialInstructionsLabel => 'विशेष निर्देश';

  @override
  String get specialInstructionsHint =>
      'कोई अतिरिक्त जानकारी जो दर्जी को पता होनी चाहिए';

  @override
  String get createOrderButton => 'ऑर्डर बनाएं';

  @override
  String get updateOrderButton => 'ऑर्डर अपडेट करें';

  @override
  String get selectCustomerSheetTitle => 'ग्राहक चुनें';

  @override
  String get searchByNameOrNumberHint => 'नाम या नंबर से खोजें';

  @override
  String get failedToLoadCustomers => 'ग्राहक लोड करने में विफल';

  @override
  String get noMatchingCustomer => 'कोई मेल खाता ग्राहक नहीं';

  @override
  String get addNewCustomerButton => 'नया ग्राहक जोड़ें';

  @override
  String get errEnterName => 'कृपया नाम डालें';

  @override
  String get errEnterNumber => 'कृपया नंबर डालें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get enterCustomerNameHint => 'ग्राहक का नाम डालें';

  @override
  String get enterPhoneNumberHint => 'फोन नंबर डालें';

  @override
  String get addressOptionalLabel => 'पता (वैकल्पिक)';

  @override
  String get enterAddressHint => 'पता डालें';

  @override
  String get saveCustomerButton => 'ग्राहक सहेजें';

  @override
  String get failedToAddCustomer => 'ग्राहक जोड़ने में विफल';

  @override
  String get takePhotoOption => 'फोटो लें';

  @override
  String get chooseFromGalleryOption => 'गैलरी से चुनें';

  @override
  String get profileUpdatedSuccess => 'प्रोफाइल सफलतापूर्वक अपडेट हुई';

  @override
  String get failedToUpdateProfile => 'प्रोफाइल अपडेट करने में विफल';

  @override
  String get editProfileTitle => 'प्रोफाइल संपादित करें';

  @override
  String get fullNameHint => 'पूरा नाम';

  @override
  String get errNameRequired => 'नाम आवश्यक है';

  @override
  String get mobileNumberHintShort => 'मोबाइल नंबर';

  @override
  String get errMobileRequired => 'मोबाइल नंबर आवश्यक है';

  @override
  String get shopNameLabel2 => 'दुकान का नाम';

  @override
  String get shopNameHint2 => 'दुकान का नाम';

  @override
  String get shopAddressLabel => 'दुकान का पता';

  @override
  String get shopAddressHint => 'दुकान का पता';

  @override
  String get changePassword => 'पासवर्ड बदलें';

  @override
  String get newPasswordLabel => 'नया पासवर्ड';

  @override
  String get newPasswordHint => 'नया पासवर्ड';

  @override
  String get confirmPasswordLabel => 'पासवर्ड की पुष्टि करें';

  @override
  String get confirmPasswordHint => 'नए पासवर्ड की पुष्टि करें';

  @override
  String get errPasswordsDoNotMatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get saveChanges => 'बदलाव सहेजें';

  @override
  String get editCustomerTitle => 'ग्राहक संपादित करें';

  @override
  String get addCustomerTitle => 'ग्राहक जोड़ें';

  @override
  String errPleaseEnterField2(String field) {
    return 'कृपया $field डालें';
  }

  @override
  String get aNameLabel => 'नाम';

  @override
  String get deleteCustomerTitle => 'ग्राहक हटाएं';

  @override
  String deleteCustomerConfirm(String name) {
    return 'क्या आप वाकई \"$name\" को हटाना चाहते हैं? यह कार्रवाई वापस नहीं हो सकती।';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get removePhoto => 'फोटो हटाएं';

  @override
  String customerUpdatedSuccess(String name) {
    return '$name सफलतापूर्वक अपडेट हुआ';
  }

  @override
  String get customerLabel => 'ग्राहक';

  @override
  String get somethingWentWrong => 'कुछ गलत हो गया';

  @override
  String get customerDeletedSuccess => 'ग्राहक सफलतापूर्वक हटाया गया';

  @override
  String get failedToDeleteCustomer => 'ग्राहक हटाने में विफल';

  @override
  String customerAddedSuccess(String name) {
    return '$name सफलतापूर्वक जोड़ा गया';
  }

  @override
  String get deleteCustomerButton => 'ग्राहक हटाएं';

  @override
  String get customersTitle => 'ग्राहक';

  @override
  String totalCountSuffix(int count) {
    return 'कुल $count';
  }

  @override
  String get noCustomersYet => 'अभी तक कोई ग्राहक नहीं';

  @override
  String get deleteFieldTitle => 'फ़ील्ड हटाएं?';

  @override
  String deleteFieldConfirm(String field) {
    return 'यह \"$field\" को स्थायी रूप से हटा देगा। यह कार्रवाई वापस नहीं हो सकती।';
  }

  @override
  String get editCategoryTitle => 'श्रेणी संपादित करें';

  @override
  String categoryUpdatedSuccess(String name) {
    return '$name सफलतापूर्वक अपडेट हुआ';
  }

  @override
  String get failedToUpdateCategory => 'श्रेणी अपडेट करने में विफल';

  @override
  String get deleteCategoryTitle => 'श्रेणी हटाएं?';

  @override
  String deleteCategoryConfirm(String name) {
    return 'यह \"$name\" को स्थायी रूप से हटा देगा। यह कार्रवाई वापस नहीं हो सकती।';
  }

  @override
  String get categoryDeletedSuccess => 'श्रेणी सफलतापूर्वक हटाई गई';

  @override
  String get failedToDeleteCategory => 'श्रेणी हटाने में विफल';

  @override
  String get measurementFieldDeletedSuccess => 'माप फ़ील्ड सफलतापूर्वक हटाई गई';

  @override
  String get failedToDeleteField => 'फ़ील्ड हटाने में विफल';

  @override
  String get measurementsTitle => 'माप';

  @override
  String categoriesCountSuffix(int count) {
    return '$count श्रेणियाँ';
  }

  @override
  String get noDescriptionAdded => 'कोई विवरण नहीं जोड़ा गया';

  @override
  String get measurementFieldsLabel => 'माप फ़ील्ड';

  @override
  String get noMeasurementFieldsYet => 'अभी तक कोई माप फ़ील्ड नहीं।';

  @override
  String get editLabel => 'संपादित करें';

  @override
  String get noCategoriesYet => 'अभी तक कोई श्रेणी नहीं';

  @override
  String get deleteOrderTitle => 'ऑर्डर हटाएं?';

  @override
  String deleteOrderConfirm(String number) {
    return 'यह ऑर्डर \"$number\" को स्थायी रूप से हटा देगा। यह कार्रवाई वापस नहीं हो सकती।';
  }

  @override
  String get orderDeletedSuccess => 'ऑर्डर सफलतापूर्वक हटाया गया';

  @override
  String get failedToDeleteOrder => 'ऑर्डर हटाने में विफल';

  @override
  String get ordersTitle => 'ऑर्डर';

  @override
  String get searchOrdersHint => 'नाम, ऑर्डर आईडी या कपड़े से खोजें';

  @override
  String get allFilter => 'सभी';

  @override
  String get filterByDeliveryDate => 'डिलीवरी तारीख से फ़िल्टर करें';

  @override
  String get failedToLoadOrders => 'ऑर्डर लोड करने में विफल';

  @override
  String get noOrdersFound => 'कोई ऑर्डर नहीं मिला';

  @override
  String get tryDifferentSearchOrFilter => 'अलग खोज या फ़िल्टर आज़माएं';

  @override
  String failedToLoadOrder(String error) {
    return 'ऑर्डर लोड करने में विफल: $error';
  }

  @override
  String get orderDetailStatusLabel => 'स्थिति';

  @override
  String get orderDetailsLabel => 'ऑर्डर विवरण';

  @override
  String get itemsAndMeasurementsLabel => 'आइटम और माप';

  @override
  String get amountLabel => 'राशि';

  @override
  String get assignedToLabel => 'सौंपा गया';

  @override
  String get changeStatusLabel => 'बदलें';

  @override
  String get shareLabel => 'साझा करें';

  @override
  String get failedToLoadOrderDetail => 'ऑर्डर लोड करने में विफल';

  @override
  String get goBack => 'वापस जाएं';

  @override
  String get noItemsForOrder => 'इस ऑर्डर के लिए कोई आइटम नहीं जोड़ा गया।';

  @override
  String get noReferencePhotoForOrder =>
      'इस ऑर्डर के लिए कोई संदर्भ फोटो नहीं जोड़ी गई।';

  @override
  String get photoUnavailable => 'फोटो उपलब्ध नहीं है';

  @override
  String get failedToLoadMeasurementPdf => 'माप पीडीएफ लोड करने में विफल';

  @override
  String get orderCancelled => 'ऑर्डर रद्द किया गया';

  @override
  String get orderNumberLabel => 'ऑर्डर #';

  @override
  String get orderDateLabel => 'ऑर्डर तारीख';

  @override
  String get deliveryLabel => 'डिलीवरी';

  @override
  String get priorityLabel => 'प्राथमिकता';

  @override
  String get dueToday => 'आज देय';

  @override
  String get dueTomorrow => 'कल देय';

  @override
  String overdueByDays(int days) {
    return '$days दिन देर';
  }

  @override
  String dueInDays(int days) {
    return '$days दिन में देय';
  }

  @override
  String get noCustomerInfoAvailable => 'कोई ग्राहक जानकारी उपलब्ध नहीं है।';

  @override
  String unitPriceTotalLabel(String unit, String total) {
    return 'यूनिट ₹$unit  ·  कुल ₹$total';
  }

  @override
  String get totalAmountAmountLabel => 'कुल राशि';

  @override
  String get discountLabel => 'छूट';

  @override
  String get advancePaidLabel => 'एडवांस भुगतान';

  @override
  String get balanceDueLabel2 => 'शेष राशि';

  @override
  String get noNotesForOrder =>
      'इस ऑर्डर के लिए कोई विशेष निर्देश नहीं जोड़ा गया।';

  @override
  String get updateOrderStatusTitle => 'ऑर्डर स्थिति अपडेट करें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get profileSubtitle => 'आपका नाम, दुकान और संपर्क विवरण';

  @override
  String get measurementSubtitle =>
      'साइज़ श्रेणियाँ प्रबंधित करें (शर्ट, पैंट...)';

  @override
  String get logoutTitle => 'लॉगआउट';

  @override
  String get logoutSubtitle => 'अपने खाते से साइन आउट करें';

  @override
  String get logoutConfirm => 'क्या आप वाकई लॉगआउट करना चाहते हैं?';

  @override
  String get orderIdLabel => 'ऑर्डर आईडी';

  @override
  String get viewAllLabel => 'सभी देखें';

  @override
  String customerOrdersTitle(String name) {
    return '$name के ऑर्डर';
  }

  @override
  String get noOrdersInStatus => 'इस स्थिति में कोई ऑर्डर नहीं';

  @override
  String get failedToLoadCustomer => 'ग्राहक लोड करने में विफल';

  @override
  String get noOrdersYet => 'अभी तक कोई ऑर्डर नहीं';

  @override
  String get noMeasurementsYet => 'अभी तक कोई माप नहीं';

  @override
  String get addressLabel2 => 'पता';

  @override
  String get noAddressAdded => 'कोई पता नहीं जोड़ा गया';

  @override
  String customerMeasurementsTitle(String name) {
    return '$name की माप';
  }

  @override
  String get searchCustomersHint => 'नाम या नंबर से खोजें';

  @override
  String get noCustomersFound => 'कोई ग्राहक नहीं मिला';

  @override
  String get orderModeTitle => 'ऑर्डर कैसे बनाना है?';

  @override
  String get orderModeSubtitle =>
      'एक चुनें — अगली बार दूसरा विकल्प भी इस्तेमाल कर सकते हैं';

  @override
  String get orderModeQuickTitle => 'क्विक ऑर्डर';

  @override
  String get orderModeQuickDesc => 'नाप की पर्ची की फोटो + तारीख + राशि';

  @override
  String get orderModeFastBadge => 'तेज़';

  @override
  String get orderModeDetailedTitle => 'विस्तृत ऑर्डर';

  @override
  String get orderModeDetailedDesc => 'कपड़े, नाप और कीमत एक-एक करके भरें';

  @override
  String get quickOrderTitle => 'क्विक ऑर्डर';

  @override
  String get sectionMeasurementSlip => 'नाप की पर्ची';

  @override
  String get addMeasurementSlipHint =>
      'नाप की पर्ची की\nफोटो लेने के लिए टैप करें';

  @override
  String get errAddMeasurementSlip => 'नाप की पर्ची की फोटो जोड़ें';

  @override
  String get errAdvanceMoreThanTotal =>
      'एडवांस राशि कुल राशि से ज़्यादा नहीं हो सकती';

  @override
  String get balanceLabel => 'बाकी राशि';

  @override
  String get deliveryAmountTitle => 'डिलीवरी पर प्राप्त राशि';

  @override
  String get amountReceivedLabel => 'प्राप्त राशि';

  @override
  String get confirmDeliveredButton => 'डिलीवर हुआ मार्क करें';

  @override
  String get errEnterValidAmount => 'कृपया सही राशि दर्ज करें';

  @override
  String get errAmountMoreThanBalance => 'राशि शेष बैलेंस से अधिक नहीं हो सकती';

  @override
  String wizStepOf(String step, String total) {
    return 'चरण $step / $total';
  }

  @override
  String get wizStepCustomer => 'किसका ऑर्डर है?';

  @override
  String get wizStepGarment => 'क्या सिलना है?';

  @override
  String get wizStepMeasure => 'नाप';

  @override
  String get wizStepDesign => 'डिज़ाइन';

  @override
  String get wizStepDelivery => 'कब देना है?';

  @override
  String get wizStepMoney => 'पैसे';

  @override
  String get wizStepReview => 'जाँचें और पक्का करें';

  @override
  String get wizNext => 'आगे';

  @override
  String get wizBack => 'पीछे';

  @override
  String get wizSkip => 'छोड़ें';

  @override
  String get wizSearchCustomer => 'नाम या फ़ोन नंबर लिखें';

  @override
  String get wizNewCustomer => 'नया ग्राहक';

  @override
  String get wizChange => 'बदलें';

  @override
  String get wizNoCustomersMatch => 'कोई नहीं मिला। नया ग्राहक जोड़ें।';

  @override
  String get wizSaveAndContinue => 'सेव करके आगे बढ़ें';

  @override
  String get wizPickGarments =>
      'जो सिलना है उस पर दबाएँ। ज़्यादा पीस के लिए + और − दबाएँ।';

  @override
  String get wizNoGarments => 'अभी कोई कपड़ा नहीं है';

  @override
  String get wizAddStarterGarments => 'आम कपड़े जोड़ें';

  @override
  String wizSameAsLastTime(String date) {
    return 'पिछली बार जैसा ($date)';
  }

  @override
  String get wizNoMeasureFields =>
      'इस कपड़े का नाप तय नहीं है। आप आगे बढ़ सकते हैं।';

  @override
  String get wizTapToMeasure => 'नाप पर दबाएँ, फिर लिखें';

  @override
  String get wizAddPhoto => 'डिज़ाइन की फोटो जोड़ें';

  @override
  String get wizChangePhoto => 'फोटो बदलें';

  @override
  String get wizCamera => 'कैमरा';

  @override
  String get wizGallery => 'गैलरी';

  @override
  String get wizNotesHint => 'कुछ खास? बोलने के लिए माइक दबाएँ।';

  @override
  String wizInDays(String count) {
    return '$count दिन';
  }

  @override
  String get wizOneWeek => '1 हफ़्ता';

  @override
  String wizInWeeks(String count) {
    return '$count हफ़्ते';
  }

  @override
  String get wizPickDate => 'तारीख चुनें';

  @override
  String get wizUrgent => 'जल्दी चाहिए';

  @override
  String get wizUrgentHint => 'सबसे ऊपर दिखेगा और रोज़ याद दिलाएगा';

  @override
  String get wizPricePerPiece => 'एक पीस का दाम';

  @override
  String get wizAdvance => 'एडवांस मिला';

  @override
  String get wizTotal => 'कुल';

  @override
  String get wizBalance => 'बाकी';

  @override
  String get wizEnterPrices => 'हर कपड़े का दाम डालें';

  @override
  String get wizAdvanceTooHigh => 'एडवांस कुल से ज़्यादा नहीं हो सकता';

  @override
  String get wizConfirmOrder => 'ऑर्डर पक्का करें';

  @override
  String get wizOrderSaved => 'ऑर्डर सेव हो गया';

  @override
  String get wizSendWhatsapp => 'WhatsApp पर भेजें';

  @override
  String get wizDone => 'हो गया';

  @override
  String wizWhatsappMessage(
    String name,
    String number,
    String date,
    String total,
    String advance,
    String balance,
  ) {
    return 'नमस्ते $name, आपका ऑर्डर $number बुक हो गया है। डिलीवरी $date को। कुल ₹$total, एडवांस ₹$advance, बाकी ₹$balance।';
  }

  @override
  String get wizWhatsappMissing => 'इस फ़ोन में WhatsApp नहीं है';

  @override
  String wizDeliveryOn(String date) {
    return 'डिलीवरी: $date';
  }

  @override
  String get wizLeaveTitle => 'यह ऑर्डर छोड़ दें?';

  @override
  String get wizLeaveBody => 'आपने जो भरा है वह मिट जाएगा।';

  @override
  String get wizLeave => 'छोड़ दें';

  @override
  String get wizStay => 'रुकें';

  @override
  String get wizNoPhoto => 'कोई फोटो नहीं';

  @override
  String get priorityLow => 'कम';

  @override
  String get priorityNormal => 'सामान्य';

  @override
  String get priorityHigh => 'ज़्यादा';

  @override
  String get priorityUrgent => 'बहुत जल्दी';

  @override
  String get stPending => 'नया';

  @override
  String get stConfirmed => 'पक्का';

  @override
  String get stInProgress => 'सिलाई चल रही';

  @override
  String get stReady => 'तैयार';

  @override
  String get stDelivered => 'दे दिया';

  @override
  String get stCancelled => 'रद्द';

  @override
  String get stReturned => 'वापस आया';

  @override
  String get nextStartStitching => 'सिलाई शुरू करें';

  @override
  String get nextMarkReady => 'तैयार हो गया';

  @override
  String get nextHandOver => 'ग्राहक को दें';

  @override
  String statusChangedTo(String name, String status) {
    return '$name: $status';
  }

  @override
  String get undo => 'वापस करें';

  @override
  String get tellOnWhatsapp => 'WhatsApp पर बताएं';

  @override
  String readyWhatsappMessage(String name, String number, String balance) {
    return 'नमस्ते $name, आपका ऑर्डर $number तैयार है। बाकी रकम: ₹$balance। अपनी सुविधा से आकर ले जाएँ।';
  }

  @override
  String get handOverTitle => 'अभी कितने पैसे मिले?';

  @override
  String handOverOwed(String amount) {
    return 'बाकी था ₹$amount';
  }

  @override
  String get handOverConfirm => 'दे दिया';

  @override
  String get statusUpdateFailed => 'ऑर्डर बदल नहीं पाया। फिर कोशिश करें।';

  @override
  String get homeDueToday => 'आज देने हैं';

  @override
  String homeLate(String count) {
    return '$count देर से';
  }

  @override
  String get homeToCollect => 'लेने बाकी';

  @override
  String homeReadyCount(String count) {
    return '$count तैयार रखे हैं';
  }

  @override
  String get homeTodayList => 'आज देने वाले ऑर्डर';

  @override
  String get homeNothingDue => 'आज कुछ देना नहीं है';

  @override
  String lateByDays(String days) {
    return '$days दिन देर';
  }

  @override
  String owedAmount(String amount) {
    return '₹$amount लेने हैं';
  }

  @override
  String get callAction => 'कॉल';

  @override
  String get whatsappAction => 'WhatsApp';

  @override
  String get homeTodayTitle => 'आज';

  @override
  String homeDueLine(String count) {
    return '$count ऑर्डर देने हैं';
  }

  @override
  String homeLateWord(String count) {
    return '$count देर से';
  }

  @override
  String get homeUpcoming => 'आगे के दिन';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get photoLabel => 'फोटो लगाएं';

  @override
  String get editOrderTitle => 'ऑर्डर बदलें';

  @override
  String editMeasuredCount(String done, String total) {
    return '$total में से $done भरे';
  }

  @override
  String get editNoDesign => 'कोई फोटो या बात नहीं';

  @override
  String get editPhotoAttached => 'फोटो लगी है';

  @override
  String get editPriceMissing => 'कुछ दाम भरने बाकी हैं';

  @override
  String get editDiscardTitle => 'बदलाव छोड़ दें?';

  @override
  String get editDiscardBody => 'ऑर्डर पहले जैसा ही रहेगा।';

  @override
  String get editGarmentGone =>
      'इस ऑर्डर का एक कपड़ा आपकी सूची से हटा दिया गया है, इसलिए यहाँ नहीं दिख रहा।';

  @override
  String measurementCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नाप',
      zero: 'अभी कोई नाप नहीं',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountTitle => 'खाता हटाएँ';

  @override
  String get deleteAccountSubtitle => 'यह खाता हमेशा के लिए मिटाएँ';

  @override
  String get deleteAccountOwnerBody =>
      'इससे आपकी पूरी दुकान हमेशा के लिए मिट जाएगी: सभी ग्राहक, ऑर्डर, नाप, भुगतान और फोटो, और कर्मचारियों के लॉगिन। यह वापस नहीं होगा।';

  @override
  String get deleteAccountStaffBody =>
      'इससे आपका लॉगिन हमेशा के लिए मिट जाएगा। दुकान और उसके ऑर्डर बने रहेंगे।';

  @override
  String get deleteAccountPasswordHint => 'पक्का करने के लिए अपना पासवर्ड';

  @override
  String get deleteAccountConfirm => 'हमेशा के लिए मिटाएँ';

  @override
  String get deleteAccountDone => 'आपका खाता मिटा दिया गया है';

  @override
  String get whatsappConsentTitle => 'ऑर्डर की जानकारी WhatsApp पर भेजें';

  @override
  String get whatsappConsentHint =>
      'पहले ग्राहक से पूछ लें। बंद रहने पर कोई मैसेज नहीं जाएगा।';

  @override
  String get takePaymentAction => 'पैसे लें';

  @override
  String get takePaymentTitle => 'कितने पैसे मिले?';

  @override
  String get paymentSaved => 'पैसे जमा हो गए';

  @override
  String get paidSoFarLabel => 'जमा';

  @override
  String get savePaymentButton => 'पैसे जमा करें';
}
