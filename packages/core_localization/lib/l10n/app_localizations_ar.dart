// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'TYRIOS Field Sales Lite';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get login => 'متابعة';

  @override
  String get leadsTitle => 'العملاء المحتملون';

  @override
  String get searchLeads => 'البحث بالاسم';

  @override
  String get offline => 'غير متصل · يتم عرض العملاء المحتملين المحفوظين';

  @override
  String get noLeads => 'لم يتم العثور على عملاء محتملين';

  @override
  String get loadError => 'تعذر تحميل العملاء المحتملين. اسحب لإعادة المحاولة.';

  @override
  String get newLead => 'عميل محتمل جديد';

  @override
  String get name => 'الاسم';

  @override
  String get company => 'الشركة';

  @override
  String get phone => 'الهاتف';

  @override
  String get status => 'الحالة';

  @override
  String get save => 'حفظ العميل المحتمل';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get invalidPhone =>
      'أدخل رقم هاتف محمول هنديًا صالحًا مكوّنًا من 10 أرقام';

  @override
  String get syncConflict =>
      'تم تغيير هذا العميل المحتمل على الخادم. تم حفظ تعديلك المحلي في قائمة انتظار التعارض.';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get retrySync => 'إعادة محاولة المزامنة';

  @override
  String get statusNew => 'جديد';

  @override
  String get statusContacted => 'تم التواصل';

  @override
  String get statusQualified => 'مؤهل';

  @override
  String get statusWon => 'تم الفوز';

  @override
  String get statusLost => 'خاسر';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get demoAccountHint => 'حسابات تجريبية · كلمة المرور Pass@123';

  @override
  String get loginError => 'فشل تسجيل الدخول. تحقق من بياناتك وحاول مرة أخرى.';

  @override
  String get sessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح.';

  @override
  String get confirmLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get confirmLogoutMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى للوصول إلى عملائك المحتملين.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirmLogout => 'تسجيل الخروج';

  @override
  String get managerOnlyStatus =>
      'يمكن للمديرين فقط تحديد حالة العميل المحتمل بأنه فاز أو خسر.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get addProfilePhoto => 'إضافة صورة للملف الشخصي';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get yourName => 'اسمك';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get addPhoneNumber => 'إضافة رقم الهاتف';

  @override
  String get memberSince => 'عضو منذ';

  @override
  String get notProvided => 'غير متوفر';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get darkAppearance => 'استخدام المظهر الداكن';

  @override
  String get lightAppearance => 'استخدام المظهر الفاتح';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsSubtitle => 'تلقي تحديثات حول عملك';

  @override
  String get biometricSignIn => 'تسجيل الدخول بالبصمة';

  @override
  String get biometricSubtitle => 'استخدم بيانات جهازك الحيوية لتسجيل الدخول';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختر لغة التطبيق.';

  @override
  String get about => 'حول التطبيق';

  @override
  String get deviceAndApp => 'الجهاز والتطبيق';

  @override
  String get deviceInfoLoading => 'جارٍ تحميل تفاصيل الجهاز…';

  @override
  String get deviceInfoUnavailable => 'معلومات الجهاز غير متاحة';

  @override
  String get accountType => 'نوع الحساب';

  @override
  String get manager => 'مدير';

  @override
  String get salesRepresentative => 'مندوب مبيعات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPlaceholder =>
      'هذه صفحة نموذجية لسياسة الخصوصية. ستُعرض هنا تفاصيل جمع معلوماتك واستخدامها وحمايتها.';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get termsPlaceholder =>
      'هذه صفحة نموذجية لشروط الخدمة. ستُعرض هنا شروط وأحكام استخدام التطبيق.';
}
