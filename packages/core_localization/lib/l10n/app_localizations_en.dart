// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TYRIOS Field Sales Lite';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Continue';

  @override
  String get leadsTitle => 'Leads';

  @override
  String get searchLeads => 'Search by name';

  @override
  String get offline => 'Offline · showing saved leads';

  @override
  String get noLeads => 'No leads found';

  @override
  String get loadError => 'Could not load leads. Pull to retry.';

  @override
  String get newLead => 'New lead';

  @override
  String get name => 'Name';

  @override
  String get company => 'Company';

  @override
  String get phone => 'Phone';

  @override
  String get status => 'Status';

  @override
  String get save => 'Save lead';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidPhone => 'Enter a valid 10-digit Indian mobile number';

  @override
  String get syncConflict =>
      'This lead changed on the server. Your local edit is saved in the conflict queue.';

  @override
  String get logout => 'Sign out';

  @override
  String get retrySync => 'Retry sync';

  @override
  String get statusNew => 'New';

  @override
  String get statusContacted => 'Contacted';

  @override
  String get statusQualified => 'Qualified';

  @override
  String get statusWon => 'Won';

  @override
  String get statusLost => 'Lost';

  @override
  String get loadMore => 'Load more';

  @override
  String get demoAccountHint => 'Demo accounts · password Pass@123';

  @override
  String get loginError => 'Login failed. Check your details and try again.';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get loginSuccess => 'Signed in successfully.';

  @override
  String get confirmLogoutTitle => 'Sign out?';

  @override
  String get confirmLogoutMessage =>
      'You’ll need to sign in again to access your leads.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmLogout => 'Sign out';

  @override
  String get managerOnlyStatus => 'Only managers can mark leads Won or Lost.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profile => 'PROFILE';

  @override
  String get addProfilePhoto => 'Add profile photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get yourName => 'Your name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get addPhoneNumber => 'Add phone number';

  @override
  String get memberSince => 'Member since';

  @override
  String get notProvided => 'Not provided';

  @override
  String get preferences => 'PREFERENCES';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkAppearance => 'Use the dark appearance';

  @override
  String get lightAppearance => 'Use the light appearance';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSubtitle => 'Receive updates about your work';

  @override
  String get biometricSignIn => 'Biometric sign in';

  @override
  String get biometricSubtitle => 'Use your device biometrics to sign in';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose the language for the app.';

  @override
  String get about => 'ABOUT';

  @override
  String get deviceAndApp => 'Device and app';

  @override
  String get deviceInfoLoading => 'Loading device details…';

  @override
  String get deviceInfoUnavailable => 'Device information unavailable';

  @override
  String get accountType => 'Account type';

  @override
  String get manager => 'Manager';

  @override
  String get salesRepresentative => 'Sales representative';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPlaceholder =>
      'This is a sample privacy policy screen. Details about how your information is collected, used, and protected will be provided here.';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get termsPlaceholder =>
      'This is a sample terms of service screen. The terms and conditions for using this app will be provided here.';
}
