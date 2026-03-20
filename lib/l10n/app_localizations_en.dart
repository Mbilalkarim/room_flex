// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'RoomFlex';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get properties => 'Properties';

  @override
  String get tenants => 'Tenants';

  @override
  String get payments => 'Payments';

  @override
  String get settings => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get logout => 'Logout';

  @override
  String get search => 'Search';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get noData => 'No data available';

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get rentAmount => 'Rent Amount';

  @override
  String get securityDeposit => 'Security Deposit';

  @override
  String get dueDate => 'Due Date';

  @override
  String get paidAmount => 'Paid Amount';

  @override
  String get pendingAmount => 'Pending Amount';

  @override
  String get paymentStatus => 'Payment Status';

  @override
  String get paid => 'Paid';

  @override
  String get due => 'Due';

  @override
  String get overdue => 'Overdue';

  @override
  String get pending => 'Pending';

  @override
  String get noticePeriod => 'Notice Period';

  @override
  String daysRemaining(int days) {
    return '$days days remaining';
  }

  @override
  String get checkout => 'Checkout';

  @override
  String get rentCleared => 'Rent Cleared';

  @override
  String get roomInspected => 'Room Inspected';

  @override
  String get depositsReturned => 'Deposits Returned';

  @override
  String get completeCheckout => 'Complete Checkout';

  @override
  String get announcements => 'Announcements';

  @override
  String get newAnnouncement => 'New Announcement';

  @override
  String get communityBoard => 'Community Board';

  @override
  String get priority => 'Priority';

  @override
  String get normal => 'Normal';

  @override
  String get important => 'Important';

  @override
  String get urgent => 'Urgent';

  @override
  String get roomAssets => 'Room Assets';

  @override
  String get reportDamage => 'Report Damage';

  @override
  String get condition => 'Condition';

  @override
  String get good => 'Good';

  @override
  String get fair => 'Fair';

  @override
  String get damaged => 'Damaged';

  @override
  String get floorPlan => 'Floor Plan';

  @override
  String get available => 'Available';

  @override
  String get occupied => 'Occupied';

  @override
  String get onNotice => 'On Notice';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get currency => 'Currency';

  @override
  String get regionalSettings => 'Regional Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get about => 'About';

  @override
  String get darkModeEnabled => 'On';

  @override
  String get lightModeEnabled => 'Off';

  @override
  String get selectCurrency => 'Select your preferred currency';

  @override
  String get chooseLanguage => 'Choose your preferred language';

  @override
  String get appDescription =>
      'RoomFlex is a comprehensive property management solution.';

  @override
  String get version => 'Version';

  @override
  String get basicInfo => 'Basic Information';

  @override
  String get tellUsAboutProperty => 'Tell us about your property';

  @override
  String get propertyName => 'Property Name';

  @override
  String get address => 'Address';

  @override
  String get streetAddress => 'Street Address';

  @override
  String get city => 'City';

  @override
  String get pinCode => 'PIN Code';

  @override
  String get contactNumber => 'Contact Number';

  @override
  String get description => 'Description';

  @override
  String get propertyStructure => 'Property Structure';

  @override
  String get propertyPhotos => 'Property Photos';

  @override
  String get amenities => 'Amenities';

  @override
  String get propertySummary => 'Property Summary';

  @override
  String get addFloor => 'Add Floor';

  @override
  String get addRoom => 'Add Room';

  @override
  String get addPhotos => 'Add Photos';

  @override
  String get noPhotos => 'No photos added yet';

  @override
  String get filterProperties => 'Filter Properties';

  @override
  String get searchPlaceholder => 'Search name, location...';

  @override
  String posts(int count) {
    return '$count Posts';
  }

  @override
  String get unexpectedError => 'Unexpected Error occurred';

  @override
  String get sessionExpired => 'Session Expired';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordDesc => 'Enter your email to receive a reset link';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get send => 'Send';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get changeEmail => 'Change Email';

  @override
  String get zipCode => 'Zip Code';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get setPassword => 'Set Password';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get newPassword => 'New Password';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get notifications => 'Notifications';

  @override
  String get helpAndFaq => 'Help & FAQs';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get selectStartDate => 'Select Start Date';

  @override
  String get proratedMessage =>
      'First month rent will be prorated based on move-in date';

  @override
  String get endDateOptional => 'End Date (Optional)';

  @override
  String get supportingDocuments => 'Supporting Documents';

  @override
  String get tapToUpload => 'Tap to upload documents';

  @override
  String get documentExamples =>
      'ID Proof, Employment Letter, Rental Agreement';

  @override
  String get noDocuments => 'No documents uploaded yet';

  @override
  String get selectValidRoomError => 'Please select a property and room first';

  @override
  String get tenantAddedSuccess => 'Tenant added successfully';

  @override
  String get completeAndSave => 'Complete & Save';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get fixedBills => 'Fixed Bills';

  @override
  String get selectPropertyError => 'Please select a property first';

  @override
  String get fillTenantDetailsError => 'Please fill all tenant details';

  @override
  String get enterRentDetailsError => 'Please enter valid rent details';

  @override
  String get selectStartDateError => 'Please select a start date';

  @override
  String get titleAddTenant => 'Add Tenant';

  @override
  String get stepProperty => 'Property';

  @override
  String get stepTenants => 'Tenants';

  @override
  String get stepRent => 'Rent';

  @override
  String get stepUtilities => 'Utilities';

  @override
  String get stepAgreement => 'Agreement';

  @override
  String get selectPropertyUnit => 'Select Property Unit';

  @override
  String get chooseWhereTenantStays => 'Choose where the tenant will stay';

  @override
  String get chooseProperty => 'Choose Property';

  @override
  String get propertiesAvailable => 'Properties Available';

  @override
  String get floorOptional => 'Floor (Optional)';

  @override
  String get roomOptional => 'Room (Optional)';

  @override
  String get bedOptional => 'Bed (Optional)';

  @override
  String get room => 'Room';

  @override
  String get bed => 'Bed';

  @override
  String get tenantDetails => 'Tenant Details';

  @override
  String get addMultipleTenantsDesc =>
      'Add multiple tenants if sharing the room';

  @override
  String get multipleTenants => 'Multiple Tenants';

  @override
  String get removeTenantsTitle => 'Remove Tenants?';

  @override
  String get removeTenantsBody =>
      'Switching this off will remove all additional tenants.';

  @override
  String get remove => 'Remove';

  @override
  String get tenantIndex => 'Tenant';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidPhone => 'Invalid phone number';

  @override
  String get numberOfPersons => 'Number of Persons';

  @override
  String get emergencyContacts => 'Emergency Contacts';

  @override
  String get addEmergencyContact => 'Add Emergency Contact';

  @override
  String get relation => 'Relation';

  @override
  String get monthlyRent => 'Monthly Rent';

  @override
  String get enterValidDeposit => 'Enter valid security deposit';

  @override
  String get enableRentIncrease => 'Enable Rent Increase';

  @override
  String get afterMonths => 'After Months';

  @override
  String get invalidMonths => 'Invalid months';

  @override
  String get increasePercent => 'Increase %';

  @override
  String get invalidPercent => 'Invalid percentage';

  @override
  String get utilitiesAndBills => 'Utilities & Bills';

  @override
  String get utilitiesDesc => 'Select utilities included in rent';

  @override
  String get addFixedBill => 'Add Fixed Bill';

  @override
  String get billName => 'Bill Name';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get agreementAndDocs => 'Agreement & Documents';

  @override
  String get agreementDesc => 'Upload rental agreement and other docs';

  @override
  String get amount => 'Amount';

  @override
  String get vacant => 'Vacant';

  @override
  String get noRoomsOnFloor => 'No rooms on this floor';

  @override
  String get rented => 'Rented';

  @override
  String get partial => 'Partial';

  @override
  String get occupancy => 'Occupancy';

  @override
  String get beds => 'Beds';

  @override
  String get estRevenue => 'Est. Revenue';

  @override
  String get perMonth => '/month';

  @override
  String get layout => 'Layout';

  @override
  String get plan => 'Plan';

  @override
  String get noLayoutDetails => 'No layout details available';

  @override
  String get unitsTotal => 'Total Units';

  @override
  String get units => 'Units';

  @override
  String get myResidences => 'My Residences';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get noPropertiesAssigned => 'No properties assigned';

  @override
  String get imageError => 'Image not available';

  @override
  String get rentPaid => 'Rent Paid';

  @override
  String get rentPending => 'Rent Pending';

  @override
  String get rentDue => 'Rent Due';

  @override
  String get rentOverdue => 'Rent Overdue';

  @override
  String get passwordShortError => 'Password is too short';

  @override
  String get signInButton => 'Sign In';

  @override
  String get takeScreenshot => 'Take Screenshot';

  @override
  String get uploading => 'Uploading...';

  @override
  String get proofUploaded => 'Proof Uploaded';

  @override
  String get phoneOrEmailLabel => 'Phone or Email';

  @override
  String get phoneOrEmailHint => 'Enter phone or email';

  @override
  String get phoneOrEmailError => 'Please enter a valid phone or email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordEmptyError => 'Password is required';

  @override
  String get setNewPasswordTitle => 'Set New Password';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get dividerOr => 'Or';

  @override
  String get welcomeBackTitle => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to continue';

  @override
  String get enterNewPasswordHint => 'Enter new password';

  @override
  String get minPasswordLengthError => 'Password must be at least 6 characters';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get reEnterPasswordHint => 'Re-enter password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get resetPasswordSuccess => 'Password reset successfully';

  @override
  String get resetFailed => 'Password reset failed';

  @override
  String get setNewPasswordSubtitle => 'Create a strong password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email or phone to reset password';

  @override
  String get emailOrPhoneLabel => 'Email or Phone';

  @override
  String get emailOrPhoneHint => 'Enter email or phone';

  @override
  String get sendCodeButton => 'Send Code';

  @override
  String get backToSignIn => 'Back to Sign In';

  @override
  String get failedToSendOtp => 'Failed to send OTP';
}
