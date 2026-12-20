// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'TYRIOS Field Sales Lite';

  @override
  String get loginTitle => 'সাইন ইন করুন';

  @override
  String get email => 'ইমেল';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get login => 'চালিয়ে যান';

  @override
  String get leadsTitle => 'সম্ভাব্য গ্রাহক';

  @override
  String get searchLeads => 'নাম দিয়ে খুঁজুন';

  @override
  String get offline => 'অফলাইন · সংরক্ষিত সম্ভাব্য গ্রাহক দেখানো হচ্ছে';

  @override
  String get noLeads => 'কোনো সম্ভাব্য গ্রাহক পাওয়া যায়নি';

  @override
  String get loadError =>
      'সম্ভাব্য গ্রাহক লোড করা যায়নি। আবার চেষ্টা করতে নিচে টানুন।';

  @override
  String get newLead => 'নতুন সম্ভাব্য গ্রাহক';

  @override
  String get name => 'নাম';

  @override
  String get company => 'কোম্পানি';

  @override
  String get phone => 'ফোন';

  @override
  String get status => 'অবস্থা';

  @override
  String get save => 'সম্ভাব্য গ্রাহক সংরক্ষণ করুন';

  @override
  String get requiredField => 'এই ঘরটি পূরণ করা আবশ্যক';

  @override
  String get invalidPhone => '১০ সংখ্যার একটি বৈধ ভারতীয় মোবাইল নম্বর লিখুন';

  @override
  String get syncConflict =>
      'সার্ভারে এই সম্ভাব্য গ্রাহকের তথ্য বদলেছে। আপনার স্থানীয় পরিবর্তনটি বিরোধের তালিকায় সংরক্ষিত হয়েছে।';

  @override
  String get logout => 'সাইন আউট করুন';

  @override
  String get retrySync => 'সিঙ্ক আবার চেষ্টা করুন';

  @override
  String get statusNew => 'নতুন';

  @override
  String get statusContacted => 'যোগাযোগ করা হয়েছে';

  @override
  String get statusQualified => 'যোগ্য';

  @override
  String get statusWon => 'জয়ী';

  @override
  String get statusLost => 'পরাজিত';

  @override
  String get loadMore => 'আরও লোড করুন';

  @override
  String get demoAccountHint => 'ডেমো অ্যাকাউন্ট · পাসওয়ার্ড Pass@123';

  @override
  String get loginError =>
      'সাইন ইন ব্যর্থ হয়েছে। তথ্য যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get sessionExpired =>
      'আপনার সেশনের মেয়াদ শেষ হয়েছে। অনুগ্রহ করে আবার সাইন ইন করুন।';

  @override
  String get loginSuccess => 'সফলভাবে সাইন ইন হয়েছে।';

  @override
  String get confirmLogoutTitle => 'সাইন আউট করবেন?';

  @override
  String get confirmLogoutMessage =>
      'সম্ভাব্য গ্রাহকদের দেখতে আপনাকে আবার সাইন ইন করতে হবে।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get confirmLogout => 'সাইন আউট করুন';

  @override
  String get managerOnlyStatus =>
      'শুধু ম্যানেজাররাই সম্ভাব্য গ্রাহককে জয়ী বা পরাজিত হিসেবে চিহ্নিত করতে পারেন।';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get addProfilePhoto => 'প্রোফাইল ছবি যোগ করুন';

  @override
  String get removePhoto => 'ছবি সরান';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get phoneNumber => 'ফোন নম্বর';

  @override
  String get addPhoneNumber => 'ফোন নম্বর যোগ করুন';

  @override
  String get memberSince => 'সদস্য হয়েছেন';

  @override
  String get notProvided => 'দেওয়া হয়নি';

  @override
  String get preferences => 'পছন্দসমূহ';

  @override
  String get darkMode => 'ডার্ক মোড';

  @override
  String get darkAppearance => 'ডার্ক থিম ব্যবহার করুন';

  @override
  String get lightAppearance => 'লাইট থিম ব্যবহার করুন';

  @override
  String get notifications => 'বিজ্ঞপ্তি';

  @override
  String get notificationsSubtitle => 'আপনার কাজের আপডেট পান';

  @override
  String get biometricSignIn => 'বায়োমেট্রিক সাইন ইন';

  @override
  String get biometricSubtitle =>
      'সাইন ইন করতে ডিভাইসের বায়োমেট্রিক ব্যবহার করুন';

  @override
  String get language => 'ভাষা';

  @override
  String get chooseLanguage => 'অ্যাপের ভাষা বেছে নিন।';

  @override
  String get about => 'অ্যাপ সম্পর্কে';

  @override
  String get deviceAndApp => 'ডিভাইস ও অ্যাপ';

  @override
  String get deviceInfoLoading => 'ডিভাইসের তথ্য লোড হচ্ছে…';

  @override
  String get deviceInfoUnavailable => 'ডিভাইসের তথ্য পাওয়া যায়নি';

  @override
  String get accountType => 'অ্যাকাউন্টের ধরন';

  @override
  String get manager => 'ম্যানেজার';

  @override
  String get salesRepresentative => 'বিক্রয় প্রতিনিধি';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get privacyPlaceholder =>
      'এটি গোপনীয়তা নীতির একটি নমুনা পৃষ্ঠা। আপনার তথ্য কীভাবে সংগ্রহ, ব্যবহার ও সুরক্ষিত করা হয়, তার বিবরণ এখানে থাকবে।';

  @override
  String get termsOfService => 'পরিষেবার শর্তাবলি';

  @override
  String get termsPlaceholder =>
      'এটি পরিষেবার শর্তাবলির একটি নমুনা পৃষ্ঠা। অ্যাপ ব্যবহারের নিয়ম ও শর্ত এখানে থাকবে।';
}
