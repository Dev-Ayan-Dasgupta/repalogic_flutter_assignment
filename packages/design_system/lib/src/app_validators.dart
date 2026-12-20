abstract final class AppValidators {
  static bool isIndianMobile(String value) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim());
}
