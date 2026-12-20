enum AppFlavor { dev, prod }

class AppConfig {
  const AppConfig._({
    required this.flavor,
    required this.appName,
    required this.applicationId,
    required this.apiBaseUrl,
  });
  final AppFlavor flavor;
  final String appName;
  final String applicationId;
  final String apiBaseUrl;

  static const dev = AppConfig._(
    flavor: AppFlavor.dev,
    appName: 'TYRIOS Sales Dev',
    applicationId: 'com.repalogic.tyrios.sales.dev',
    apiBaseUrl: 'https://dev.mock.tyrios.test',
  );
  static const prod = AppConfig._(
    flavor: AppFlavor.prod,
    appName: 'TYRIOS Field Sales',
    applicationId: 'com.repalogic.tyrios.sales',
    apiBaseUrl: 'https://mock.tyrios.test',
  );

  static const current =
      String.fromEnvironment('APP_FLAVOR', defaultValue: 'dev') == 'prod'
      ? prod
      : dev;
}
