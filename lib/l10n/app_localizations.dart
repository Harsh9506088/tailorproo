import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TailorPro'**
  String get appTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login to manage your shop'**
  String get loginSubtitle;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number and password to continue'**
  String get loginInstruction;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumberLabel;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'98765 43210'**
  String get mobileNumberHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @agreeToTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our '**
  String get agreeToTermsPrefix;

  /// No description provided for @termsAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy Policy'**
  String get termsAndPrivacy;

  /// No description provided for @noAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccountPrefix;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @errPleaseEnterMobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter your mobile number'**
  String get errPleaseEnterMobile;

  /// No description provided for @errValidMobile10Digit.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit number'**
  String get errValidMobile10Digit;

  /// No description provided for @errValidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number'**
  String get errValidMobile;

  /// No description provided for @errPleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get errPleaseEnterPassword;

  /// No description provided for @errPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get errPasswordMinLength;

  /// No description provided for @errSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errSomethingWentWrong;

  /// No description provided for @signupHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your shop account'**
  String get signupHeaderTitle;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your shop name'**
  String get shopNameHint;

  /// No description provided for @ownerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner Name'**
  String get ownerNameLabel;

  /// No description provided for @ownerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter owner name'**
  String get ownerNameHint;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPasswordHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your shop address'**
  String get addressHint;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signupButton;

  /// No description provided for @alreadyHaveAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccountPrefix;

  /// No description provided for @loginLink.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLink;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @errPleaseEnterField.
  ///
  /// In en, this message translates to:
  /// **'Please enter your {field}'**
  String errPleaseEnterField(String field);

  /// No description provided for @errPleaseEnterPasswordSignup.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get errPleaseEnterPasswordSignup;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get homeSubtitle;

  /// No description provided for @actionNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get actionNewOrder;

  /// No description provided for @actionAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get actionAddCustomer;

  /// No description provided for @actionCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get actionCustomers;

  /// No description provided for @actionMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get actionMeasurement;

  /// No description provided for @statTotalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get statTotalOrders;

  /// No description provided for @statTotalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get statTotalCustomers;

  /// No description provided for @dashboardLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load dashboard'**
  String get dashboardLoadErrorTitle;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your login has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @showingLastKnownNumbers.
  ///
  /// In en, this message translates to:
  /// **'Showing last known numbers — tap to refresh'**
  String get showingLastKnownNumbers;

  /// No description provided for @todaysDelivery.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Delivery'**
  String get todaysDelivery;

  /// No description provided for @noDeliveriesToday.
  ///
  /// In en, this message translates to:
  /// **'No deliveries due today'**
  String get noDeliveriesToday;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDateLabel(String date);

  /// No description provided for @orderedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Ordered {date}'**
  String orderedDateLabel(String date);

  /// No description provided for @balanceDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance due ₹{amount}'**
  String balanceDueLabel(String amount);

  /// No description provided for @fullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get fullyPaid;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @failedToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile'**
  String get failedToLoadProfile;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @shopIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop ID'**
  String get shopIdLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// No description provided for @inactiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveStatus;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @errSelectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please select a customer'**
  String get errSelectCustomer;

  /// No description provided for @errAddGarmentCategory.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one garment category'**
  String get errAddGarmentCategory;

  /// No description provided for @errSelectDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery date'**
  String get errSelectDeliveryDate;

  /// No description provided for @errValidTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid total amount'**
  String get errValidTotalAmount;

  /// No description provided for @errNoMeasurementTemplate.
  ///
  /// In en, this message translates to:
  /// **'{garment} has no measurement template — add one first'**
  String errNoMeasurementTemplate(String garment);

  /// No description provided for @errValidUnitPriceFor.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid unit price for {garment}'**
  String errValidUnitPriceFor(String garment);

  /// No description provided for @speechNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition not available'**
  String get speechNotAvailable;

  /// No description provided for @failedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image: {error}'**
  String failedToPickImage(String error);

  /// No description provided for @newCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategoryTitle;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kurta, Blazer, Blouse'**
  String get categoryNameHint;

  /// No description provided for @shortDescriptionOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Short description (optional)'**
  String get shortDescriptionOptionalHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @addCategoryButton.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategoryButton;

  /// No description provided for @categoryAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} added successfully'**
  String categoryAddedSuccess(String name);

  /// No description provided for @failedToAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to add category'**
  String get failedToAddCategory;

  /// No description provided for @addMeasurementFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Measurement Field'**
  String get addMeasurementFieldTitle;

  /// No description provided for @forGarmentLabel.
  ///
  /// In en, this message translates to:
  /// **'for {garment}'**
  String forGarmentLabel(String garment);

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chest'**
  String get fieldNameHint;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'Inch'**
  String get unitInch;

  /// No description provided for @unitCm.
  ///
  /// In en, this message translates to:
  /// **'CM'**
  String get unitCm;

  /// No description provided for @saveMeasurementFieldButton.
  ///
  /// In en, this message translates to:
  /// **'Save Measurement Field'**
  String get saveMeasurementFieldButton;

  /// No description provided for @errEnterFieldName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a field name'**
  String get errEnterFieldName;

  /// No description provided for @measurementFieldAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Measurement field added successfully'**
  String get measurementFieldAddedSuccess;

  /// No description provided for @failedToAddMeasurementField.
  ///
  /// In en, this message translates to:
  /// **'Failed to add measurement field'**
  String get failedToAddMeasurementField;

  /// No description provided for @newOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrderTitle;

  /// No description provided for @orderCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order {number} created successfully'**
  String orderCreatedSuccess(String number);

  /// No description provided for @orderUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order {number} updated successfully'**
  String orderUpdatedSuccess(String number);

  /// No description provided for @failedToCreateOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to create order'**
  String get failedToCreateOrder;

  /// No description provided for @failedToUpdateOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to update order'**
  String get failedToUpdateOrder;

  /// No description provided for @sectionCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get sectionCustomer;

  /// No description provided for @sectionCategorySizes.
  ///
  /// In en, this message translates to:
  /// **'Category & Sizes'**
  String get sectionCategorySizes;

  /// No description provided for @sectionReferencePhoto.
  ///
  /// In en, this message translates to:
  /// **'Reference Photo'**
  String get sectionReferencePhoto;

  /// No description provided for @sectionPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sectionPriority;

  /// No description provided for @sectionDeliveryPayment.
  ///
  /// In en, this message translates to:
  /// **'Delivery & Payment'**
  String get sectionDeliveryPayment;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @selectCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get selectCustomerButton;

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories'**
  String get failedToLoadCategories;

  /// No description provided for @addChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addChipLabel;

  /// No description provided for @unitPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPriceLabel;

  /// No description provided for @unitPriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 750'**
  String get unitPriceHint;

  /// No description provided for @descriptionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptionalLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cotton fabric'**
  String get descriptionHint;

  /// No description provided for @noSizesYet.
  ///
  /// In en, this message translates to:
  /// **'No sizes yet — add one below.'**
  String get noSizesYet;

  /// No description provided for @checkingPreviousMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Checking previous measurements...'**
  String get checkingPreviousMeasurements;

  /// No description provided for @addReferencePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Add design / reference photo'**
  String get addReferencePhotoHint;

  /// No description provided for @deliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get deliveryDateLabel;

  /// No description provided for @selectDeliveryDateHint.
  ///
  /// In en, this message translates to:
  /// **'Select delivery date'**
  String get selectDeliveryDateHint;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// No description provided for @totalAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2500'**
  String get totalAmountHint;

  /// No description provided for @advanceAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Amount'**
  String get advanceAmountLabel;

  /// No description provided for @advanceAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500'**
  String get advanceAmountHint;

  /// No description provided for @discountAmountOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount Amount (optional)'**
  String get discountAmountOptionalLabel;

  /// No description provided for @discountAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 100'**
  String get discountAmountHint;

  /// No description provided for @specialInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Special Instructions'**
  String get specialInstructionsLabel;

  /// No description provided for @specialInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Any extra detail the tailor should know'**
  String get specialInstructionsHint;

  /// No description provided for @createOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Create Order'**
  String get createOrderButton;

  /// No description provided for @updateOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Update Order'**
  String get updateOrderButton;

  /// No description provided for @selectCustomerSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get selectCustomerSheetTitle;

  /// No description provided for @searchByNameOrNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get searchByNameOrNumberHint;

  /// No description provided for @failedToLoadCustomers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customers'**
  String get failedToLoadCustomers;

  /// No description provided for @noMatchingCustomer.
  ///
  /// In en, this message translates to:
  /// **'No matching customer'**
  String get noMatchingCustomer;

  /// No description provided for @addNewCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Add New Customer'**
  String get addNewCustomerButton;

  /// No description provided for @errEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get errEnterName;

  /// No description provided for @errEnterNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number'**
  String get errEnterNumber;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @enterCustomerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter customer name'**
  String get enterCustomerNameHint;

  /// No description provided for @enterPhoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumberHint;

  /// No description provided for @addressOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptionalLabel;

  /// No description provided for @enterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get enterAddressHint;

  /// No description provided for @saveCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get saveCustomerButton;

  /// No description provided for @failedToAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to add customer'**
  String get failedToAddCustomer;

  /// No description provided for @takePhotoOption.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhotoOption;

  /// No description provided for @chooseFromGalleryOption.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGalleryOption;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccess;

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get failedToUpdateProfile;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameHint;

  /// No description provided for @errNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get errNameRequired;

  /// No description provided for @mobileNumberHintShort.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberHintShort;

  /// No description provided for @errMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is required'**
  String get errMobileRequired;

  /// No description provided for @shopNameLabel2.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel2;

  /// No description provided for @shopNameHint2.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopNameHint2;

  /// No description provided for @shopAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Address'**
  String get shopAddressLabel;

  /// No description provided for @shopAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Shop address'**
  String get shopAddressHint;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPasswordHint;

  /// No description provided for @errPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errPasswordsDoNotMatch;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @editCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomerTitle;

  /// No description provided for @addCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomerTitle;

  /// No description provided for @errPleaseEnterField2.
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String errPleaseEnterField2(String field);

  /// No description provided for @aNameLabel.
  ///
  /// In en, this message translates to:
  /// **'a name'**
  String get aNameLabel;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Customer'**
  String get deleteCustomerTitle;

  /// No description provided for @deleteCustomerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone.'**
  String deleteCustomerConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @customerUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} updated successfully'**
  String customerUpdatedSuccess(String name);

  /// No description provided for @customerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerLabel;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @customerDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted successfully'**
  String get customerDeletedSuccess;

  /// No description provided for @failedToDeleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete customer'**
  String get failedToDeleteCustomer;

  /// No description provided for @customerAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} added successfully'**
  String customerAddedSuccess(String name);

  /// No description provided for @deleteCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Customer'**
  String get deleteCustomerButton;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @totalCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String totalCountSuffix(int count);

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @deleteFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete field?'**
  String get deleteFieldTitle;

  /// No description provided for @deleteFieldConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove \"{field}\". This action cannot be undone.'**
  String deleteFieldConfirm(String field);

  /// No description provided for @editCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategoryTitle;

  /// No description provided for @categoryUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} updated successfully'**
  String categoryUpdatedSuccess(String name);

  /// No description provided for @failedToUpdateCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to update category'**
  String get failedToUpdateCategory;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove \"{name}\". This action cannot be undone.'**
  String deleteCategoryConfirm(String name);

  /// No description provided for @categoryDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category deleted successfully'**
  String get categoryDeletedSuccess;

  /// No description provided for @failedToDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete category'**
  String get failedToDeleteCategory;

  /// No description provided for @measurementFieldDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Measurement field deleted successfully'**
  String get measurementFieldDeletedSuccess;

  /// No description provided for @failedToDeleteField.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete field'**
  String get failedToDeleteField;

  /// No description provided for @measurementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurementsTitle;

  /// No description provided for @categoriesCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'{count} categories'**
  String categoriesCountSuffix(int count);

  /// No description provided for @noDescriptionAdded.
  ///
  /// In en, this message translates to:
  /// **'No description added'**
  String get noDescriptionAdded;

  /// No description provided for @measurementFieldsLabel.
  ///
  /// In en, this message translates to:
  /// **'Measurement Fields'**
  String get measurementFieldsLabel;

  /// No description provided for @noMeasurementFieldsYet.
  ///
  /// In en, this message translates to:
  /// **'No measurement fields yet.'**
  String get noMeasurementFieldsYet;

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategoriesYet;

  /// No description provided for @deleteOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete order?'**
  String get deleteOrderTitle;

  /// No description provided for @deleteOrderConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove order \"{number}\". This action cannot be undone.'**
  String deleteOrderConfirm(String number);

  /// No description provided for @orderDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order deleted successfully'**
  String get orderDeletedSuccess;

  /// No description provided for @failedToDeleteOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete order'**
  String get failedToDeleteOrder;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// No description provided for @searchOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, order ID or garment'**
  String get searchOrdersHint;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @filterByDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by delivery date'**
  String get filterByDeliveryDate;

  /// No description provided for @failedToLoadOrders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load orders'**
  String get failedToLoadOrders;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrdersFound;

  /// No description provided for @tryDifferentSearchOrFilter.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter'**
  String get tryDifferentSearchOrFilter;

  /// No description provided for @failedToLoadOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to load order: {error}'**
  String failedToLoadOrder(String error);

  /// No description provided for @orderDetailStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get orderDetailStatusLabel;

  /// No description provided for @orderDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsLabel;

  /// No description provided for @itemsAndMeasurementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items & Measurements'**
  String get itemsAndMeasurementsLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @assignedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned To'**
  String get assignedToLabel;

  /// No description provided for @changeStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeStatusLabel;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @failedToLoadOrderDetail.
  ///
  /// In en, this message translates to:
  /// **'Failed to load order'**
  String get failedToLoadOrderDetail;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @noItemsForOrder.
  ///
  /// In en, this message translates to:
  /// **'No items added for this order.'**
  String get noItemsForOrder;

  /// No description provided for @noReferencePhotoForOrder.
  ///
  /// In en, this message translates to:
  /// **'No reference photo added for this order.'**
  String get noReferencePhotoForOrder;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get photoUnavailable;

  /// No description provided for @failedToLoadMeasurementPdf.
  ///
  /// In en, this message translates to:
  /// **'Failed to load measurement PDF'**
  String get failedToLoadMeasurementPdf;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order Cancelled'**
  String get orderCancelled;

  /// No description provided for @orderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Order #'**
  String get orderNumberLabel;

  /// No description provided for @orderDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Order Date'**
  String get orderDateLabel;

  /// No description provided for @deliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryLabel;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @overdueByDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d overdue'**
  String overdueByDays(int days);

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days}d'**
  String dueInDays(int days);

  /// No description provided for @noCustomerInfoAvailable.
  ///
  /// In en, this message translates to:
  /// **'No customer info available.'**
  String get noCustomerInfoAvailable;

  /// No description provided for @unitPriceTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit ₹{unit}  ·  Total ₹{total}'**
  String unitPriceTotalLabel(String unit, String total);

  /// No description provided for @totalAmountAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountAmountLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @advancePaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Paid'**
  String get advancePaidLabel;

  /// No description provided for @balanceDueLabel2.
  ///
  /// In en, this message translates to:
  /// **'Balance Due'**
  String get balanceDueLabel2;

  /// No description provided for @noNotesForOrder.
  ///
  /// In en, this message translates to:
  /// **'No special instructions added for this order.'**
  String get noNotesForOrder;

  /// No description provided for @updateOrderStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Order Status'**
  String get updateOrderStatusTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your name, shop & contact details'**
  String get profileSubtitle;

  /// No description provided for @measurementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage size categories (Shirt, Pant...)'**
  String get measurementSubtitle;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// No description provided for @logoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get logoutSubtitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @orderIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderIdLabel;

  /// No description provided for @viewAllLabel.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAllLabel;

  /// No description provided for @customerOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Orders'**
  String customerOrdersTitle(String name);

  /// No description provided for @noOrdersInStatus.
  ///
  /// In en, this message translates to:
  /// **'No orders in this status'**
  String get noOrdersInStatus;

  /// No description provided for @failedToLoadCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customer'**
  String get failedToLoadCustomer;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @noMeasurementsYet.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet'**
  String get noMeasurementsYet;

  /// No description provided for @addressLabel2.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel2;

  /// No description provided for @noAddressAdded.
  ///
  /// In en, this message translates to:
  /// **'No address added'**
  String get noAddressAdded;

  /// No description provided for @customerMeasurementsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Measurements'**
  String customerMeasurementsTitle(String name);

  /// No description provided for @searchCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get searchCustomersHint;

  /// No description provided for @noCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomersFound;

  /// No description provided for @orderModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to create the order?'**
  String get orderModeTitle;

  /// No description provided for @orderModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one — you can always use the other next time'**
  String get orderModeSubtitle;

  /// No description provided for @orderModeQuickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Order'**
  String get orderModeQuickTitle;

  /// No description provided for @orderModeQuickDesc.
  ///
  /// In en, this message translates to:
  /// **'Photo of measurement slip + date + amount'**
  String get orderModeQuickDesc;

  /// No description provided for @orderModeFastBadge.
  ///
  /// In en, this message translates to:
  /// **'FAST'**
  String get orderModeFastBadge;

  /// No description provided for @orderModeDetailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed Order'**
  String get orderModeDetailedTitle;

  /// No description provided for @orderModeDetailedDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter garments, measurements and prices one by one'**
  String get orderModeDetailedDesc;

  /// No description provided for @quickOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Order'**
  String get quickOrderTitle;

  /// No description provided for @sectionMeasurementSlip.
  ///
  /// In en, this message translates to:
  /// **'Measurement Slip'**
  String get sectionMeasurementSlip;

  /// No description provided for @addMeasurementSlipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to take a photo of the\nmeasurement slip'**
  String get addMeasurementSlipHint;

  /// No description provided for @errAddMeasurementSlip.
  ///
  /// In en, this message translates to:
  /// **'Please add the measurement slip photo'**
  String get errAddMeasurementSlip;

  /// No description provided for @errAdvanceMoreThanTotal.
  ///
  /// In en, this message translates to:
  /// **'Advance cannot be more than total amount'**
  String get errAdvanceMoreThanTotal;

  /// No description provided for @balanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceLabel;

  /// No description provided for @deliveryAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount received on delivery'**
  String get deliveryAmountTitle;

  /// No description provided for @amountReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get amountReceivedLabel;

  /// No description provided for @confirmDeliveredButton.
  ///
  /// In en, this message translates to:
  /// **'Mark as Delivered'**
  String get confirmDeliveredButton;

  /// No description provided for @errEnterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get errEnterValidAmount;

  /// No description provided for @errAmountMoreThanBalance.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot be more than the balance'**
  String get errAmountMoreThanBalance;

  /// No description provided for @wizStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String wizStepOf(String step, String total);

  /// No description provided for @wizStepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get wizStepCustomer;

  /// No description provided for @wizStepGarment.
  ///
  /// In en, this message translates to:
  /// **'What to stitch?'**
  String get wizStepGarment;

  /// No description provided for @wizStepMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get wizStepMeasure;

  /// No description provided for @wizStepDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get wizStepDesign;

  /// No description provided for @wizStepDelivery.
  ///
  /// In en, this message translates to:
  /// **'When to deliver?'**
  String get wizStepDelivery;

  /// No description provided for @wizStepMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get wizStepMoney;

  /// No description provided for @wizStepReview.
  ///
  /// In en, this message translates to:
  /// **'Check and confirm'**
  String get wizStepReview;

  /// No description provided for @wizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wizNext;

  /// No description provided for @wizBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wizBack;

  /// No description provided for @wizSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get wizSkip;

  /// No description provided for @wizSearchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Type name or phone number'**
  String get wizSearchCustomer;

  /// No description provided for @wizNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get wizNewCustomer;

  /// No description provided for @wizChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get wizChange;

  /// No description provided for @wizNoCustomersMatch.
  ///
  /// In en, this message translates to:
  /// **'No one found. Add them as a new customer.'**
  String get wizNoCustomersMatch;

  /// No description provided for @wizSaveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get wizSaveAndContinue;

  /// No description provided for @wizPickGarments.
  ///
  /// In en, this message translates to:
  /// **'Tap what to stitch. Use + and − for more pieces.'**
  String get wizPickGarments;

  /// No description provided for @wizNoGarments.
  ///
  /// In en, this message translates to:
  /// **'No garments yet'**
  String get wizNoGarments;

  /// No description provided for @wizAddStarterGarments.
  ///
  /// In en, this message translates to:
  /// **'Add common garments'**
  String get wizAddStarterGarments;

  /// No description provided for @wizSameAsLastTime.
  ///
  /// In en, this message translates to:
  /// **'Same as last time ({date})'**
  String wizSameAsLastTime(String date);

  /// No description provided for @wizNoMeasureFields.
  ///
  /// In en, this message translates to:
  /// **'No measurements are set up for this garment. You can go ahead.'**
  String get wizNoMeasureFields;

  /// No description provided for @wizTapToMeasure.
  ///
  /// In en, this message translates to:
  /// **'Tap a measurement, then type it'**
  String get wizTapToMeasure;

  /// No description provided for @wizAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add design photo'**
  String get wizAddPhoto;

  /// No description provided for @wizChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get wizChangePhoto;

  /// No description provided for @wizCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get wizCamera;

  /// No description provided for @wizGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get wizGallery;

  /// No description provided for @wizNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything special? Tap the mic to speak.'**
  String get wizNotesHint;

  /// No description provided for @wizInDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String wizInDays(String count);

  /// No description provided for @wizOneWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get wizOneWeek;

  /// No description provided for @wizInWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String wizInWeeks(String count);

  /// No description provided for @wizPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get wizPickDate;

  /// No description provided for @wizUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get wizUrgent;

  /// No description provided for @wizUrgentHint.
  ///
  /// In en, this message translates to:
  /// **'Shows first and reminds you every day'**
  String get wizUrgentHint;

  /// No description provided for @wizPricePerPiece.
  ///
  /// In en, this message translates to:
  /// **'Price per piece'**
  String get wizPricePerPiece;

  /// No description provided for @wizAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance received'**
  String get wizAdvance;

  /// No description provided for @wizTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get wizTotal;

  /// No description provided for @wizBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get wizBalance;

  /// No description provided for @wizEnterPrices.
  ///
  /// In en, this message translates to:
  /// **'Enter a price for each garment'**
  String get wizEnterPrices;

  /// No description provided for @wizAdvanceTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Advance can\'t be more than the total'**
  String get wizAdvanceTooHigh;

  /// No description provided for @wizConfirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get wizConfirmOrder;

  /// No description provided for @wizOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order saved'**
  String get wizOrderSaved;

  /// No description provided for @wizSendWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get wizSendWhatsapp;

  /// No description provided for @wizDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wizDone;

  /// No description provided for @wizWhatsappMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your order {number} is booked. Delivery on {date}. Total ₹{total}, advance ₹{advance}, balance ₹{balance}.'**
  String wizWhatsappMessage(
    String name,
    String number,
    String date,
    String total,
    String advance,
    String balance,
  );

  /// No description provided for @wizWhatsappMissing.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp isn\'t installed on this phone'**
  String get wizWhatsappMissing;

  /// No description provided for @wizDeliveryOn.
  ///
  /// In en, this message translates to:
  /// **'Delivery: {date}'**
  String wizDeliveryOn(String date);

  /// No description provided for @wizLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this order?'**
  String get wizLeaveTitle;

  /// No description provided for @wizLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost.'**
  String get wizLeaveBody;

  /// No description provided for @wizLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get wizLeave;

  /// No description provided for @wizStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get wizStay;

  /// No description provided for @wizNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get wizNoPhoto;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @stPending.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get stPending;

  /// No description provided for @stConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stConfirmed;

  /// No description provided for @stInProgress.
  ///
  /// In en, this message translates to:
  /// **'Stitching'**
  String get stInProgress;

  /// No description provided for @stReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stReady;

  /// No description provided for @stDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stDelivered;

  /// No description provided for @stCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stCancelled;

  /// No description provided for @stReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get stReturned;

  /// No description provided for @nextStartStitching.
  ///
  /// In en, this message translates to:
  /// **'Start stitching'**
  String get nextStartStitching;

  /// No description provided for @nextMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get nextMarkReady;

  /// No description provided for @nextHandOver.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get nextHandOver;

  /// No description provided for @statusChangedTo.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}'**
  String statusChangedTo(String name, String status);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @tellOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Tell on WhatsApp'**
  String get tellOnWhatsapp;

  /// No description provided for @readyWhatsappMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, your order {number} is ready. Balance to pay: ₹{balance}. Please collect it at your convenience.'**
  String readyWhatsappMessage(String name, String number, String balance);

  /// No description provided for @handOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Money taken now'**
  String get handOverTitle;

  /// No description provided for @handOverOwed.
  ///
  /// In en, this message translates to:
  /// **'Balance was ₹{amount}'**
  String handOverOwed(String amount);

  /// No description provided for @handOverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get handOverConfirm;

  /// No description provided for @statusUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the order. Try again.'**
  String get statusUpdateFailed;

  /// No description provided for @homeDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get homeDueToday;

  /// No description provided for @homeLate.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String homeLate(String count);

  /// No description provided for @homeToCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get homeToCollect;

  /// No description provided for @homeReadyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ready to collect'**
  String homeReadyCount(String count);

  /// No description provided for @homeTodayList.
  ///
  /// In en, this message translates to:
  /// **'To deliver today'**
  String get homeTodayList;

  /// No description provided for @homeNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get homeNothingDue;

  /// No description provided for @lateByDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days late'**
  String lateByDays(String days);

  /// No description provided for @owedAmount.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} to collect'**
  String owedAmount(String amount);

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @whatsappAction.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappAction;

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTodayTitle;

  /// No description provided for @homeDueLine.
  ///
  /// In en, this message translates to:
  /// **'{count} orders to hand over'**
  String homeDueLine(String count);

  /// No description provided for @homeLateWord.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String homeLateWord(String count);

  /// No description provided for @homeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeUpcoming;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoLabel;

  /// No description provided for @editOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get editOrderTitle;

  /// No description provided for @editMeasuredCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} filled'**
  String editMeasuredCount(String done, String total);

  /// No description provided for @editNoDesign.
  ///
  /// In en, this message translates to:
  /// **'No photo or notes'**
  String get editNoDesign;

  /// No description provided for @editPhotoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get editPhotoAttached;

  /// No description provided for @editPriceMissing.
  ///
  /// In en, this message translates to:
  /// **'Some prices are missing'**
  String get editPriceMissing;

  /// No description provided for @editDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get editDiscardTitle;

  /// No description provided for @editDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The order stays as it was.'**
  String get editDiscardBody;

  /// No description provided for @editGarmentGone.
  ///
  /// In en, this message translates to:
  /// **'A garment on this order was deleted from your list, so it isn\'t shown here.'**
  String get editGarmentGone;

  /// No description provided for @measurementCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No measurements yet} =1{1 measurement} other{{count} measurements}}'**
  String measurementCountLabel(int count);

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Erase this account for good'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your whole shop for good: every customer, order, measurement, payment and photo, and your staff\'s logins. It can\'t be undone.'**
  String get deleteAccountOwnerBody;

  /// No description provided for @deleteAccountStaffBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your login for good. The shop and its orders stay.'**
  String get deleteAccountStaffBody;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password, to confirm'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get deleteAccountDone;

  /// No description provided for @whatsappConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send order updates on WhatsApp'**
  String get whatsappConsentTitle;

  /// No description provided for @whatsappConsentHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer first. When off, they get no messages.'**
  String get whatsappConsentHint;

  /// No description provided for @takePaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Take payment'**
  String get takePaymentAction;

  /// No description provided for @takePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'How much did they pay?'**
  String get takePaymentTitle;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @paidSoFarLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidSoFarLabel;

  /// No description provided for @savePaymentButton.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get savePaymentButton;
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
