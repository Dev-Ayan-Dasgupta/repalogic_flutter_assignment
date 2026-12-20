abstract final class ApiConstants {
  static const pageSize = 20;
  static const accessTokenLifetime = Duration(seconds: 60);
  static const mockFailureRate = .1;
  static const requestTimeout = Duration(seconds: 10);
  static const transientRequestRetries = 2;
}
