// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'TYRIOS Field Sales Lite';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get login => 'Weiter';

  @override
  String get leadsTitle => 'Interessenten';

  @override
  String get searchLeads => 'Nach Namen suchen';

  @override
  String get offline => 'Offline · gespeicherte Interessenten werden angezeigt';

  @override
  String get noLeads => 'Keine Interessenten gefunden';

  @override
  String get loadError =>
      'Interessenten konnten nicht geladen werden. Zum Wiederholen nach unten ziehen.';

  @override
  String get newLead => 'Neuer Interessent';

  @override
  String get name => 'Name';

  @override
  String get company => 'Unternehmen';

  @override
  String get phone => 'Telefon';

  @override
  String get status => 'Status';

  @override
  String get save => 'Interessent speichern';

  @override
  String get requiredField => 'Dieses Feld ist erforderlich';

  @override
  String get invalidPhone =>
      'Geben Sie eine gültige indische Mobilnummer mit 10 Ziffern ein';

  @override
  String get syncConflict =>
      'Dieser Interessent wurde auf dem Server geändert. Ihre lokale Änderung wurde in der Konfliktwarteschlange gespeichert.';

  @override
  String get logout => 'Abmelden';

  @override
  String get retrySync => 'Synchronisierung wiederholen';

  @override
  String get statusNew => 'Neu';

  @override
  String get statusContacted => 'Kontaktiert';

  @override
  String get statusQualified => 'Qualifiziert';

  @override
  String get statusWon => 'Gewonnen';

  @override
  String get statusLost => 'Verloren';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get demoAccountHint => 'Demokonten · Passwort Pass@123';

  @override
  String get loginError =>
      'Anmeldung fehlgeschlagen. Prüfen Sie Ihre Angaben und versuchen Sie es erneut.';

  @override
  String get sessionExpired =>
      'Ihre Sitzung ist abgelaufen. Bitte melden Sie sich erneut an.';

  @override
  String get loginSuccess => 'Erfolgreich angemeldet.';

  @override
  String get confirmLogoutTitle => 'Abmelden?';

  @override
  String get confirmLogoutMessage =>
      'Sie müssen sich erneut anmelden, um auf Ihre Interessenten zuzugreifen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirmLogout => 'Abmelden';

  @override
  String get managerOnlyStatus =>
      'Nur Manager können Interessenten als gewonnen oder verloren markieren.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get profile => 'PROFIL';

  @override
  String get addProfilePhoto => 'Profilfoto hinzufügen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get yourName => 'Ihr Name';

  @override
  String get phoneNumber => 'Telefonnummer';

  @override
  String get addPhoneNumber => 'Telefonnummer hinzufügen';

  @override
  String get memberSince => 'Mitglied seit';

  @override
  String get notProvided => 'Nicht angegeben';

  @override
  String get preferences => 'EINSTELLUNGEN';

  @override
  String get darkMode => 'Dunkelmodus';

  @override
  String get darkAppearance => 'Dunkles Design verwenden';

  @override
  String get lightAppearance => 'Helles Design verwenden';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationsSubtitle => 'Updates zu Ihrer Arbeit erhalten';

  @override
  String get biometricSignIn => 'Biometrische Anmeldung';

  @override
  String get biometricSubtitle => 'Mit Biometrie Ihres Geräts anmelden';

  @override
  String get language => 'Sprache';

  @override
  String get chooseLanguage => 'Wählen Sie die App-Sprache.';

  @override
  String get about => 'ÜBER';

  @override
  String get deviceAndApp => 'Gerät und App';

  @override
  String get deviceInfoLoading => 'Gerätedetails werden geladen…';

  @override
  String get deviceInfoUnavailable => 'Geräteinformationen nicht verfügbar';

  @override
  String get accountType => 'Kontotyp';

  @override
  String get manager => 'Manager';

  @override
  String get salesRepresentative => 'Vertriebsmitarbeiter';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPlaceholder =>
      'Dies ist eine Beispielseite zur Datenschutzerklärung. Hier werden Angaben zur Erhebung, Nutzung und zum Schutz Ihrer Daten bereitgestellt.';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get termsPlaceholder =>
      'Dies ist eine Beispielseite mit Nutzungsbedingungen. Hier werden die Bedingungen für die Nutzung der App bereitgestellt.';
}
