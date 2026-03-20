import 'package:room_flex/l10n/app_localizations.dart';
import 'package:room_flex/routes/app_routes.dart';

class Strings {
  /// Subscription Screen Text

  // Note: These getters use the navigator context to fetch localized strings
  AppLocalizations? get _loc =>
      AppLocalizations.of(navigatorKey.currentContext!);

  String get unexpectedErrorOccurred =>
      _loc?.unexpectedError ?? "Unexpected Error";
  String get sessionExpiredError => "Session Expired"; // Missing key fallback
  String get forgotPassword => _loc?.forgotPassword ?? "Forgot Password";
  String get resetPassword => _loc?.resetPassword ?? "Reset Password";
  String get resetPasswordDesc1 => _loc?.resetPasswordDesc ?? "";
  String get enterYourEmail => _loc?.enterEmail ?? "Enter Email";
  String get send => _loc?.send ?? "Send";
  String get confirmOtp => _loc?.verifyOtp ?? "Verify OTP";
  String get confirmOtpDesc => "Enter the code sent to your email";
  String get resendCode => _loc?.resendCode ?? "Resend Code";
  String get sendIn => "Send in";
  String get changeEmail => _loc?.changeEmail ?? "Change Email";
  String get confirm => _loc?.confirm ?? "Confirm";
  String get country => "Country";
  String get enterYourCountry => "Enter your country";
  String get city => _loc?.city ?? "City";
  String get enterYourCity => "Enter your city";
  String get zipcode => _loc?.zipCode ?? "Zip Code";
  String get enterYourZipcode => "Enter your zip code";
  String get passwordChangeSuccess =>
      _loc?.passwordChangedSuccess ?? "Password Changed";
  String get congratulations => "Congratulations";
  String get success => _loc?.success ?? "Success";
  String get setPassword => _loc?.setPassword ?? "Set Password";
  String get passwordsDoNotMatch => "Passwords do not match";
  String get enterYourPassword => _loc?.enterPassword ?? "Enter Password";
  String get reEnterYourPassword => "Re-enter Password";
  String get setANewPassword => "Set a New Password";
  String get newPassword => _loc?.newPassword ?? "New Password";
  String get newPasswordDesc => "Enter your new password below";

  String get editProfile => _loc?.editProfile ?? "Edit Profile";
  String get name => _loc?.name ?? "Name";
  String get enterYourName => "Enter your name";
  String get phone => _loc?.phone ?? "Phone";
  String get enterPhoneNumber => "Enter phone number";
  String get address => _loc?.address ?? "Address";
  String get enterYourAddress => "Enter your address";
  String get saveChange => _loc?.saveChanges ?? "Save Changes";
  String get nameRequired => "Name is required";
  String get phoneRequired => "Phone is required";
  String get addressRequired => "Address is required";
  String get takePhoto => "Take Photo";
  String get chooseFromGallery => "Choose from Gallery";
  String get profileUpdated => "Profile Updated";
  String get congratulation => "Congratulation";
  String get profileUpdateSuccessMessage => "Profile updated successfully";

  String get profile => _loc?.profile ?? "Profile";
  String get edit => _loc?.edit ?? "Edit";
  String get platinumMember => "Platinum Member";
  String get setting => _loc?.settings ?? "Settings";
  String get notification => _loc?.notifications ?? "Notifications";
  String get helpAndFaqs => _loc?.helpAndFaq ?? "Help & FAQs";
  String get privacyPolicy => _loc?.privacyPolicy ?? "Privacy Policy";
  String get termAndConditions =>
      _loc?.termsAndConditions ?? "Terms & Conditions";
  String get logout => _loc?.logout ?? "Logout";
}
