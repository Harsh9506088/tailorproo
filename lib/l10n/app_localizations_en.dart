// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TailorPro';

  @override
  String get loginSubtitle => 'Login to manage your shop';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginInstruction =>
      'Enter your mobile number and password to continue';

  @override
  String get mobileNumberLabel => 'Mobile Number';

  @override
  String get mobileNumberHint => '98765 43210';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get loginButton => 'Login';

  @override
  String get agreeToTermsPrefix => 'By continuing, you agree to our ';

  @override
  String get termsAndPrivacy => 'Terms & Privacy Policy';

  @override
  String get noAccountPrefix => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign Up';

  @override
  String get errPleaseEnterMobile => 'Please enter your mobile number';

  @override
  String get errValidMobile10Digit => 'Enter a valid 10-digit number';

  @override
  String get errValidMobile => 'Enter a valid mobile number';

  @override
  String get errPleaseEnterPassword => 'Please enter your password';

  @override
  String get errPasswordMinLength => 'Password must be at least 6 characters';

  @override
  String get errSomethingWentWrong => 'Something went wrong';

  @override
  String get signupHeaderTitle => 'Create your shop account';

  @override
  String get shopNameLabel => 'Shop Name';

  @override
  String get shopNameHint => 'Enter your shop name';

  @override
  String get ownerNameLabel => 'Owner Name';

  @override
  String get ownerNameHint => 'Enter owner name';

  @override
  String get createPasswordHint => 'Create a password';

  @override
  String get addressLabel => 'Address';

  @override
  String get addressHint => 'Enter your shop address';

  @override
  String get signupButton => 'Sign Up';

  @override
  String get alreadyHaveAccountPrefix => 'Already have an account? ';

  @override
  String get loginLink => 'Login';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String errPleaseEnterField(String field) {
    return 'Please enter your $field';
  }

  @override
  String get errPleaseEnterPasswordSignup => 'Please enter a password';

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get homeSubtitle => 'What do you want to do?';

  @override
  String get actionNewOrder => 'New Order';

  @override
  String get actionAddCustomer => 'Add Customer';

  @override
  String get actionCustomers => 'Customers';

  @override
  String get actionMeasurement => 'Measurement';

  @override
  String get statTotalOrders => 'Total Orders';

  @override
  String get statTotalCustomers => 'Total Customers';

  @override
  String get dashboardLoadErrorTitle => 'Couldn\'t load dashboard';

  @override
  String get sessionExpired => 'Your login has expired. Please log in again.';

  @override
  String get retry => 'Retry';

  @override
  String get showingLastKnownNumbers =>
      'Showing last known numbers — tap to refresh';

  @override
  String get todaysDelivery => 'Today\'s Delivery';

  @override
  String get noDeliveriesToday => 'No deliveries due today';

  @override
  String dueDateLabel(String date) {
    return 'Due $date';
  }

  @override
  String orderedDateLabel(String date) {
    return 'Ordered $date';
  }

  @override
  String balanceDueLabel(String amount) {
    return 'Balance due ₹$amount';
  }

  @override
  String get fullyPaid => 'Fully paid';

  @override
  String get profileTitle => 'Profile';

  @override
  String get failedToLoadProfile => 'Failed to load profile';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get shopIdLabel => 'Shop ID';

  @override
  String get statusLabel => 'Status';

  @override
  String get activeStatus => 'Active';

  @override
  String get inactiveStatus => 'Inactive';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get errSelectCustomer => 'Please select a customer';

  @override
  String get errAddGarmentCategory =>
      'Please add at least one garment category';

  @override
  String get errSelectDeliveryDate => 'Please select a delivery date';

  @override
  String get errValidTotalAmount => 'Please enter a valid total amount';

  @override
  String errNoMeasurementTemplate(String garment) {
    return '$garment has no measurement template — add one first';
  }

  @override
  String errValidUnitPriceFor(String garment) {
    return 'Enter a valid unit price for $garment';
  }

  @override
  String get speechNotAvailable => 'Speech recognition not available';

  @override
  String failedToPickImage(String error) {
    return 'Failed to pick image: $error';
  }

  @override
  String get newCategoryTitle => 'New Category';

  @override
  String get categoryNameHint => 'e.g. Kurta, Blazer, Blouse';

  @override
  String get shortDescriptionOptionalHint => 'Short description (optional)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get addCategoryButton => 'Add Category';

  @override
  String categoryAddedSuccess(String name) {
    return '$name added successfully';
  }

  @override
  String get failedToAddCategory => 'Failed to add category';

  @override
  String get addMeasurementFieldTitle => 'Add Measurement Field';

  @override
  String forGarmentLabel(String garment) {
    return 'for $garment';
  }

  @override
  String get fieldNameHint => 'e.g. Chest';

  @override
  String get unitInch => 'Inch';

  @override
  String get unitCm => 'CM';

  @override
  String get saveMeasurementFieldButton => 'Save Measurement Field';

  @override
  String get errEnterFieldName => 'Please enter a field name';

  @override
  String get measurementFieldAddedSuccess =>
      'Measurement field added successfully';

  @override
  String get failedToAddMeasurementField => 'Failed to add measurement field';

  @override
  String get newOrderTitle => 'New Order';

  @override
  String orderCreatedSuccess(String number) {
    return 'Order $number created successfully';
  }

  @override
  String orderUpdatedSuccess(String number) {
    return 'Order $number updated successfully';
  }

  @override
  String get failedToCreateOrder => 'Failed to create order';

  @override
  String get failedToUpdateOrder => 'Failed to update order';

  @override
  String get sectionCustomer => 'Customer';

  @override
  String get sectionCategorySizes => 'Category & Sizes';

  @override
  String get sectionReferencePhoto => 'Reference Photo';

  @override
  String get sectionPriority => 'Priority';

  @override
  String get sectionDeliveryPayment => 'Delivery & Payment';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get selectCustomerButton => 'Select Customer';

  @override
  String get changeLabel => 'Change';

  @override
  String get failedToLoadCategories => 'Failed to load categories';

  @override
  String get addChipLabel => 'Add';

  @override
  String get unitPriceLabel => 'Unit Price';

  @override
  String get unitPriceHint => 'e.g. 750';

  @override
  String get descriptionOptionalLabel => 'Description (optional)';

  @override
  String get descriptionHint => 'e.g. Cotton fabric';

  @override
  String get noSizesYet => 'No sizes yet — add one below.';

  @override
  String get checkingPreviousMeasurements =>
      'Checking previous measurements...';

  @override
  String get addReferencePhotoHint => 'Add design / reference photo';

  @override
  String get deliveryDateLabel => 'Delivery Date';

  @override
  String get selectDeliveryDateHint => 'Select delivery date';

  @override
  String get totalAmountLabel => 'Total Amount';

  @override
  String get totalAmountHint => 'e.g. 2500';

  @override
  String get advanceAmountLabel => 'Advance Amount';

  @override
  String get advanceAmountHint => 'e.g. 500';

  @override
  String get discountAmountOptionalLabel => 'Discount Amount (optional)';

  @override
  String get discountAmountHint => 'e.g. 100';

  @override
  String get specialInstructionsLabel => 'Special Instructions';

  @override
  String get specialInstructionsHint =>
      'Any extra detail the tailor should know';

  @override
  String get createOrderButton => 'Create Order';

  @override
  String get updateOrderButton => 'Update Order';

  @override
  String get selectCustomerSheetTitle => 'Select Customer';

  @override
  String get searchByNameOrNumberHint => 'Search by name or number';

  @override
  String get failedToLoadCustomers => 'Failed to load customers';

  @override
  String get noMatchingCustomer => 'No matching customer';

  @override
  String get addNewCustomerButton => 'Add New Customer';

  @override
  String get errEnterName => 'Please enter a name';

  @override
  String get errEnterNumber => 'Please enter a number';

  @override
  String get nameLabel => 'Name';

  @override
  String get enterCustomerNameHint => 'Enter customer name';

  @override
  String get enterPhoneNumberHint => 'Enter phone number';

  @override
  String get addressOptionalLabel => 'Address (optional)';

  @override
  String get enterAddressHint => 'Enter address';

  @override
  String get saveCustomerButton => 'Save Customer';

  @override
  String get failedToAddCustomer => 'Failed to add customer';

  @override
  String get takePhotoOption => 'Take Photo';

  @override
  String get chooseFromGalleryOption => 'Choose from Gallery';

  @override
  String get profileUpdatedSuccess => 'Profile updated successfully';

  @override
  String get failedToUpdateProfile => 'Failed to update profile';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get fullNameHint => 'Full name';

  @override
  String get errNameRequired => 'Name is required';

  @override
  String get mobileNumberHintShort => 'Mobile number';

  @override
  String get errMobileRequired => 'Mobile number is required';

  @override
  String get shopNameLabel2 => 'Shop Name';

  @override
  String get shopNameHint2 => 'Shop name';

  @override
  String get shopAddressLabel => 'Shop Address';

  @override
  String get shopAddressHint => 'Shop address';

  @override
  String get changePassword => 'Change password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get newPasswordHint => 'New password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Confirm new password';

  @override
  String get errPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get editCustomerTitle => 'Edit Customer';

  @override
  String get addCustomerTitle => 'Add Customer';

  @override
  String errPleaseEnterField2(String field) {
    return 'Please enter $field';
  }

  @override
  String get aNameLabel => 'a name';

  @override
  String get deleteCustomerTitle => 'Delete Customer';

  @override
  String deleteCustomerConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String customerUpdatedSuccess(String name) {
    return '$name updated successfully';
  }

  @override
  String get customerLabel => 'Customer';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get customerDeletedSuccess => 'Customer deleted successfully';

  @override
  String get failedToDeleteCustomer => 'Failed to delete customer';

  @override
  String customerAddedSuccess(String name) {
    return '$name added successfully';
  }

  @override
  String get deleteCustomerButton => 'Delete Customer';

  @override
  String get customersTitle => 'Customers';

  @override
  String totalCountSuffix(int count) {
    return '$count total';
  }

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get deleteFieldTitle => 'Delete field?';

  @override
  String deleteFieldConfirm(String field) {
    return 'This will permanently remove \"$field\". This action cannot be undone.';
  }

  @override
  String get editCategoryTitle => 'Edit Category';

  @override
  String categoryUpdatedSuccess(String name) {
    return '$name updated successfully';
  }

  @override
  String get failedToUpdateCategory => 'Failed to update category';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String deleteCategoryConfirm(String name) {
    return 'This will permanently remove \"$name\". This action cannot be undone.';
  }

  @override
  String get categoryDeletedSuccess => 'Category deleted successfully';

  @override
  String get failedToDeleteCategory => 'Failed to delete category';

  @override
  String get measurementFieldDeletedSuccess =>
      'Measurement field deleted successfully';

  @override
  String get failedToDeleteField => 'Failed to delete field';

  @override
  String get measurementsTitle => 'Measurements';

  @override
  String categoriesCountSuffix(int count) {
    return '$count categories';
  }

  @override
  String get noDescriptionAdded => 'No description added';

  @override
  String get measurementFieldsLabel => 'Measurement Fields';

  @override
  String get noMeasurementFieldsYet => 'No measurement fields yet.';

  @override
  String get editLabel => 'Edit';

  @override
  String get noCategoriesYet => 'No categories yet';

  @override
  String get deleteOrderTitle => 'Delete order?';

  @override
  String deleteOrderConfirm(String number) {
    return 'This will permanently remove order \"$number\". This action cannot be undone.';
  }

  @override
  String get orderDeletedSuccess => 'Order deleted successfully';

  @override
  String get failedToDeleteOrder => 'Failed to delete order';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get searchOrdersHint => 'Search by name, order ID or garment';

  @override
  String get allFilter => 'All';

  @override
  String get filterByDeliveryDate => 'Filter by delivery date';

  @override
  String get failedToLoadOrders => 'Failed to load orders';

  @override
  String get noOrdersFound => 'No orders found';

  @override
  String get tryDifferentSearchOrFilter => 'Try a different search or filter';

  @override
  String failedToLoadOrder(String error) {
    return 'Failed to load order: $error';
  }

  @override
  String get orderDetailStatusLabel => 'Status';

  @override
  String get orderDetailsLabel => 'Order Details';

  @override
  String get itemsAndMeasurementsLabel => 'Items & Measurements';

  @override
  String get amountLabel => 'Amount';

  @override
  String get assignedToLabel => 'Assigned To';

  @override
  String get changeStatusLabel => 'Change';

  @override
  String get shareLabel => 'Share';

  @override
  String get failedToLoadOrderDetail => 'Failed to load order';

  @override
  String get goBack => 'Go back';

  @override
  String get noItemsForOrder => 'No items added for this order.';

  @override
  String get noReferencePhotoForOrder =>
      'No reference photo added for this order.';

  @override
  String get photoUnavailable => 'Photo unavailable';

  @override
  String get failedToLoadMeasurementPdf => 'Failed to load measurement PDF';

  @override
  String get orderCancelled => 'Order Cancelled';

  @override
  String get orderNumberLabel => 'Order #';

  @override
  String get orderDateLabel => 'Order Date';

  @override
  String get deliveryLabel => 'Delivery';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String overdueByDays(int days) {
    return '${days}d overdue';
  }

  @override
  String dueInDays(int days) {
    return 'Due in ${days}d';
  }

  @override
  String get noCustomerInfoAvailable => 'No customer info available.';

  @override
  String unitPriceTotalLabel(String unit, String total) {
    return 'Unit ₹$unit  ·  Total ₹$total';
  }

  @override
  String get totalAmountAmountLabel => 'Total Amount';

  @override
  String get discountLabel => 'Discount';

  @override
  String get advancePaidLabel => 'Advance Paid';

  @override
  String get balanceDueLabel2 => 'Balance Due';

  @override
  String get noNotesForOrder => 'No special instructions added for this order.';

  @override
  String get updateOrderStatusTitle => 'Update Order Status';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileSubtitle => 'Your name, shop & contact details';

  @override
  String get measurementSubtitle => 'Manage size categories (Shirt, Pant...)';

  @override
  String get logoutTitle => 'Logout';

  @override
  String get logoutSubtitle => 'Sign out of your account';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get orderIdLabel => 'Order ID';

  @override
  String get viewAllLabel => 'View All';

  @override
  String customerOrdersTitle(String name) {
    return '$name\'s Orders';
  }

  @override
  String get noOrdersInStatus => 'No orders in this status';

  @override
  String get failedToLoadCustomer => 'Failed to load customer';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get noMeasurementsYet => 'No measurements yet';

  @override
  String get addressLabel2 => 'Address';

  @override
  String get noAddressAdded => 'No address added';

  @override
  String customerMeasurementsTitle(String name) {
    return '$name\'s Measurements';
  }

  @override
  String get searchCustomersHint => 'Search by name or number';

  @override
  String get noCustomersFound => 'No customers found';

  @override
  String get orderModeTitle => 'How do you want to create the order?';

  @override
  String get orderModeSubtitle =>
      'Choose one — you can always use the other next time';

  @override
  String get orderModeQuickTitle => 'Quick Order';

  @override
  String get orderModeQuickDesc => 'Photo of measurement slip + date + amount';

  @override
  String get orderModeFastBadge => 'FAST';

  @override
  String get orderModeDetailedTitle => 'Detailed Order';

  @override
  String get orderModeDetailedDesc =>
      'Enter garments, measurements and prices one by one';

  @override
  String get quickOrderTitle => 'Quick Order';

  @override
  String get sectionMeasurementSlip => 'Measurement Slip';

  @override
  String get addMeasurementSlipHint =>
      'Tap to take a photo of the\nmeasurement slip';

  @override
  String get errAddMeasurementSlip => 'Please add the measurement slip photo';

  @override
  String get errAdvanceMoreThanTotal =>
      'Advance cannot be more than total amount';

  @override
  String get balanceLabel => 'Balance';

  @override
  String get deliveryAmountTitle => 'Amount received on delivery';

  @override
  String get amountReceivedLabel => 'Amount received';

  @override
  String get confirmDeliveredButton => 'Mark as Delivered';

  @override
  String get errEnterValidAmount => 'Enter a valid amount';

  @override
  String get errAmountMoreThanBalance =>
      'Amount cannot be more than the balance';

  @override
  String wizStepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get wizStepCustomer => 'Who is it for?';

  @override
  String get wizStepGarment => 'What to stitch?';

  @override
  String get wizStepMeasure => 'Measurements';

  @override
  String get wizStepDesign => 'Design';

  @override
  String get wizStepDelivery => 'When to deliver?';

  @override
  String get wizStepMoney => 'Money';

  @override
  String get wizStepReview => 'Check and confirm';

  @override
  String get wizNext => 'Next';

  @override
  String get wizBack => 'Back';

  @override
  String get wizSkip => 'Skip';

  @override
  String get wizSearchCustomer => 'Type name or phone number';

  @override
  String get wizNewCustomer => 'New customer';

  @override
  String get wizChange => 'Change';

  @override
  String get wizNoCustomersMatch => 'No one found. Add them as a new customer.';

  @override
  String get wizSaveAndContinue => 'Save and continue';

  @override
  String get wizPickGarments =>
      'Tap what to stitch. Use + and − for more pieces.';

  @override
  String get wizNoGarments => 'No garments yet';

  @override
  String get wizAddStarterGarments => 'Add common garments';

  @override
  String wizSameAsLastTime(String date) {
    return 'Same as last time ($date)';
  }

  @override
  String get wizNoMeasureFields =>
      'No measurements are set up for this garment. You can go ahead.';

  @override
  String get wizTapToMeasure => 'Tap a measurement, then type it';

  @override
  String get wizAddPhoto => 'Add design photo';

  @override
  String get wizChangePhoto => 'Change photo';

  @override
  String get wizCamera => 'Camera';

  @override
  String get wizGallery => 'Gallery';

  @override
  String get wizNotesHint => 'Anything special? Tap the mic to speak.';

  @override
  String wizInDays(String count) {
    return '$count days';
  }

  @override
  String get wizOneWeek => '1 week';

  @override
  String wizInWeeks(String count) {
    return '$count weeks';
  }

  @override
  String get wizPickDate => 'Pick a date';

  @override
  String get wizUrgent => 'Urgent';

  @override
  String get wizUrgentHint => 'Shows first and reminds you every day';

  @override
  String get wizPricePerPiece => 'Price per piece';

  @override
  String get wizAdvance => 'Advance received';

  @override
  String get wizTotal => 'Total';

  @override
  String get wizBalance => 'Balance';

  @override
  String get wizEnterPrices => 'Enter a price for each garment';

  @override
  String get wizAdvanceTooHigh => 'Advance can\'t be more than the total';

  @override
  String get wizConfirmOrder => 'Confirm order';

  @override
  String get wizOrderSaved => 'Order saved';

  @override
  String get wizSendWhatsapp => 'Send on WhatsApp';

  @override
  String get wizDone => 'Done';

  @override
  String wizWhatsappMessage(
    String name,
    String number,
    String date,
    String total,
    String advance,
    String balance,
  ) {
    return 'Hello $name, your order $number is booked. Delivery on $date. Total ₹$total, advance ₹$advance, balance ₹$balance.';
  }

  @override
  String get wizWhatsappMissing => 'WhatsApp isn\'t installed on this phone';

  @override
  String wizDeliveryOn(String date) {
    return 'Delivery: $date';
  }

  @override
  String get wizLeaveTitle => 'Leave this order?';

  @override
  String get wizLeaveBody => 'What you entered will be lost.';

  @override
  String get wizLeave => 'Leave';

  @override
  String get wizStay => 'Stay';

  @override
  String get wizNoPhoto => 'No photo';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get stPending => 'New';

  @override
  String get stConfirmed => 'Confirmed';

  @override
  String get stInProgress => 'Stitching';

  @override
  String get stReady => 'Ready';

  @override
  String get stDelivered => 'Delivered';

  @override
  String get stCancelled => 'Cancelled';

  @override
  String get stReturned => 'Returned';

  @override
  String get nextStartStitching => 'Start stitching';

  @override
  String get nextMarkReady => 'Mark ready';

  @override
  String get nextHandOver => 'Hand over';

  @override
  String statusChangedTo(String name, String status) {
    return '$name: $status';
  }

  @override
  String get undo => 'Undo';

  @override
  String get tellOnWhatsapp => 'Tell on WhatsApp';

  @override
  String readyWhatsappMessage(String name, String number, String balance) {
    return 'Hello $name, your order $number is ready. Balance to pay: ₹$balance. Please collect it at your convenience.';
  }

  @override
  String get handOverTitle => 'Money taken now';

  @override
  String handOverOwed(String amount) {
    return 'Balance was ₹$amount';
  }

  @override
  String get handOverConfirm => 'Hand over';

  @override
  String get statusUpdateFailed => 'Couldn\'t change the order. Try again.';

  @override
  String get homeDueToday => 'Due today';

  @override
  String homeLate(String count) {
    return '$count late';
  }

  @override
  String get homeToCollect => 'To collect';

  @override
  String homeReadyCount(String count) {
    return '$count ready to collect';
  }

  @override
  String get homeTodayList => 'To deliver today';

  @override
  String get homeNothingDue => 'Nothing due today';

  @override
  String lateByDays(String days) {
    return '$days days late';
  }

  @override
  String owedAmount(String amount) {
    return '₹$amount to collect';
  }

  @override
  String get callAction => 'Call';

  @override
  String get whatsappAction => 'WhatsApp';

  @override
  String get homeTodayTitle => 'Today';

  @override
  String homeDueLine(String count) {
    return '$count orders to hand over';
  }

  @override
  String homeLateWord(String count) {
    return '$count late';
  }

  @override
  String get homeUpcoming => 'Coming up';

  @override
  String get languageLabel => 'Language';

  @override
  String get photoLabel => 'Add photo';

  @override
  String get editOrderTitle => 'Edit order';

  @override
  String editMeasuredCount(String done, String total) {
    return '$done of $total filled';
  }

  @override
  String get editNoDesign => 'No photo or notes';

  @override
  String get editPhotoAttached => 'Photo attached';

  @override
  String get editPriceMissing => 'Some prices are missing';

  @override
  String get editDiscardTitle => 'Discard your changes?';

  @override
  String get editDiscardBody => 'The order stays as it was.';

  @override
  String get editGarmentGone =>
      'A garment on this order was deleted from your list, so it isn\'t shown here.';

  @override
  String measurementCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
      one: '1 measurement',
      zero: 'No measurements yet',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountSubtitle => 'Erase this account for good';

  @override
  String get deleteAccountOwnerBody =>
      'This deletes your whole shop for good: every customer, order, measurement, payment and photo, and your staff\'s logins. It can\'t be undone.';

  @override
  String get deleteAccountStaffBody =>
      'This deletes your login for good. The shop and its orders stay.';

  @override
  String get deleteAccountPasswordHint => 'Your password, to confirm';

  @override
  String get deleteAccountConfirm => 'Delete for good';

  @override
  String get deleteAccountDone => 'Your account has been deleted';

  @override
  String get whatsappConsentTitle => 'Send order updates on WhatsApp';

  @override
  String get whatsappConsentHint =>
      'Ask the customer first. When off, they get no messages.';

  @override
  String get takePaymentAction => 'Take payment';

  @override
  String get takePaymentTitle => 'How much did they pay?';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get paidSoFarLabel => 'Paid';

  @override
  String get savePaymentButton => 'Save payment';
}
