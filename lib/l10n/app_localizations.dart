import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ur.dart';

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
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'RoomFlex'**
  String get appName;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @properties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get properties;

  /// No description provided for @tenants.
  ///
  /// In en, this message translates to:
  /// **'Tenants'**
  String get tenants;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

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

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @pullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get pullToRefresh;

  /// No description provided for @rentAmount.
  ///
  /// In en, this message translates to:
  /// **'Rent Amount'**
  String get rentAmount;

  /// No description provided for @securityDeposit.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit'**
  String get securityDeposit;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @pendingAmount.
  ///
  /// In en, this message translates to:
  /// **'Pending Amount'**
  String get pendingAmount;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @noticePeriod.
  ///
  /// In en, this message translates to:
  /// **'Notice Period'**
  String get noticePeriod;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String daysRemaining(int days);

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @rentCleared.
  ///
  /// In en, this message translates to:
  /// **'Rent Cleared'**
  String get rentCleared;

  /// No description provided for @roomInspected.
  ///
  /// In en, this message translates to:
  /// **'Room Inspected'**
  String get roomInspected;

  /// No description provided for @depositsReturned.
  ///
  /// In en, this message translates to:
  /// **'Deposits Returned'**
  String get depositsReturned;

  /// No description provided for @completeCheckout.
  ///
  /// In en, this message translates to:
  /// **'Complete Checkout'**
  String get completeCheckout;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @newAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New Announcement'**
  String get newAnnouncement;

  /// No description provided for @communityBoard.
  ///
  /// In en, this message translates to:
  /// **'Community Board'**
  String get communityBoard;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @important.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get important;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @roomAssets.
  ///
  /// In en, this message translates to:
  /// **'Room Assets'**
  String get roomAssets;

  /// No description provided for @reportDamage.
  ///
  /// In en, this message translates to:
  /// **'Report Damage'**
  String get reportDamage;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @fair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get fair;

  /// No description provided for @damaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get damaged;

  /// No description provided for @floorPlan.
  ///
  /// In en, this message translates to:
  /// **'Floor Plan'**
  String get floorPlan;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @occupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get occupied;

  /// No description provided for @onNotice.
  ///
  /// In en, this message translates to:
  /// **'On Notice'**
  String get onNotice;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @regionalSettings.
  ///
  /// In en, this message translates to:
  /// **'Regional Settings'**
  String get regionalSettings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @darkModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get darkModeEnabled;

  /// No description provided for @lightModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lightModeEnabled;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred currency'**
  String get selectCurrency;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get chooseLanguage;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'RoomFlex is a comprehensive property management solution.'**
  String get appDescription;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInfo;

  /// No description provided for @tellUsAboutProperty.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your property'**
  String get tellUsAboutProperty;

  /// No description provided for @propertyName.
  ///
  /// In en, this message translates to:
  /// **'Property Name'**
  String get propertyName;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @streetAddress.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get streetAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN Code'**
  String get pinCode;

  /// No description provided for @contactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get contactNumber;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @propertyStructure.
  ///
  /// In en, this message translates to:
  /// **'Property Structure'**
  String get propertyStructure;

  /// No description provided for @propertyPhotos.
  ///
  /// In en, this message translates to:
  /// **'Property Photos'**
  String get propertyPhotos;

  /// No description provided for @amenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenities;

  /// No description provided for @propertySummary.
  ///
  /// In en, this message translates to:
  /// **'Property Summary'**
  String get propertySummary;

  /// No description provided for @addFloor.
  ///
  /// In en, this message translates to:
  /// **'Add Floor'**
  String get addFloor;

  /// No description provided for @addRoom.
  ///
  /// In en, this message translates to:
  /// **'Add Room'**
  String get addRoom;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get addPhotos;

  /// No description provided for @noPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos added yet'**
  String get noPhotos;

  /// No description provided for @filterProperties.
  ///
  /// In en, this message translates to:
  /// **'Filter Properties'**
  String get filterProperties;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search name, location...'**
  String get searchPlaceholder;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'{count} Posts'**
  String posts(int count);

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected Error occurred'**
  String get unexpectedError;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session Expired'**
  String get sessionExpired;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a reset link'**
  String get resetPasswordDesc;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// No description provided for @zipCode.
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get zipCode;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccess;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get setPassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @helpAndFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQs'**
  String get helpAndFaq;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select Start Date'**
  String get selectStartDate;

  /// No description provided for @proratedMessage.
  ///
  /// In en, this message translates to:
  /// **'First month rent will be prorated based on move-in date'**
  String get proratedMessage;

  /// No description provided for @endDateOptional.
  ///
  /// In en, this message translates to:
  /// **'End Date (Optional)'**
  String get endDateOptional;

  /// No description provided for @supportingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Supporting Documents'**
  String get supportingDocuments;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload documents'**
  String get tapToUpload;

  /// No description provided for @documentExamples.
  ///
  /// In en, this message translates to:
  /// **'ID Proof, Employment Letter, Rental Agreement'**
  String get documentExamples;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents uploaded yet'**
  String get noDocuments;

  /// No description provided for @selectValidRoomError.
  ///
  /// In en, this message translates to:
  /// **'Please select a property and room first'**
  String get selectValidRoomError;

  /// No description provided for @tenantAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tenant added successfully'**
  String get tenantAddedSuccess;

  /// No description provided for @completeAndSave.
  ///
  /// In en, this message translates to:
  /// **'Complete & Save'**
  String get completeAndSave;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @fixedBills.
  ///
  /// In en, this message translates to:
  /// **'Fixed Bills'**
  String get fixedBills;

  /// No description provided for @selectPropertyError.
  ///
  /// In en, this message translates to:
  /// **'Please select a property first'**
  String get selectPropertyError;

  /// No description provided for @fillTenantDetailsError.
  ///
  /// In en, this message translates to:
  /// **'Please fill all tenant details'**
  String get fillTenantDetailsError;

  /// No description provided for @enterRentDetailsError.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid rent details'**
  String get enterRentDetailsError;

  /// No description provided for @selectStartDateError.
  ///
  /// In en, this message translates to:
  /// **'Please select a start date'**
  String get selectStartDateError;

  /// No description provided for @titleAddTenant.
  ///
  /// In en, this message translates to:
  /// **'Add Tenant'**
  String get titleAddTenant;

  /// No description provided for @stepProperty.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get stepProperty;

  /// No description provided for @stepTenants.
  ///
  /// In en, this message translates to:
  /// **'Tenants'**
  String get stepTenants;

  /// No description provided for @stepRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get stepRent;

  /// No description provided for @stepUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get stepUtilities;

  /// No description provided for @stepAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get stepAgreement;

  /// No description provided for @selectPropertyUnit.
  ///
  /// In en, this message translates to:
  /// **'Select Property Unit'**
  String get selectPropertyUnit;

  /// No description provided for @chooseWhereTenantStays.
  ///
  /// In en, this message translates to:
  /// **'Choose where the tenant will stay'**
  String get chooseWhereTenantStays;

  /// No description provided for @chooseProperty.
  ///
  /// In en, this message translates to:
  /// **'Choose Property'**
  String get chooseProperty;

  /// No description provided for @propertiesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Properties Available'**
  String get propertiesAvailable;

  /// No description provided for @floorOptional.
  ///
  /// In en, this message translates to:
  /// **'Floor (Optional)'**
  String get floorOptional;

  /// No description provided for @roomOptional.
  ///
  /// In en, this message translates to:
  /// **'Room (Optional)'**
  String get roomOptional;

  /// No description provided for @bedOptional.
  ///
  /// In en, this message translates to:
  /// **'Bed (Optional)'**
  String get bedOptional;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get room;

  /// No description provided for @bed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get bed;

  /// No description provided for @tenantDetails.
  ///
  /// In en, this message translates to:
  /// **'Tenant Details'**
  String get tenantDetails;

  /// No description provided for @addMultipleTenantsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add multiple tenants if sharing the room'**
  String get addMultipleTenantsDesc;

  /// No description provided for @multipleTenants.
  ///
  /// In en, this message translates to:
  /// **'Multiple Tenants'**
  String get multipleTenants;

  /// No description provided for @removeTenantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Tenants?'**
  String get removeTenantsTitle;

  /// No description provided for @removeTenantsBody.
  ///
  /// In en, this message translates to:
  /// **'Switching this off will remove all additional tenants.'**
  String get removeTenantsBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @tenantIndex.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get tenantIndex;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhone;

  /// No description provided for @numberOfPersons.
  ///
  /// In en, this message translates to:
  /// **'Number of Persons'**
  String get numberOfPersons;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get emergencyContacts;

  /// No description provided for @addEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Add Emergency Contact'**
  String get addEmergencyContact;

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation;

  /// No description provided for @monthlyRent.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent'**
  String get monthlyRent;

  /// No description provided for @enterValidDeposit.
  ///
  /// In en, this message translates to:
  /// **'Enter valid security deposit'**
  String get enterValidDeposit;

  /// No description provided for @enableRentIncrease.
  ///
  /// In en, this message translates to:
  /// **'Enable Rent Increase'**
  String get enableRentIncrease;

  /// No description provided for @afterMonths.
  ///
  /// In en, this message translates to:
  /// **'After Months'**
  String get afterMonths;

  /// No description provided for @invalidMonths.
  ///
  /// In en, this message translates to:
  /// **'Invalid months'**
  String get invalidMonths;

  /// No description provided for @increasePercent.
  ///
  /// In en, this message translates to:
  /// **'Increase %'**
  String get increasePercent;

  /// No description provided for @invalidPercent.
  ///
  /// In en, this message translates to:
  /// **'Invalid percentage'**
  String get invalidPercent;

  /// No description provided for @utilitiesAndBills.
  ///
  /// In en, this message translates to:
  /// **'Utilities & Bills'**
  String get utilitiesAndBills;

  /// No description provided for @utilitiesDesc.
  ///
  /// In en, this message translates to:
  /// **'Select utilities included in rent'**
  String get utilitiesDesc;

  /// No description provided for @addFixedBill.
  ///
  /// In en, this message translates to:
  /// **'Add Fixed Bill'**
  String get addFixedBill;

  /// No description provided for @billName.
  ///
  /// In en, this message translates to:
  /// **'Bill Name'**
  String get billName;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// No description provided for @agreementAndDocs.
  ///
  /// In en, this message translates to:
  /// **'Agreement & Documents'**
  String get agreementAndDocs;

  /// No description provided for @agreementDesc.
  ///
  /// In en, this message translates to:
  /// **'Upload rental agreement and other docs'**
  String get agreementDesc;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @vacant.
  ///
  /// In en, this message translates to:
  /// **'Vacant'**
  String get vacant;

  /// No description provided for @noRoomsOnFloor.
  ///
  /// In en, this message translates to:
  /// **'No rooms on this floor'**
  String get noRoomsOnFloor;

  /// No description provided for @rented.
  ///
  /// In en, this message translates to:
  /// **'Rented'**
  String get rented;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @occupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get occupancy;

  /// No description provided for @beds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get beds;

  /// No description provided for @estRevenue.
  ///
  /// In en, this message translates to:
  /// **'Est. Revenue'**
  String get estRevenue;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get perMonth;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @noLayoutDetails.
  ///
  /// In en, this message translates to:
  /// **'No layout details available'**
  String get noLayoutDetails;

  /// No description provided for @unitsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Units'**
  String get unitsTotal;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @myResidences.
  ///
  /// In en, this message translates to:
  /// **'My Residences'**
  String get myResidences;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @noPropertiesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No properties assigned'**
  String get noPropertiesAssigned;

  /// No description provided for @imageError.
  ///
  /// In en, this message translates to:
  /// **'Image not available'**
  String get imageError;

  /// No description provided for @rentPaid.
  ///
  /// In en, this message translates to:
  /// **'Rent Paid'**
  String get rentPaid;

  /// No description provided for @rentPending.
  ///
  /// In en, this message translates to:
  /// **'Rent Pending'**
  String get rentPending;

  /// No description provided for @rentDue.
  ///
  /// In en, this message translates to:
  /// **'Rent Due'**
  String get rentDue;

  /// No description provided for @rentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Rent Overdue'**
  String get rentOverdue;

  /// No description provided for @passwordShortError.
  ///
  /// In en, this message translates to:
  /// **'Password is too short'**
  String get passwordShortError;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @takeScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Take Screenshot'**
  String get takeScreenshot;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @proofUploaded.
  ///
  /// In en, this message translates to:
  /// **'Proof Uploaded'**
  String get proofUploaded;

  /// No description provided for @phoneOrEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone or Email'**
  String get phoneOrEmailLabel;

  /// No description provided for @phoneOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone or email'**
  String get phoneOrEmailHint;

  /// No description provided for @phoneOrEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone or email'**
  String get phoneOrEmailError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordEmptyError;

  /// No description provided for @setNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get setNewPasswordTitle;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @dividerOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get dividerOr;

  /// No description provided for @welcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBackTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInSubtitle;

  /// No description provided for @enterNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPasswordHint;

  /// No description provided for @minPasswordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get minPasswordLengthError;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @reEnterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get reEnterPasswordHint;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully'**
  String get resetPasswordSuccess;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed'**
  String get resetFailed;

  /// No description provided for @setNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a strong password'**
  String get setNewPasswordSubtitle;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone to reset password'**
  String get forgotPasswordSubtitle;

  /// No description provided for @emailOrPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or Phone'**
  String get emailOrPhoneLabel;

  /// No description provided for @emailOrPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email or phone'**
  String get emailOrPhoneHint;

  /// No description provided for @sendCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCodeButton;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @failedToSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Failed to send OTP'**
  String get failedToSendOtp;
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
      <String>['en', 'hi', 'ur'].contains(locale.languageCode);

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
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
