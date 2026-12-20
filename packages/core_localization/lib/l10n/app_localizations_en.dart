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
}
