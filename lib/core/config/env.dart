enum Flavor { dev, staging, prod }

/// Cấu hình theo môi trường. Được khởi tạo một lần trong `main_<flavor>.dart`.
class Env {
  const Env({
    required this.flavor,
    required this.appName,
    required this.baseUrl,
    this.enableLog = false,
  });

  final Flavor flavor;
  final String appName;
  final String baseUrl;
  final bool enableLog;

  bool get isProd => flavor == Flavor.prod;

  static late final Env current;

  static const dev = Env(
    flavor: Flavor.dev,
    appName: 'App Core [DEV]',
    baseUrl: 'https://dummyjson.com',
    enableLog: true,
  );

  static const staging = Env(
    flavor: Flavor.staging,
    appName: 'App Core [STG]',
    baseUrl: 'https://dummyjson.com',
    enableLog: true,
  );

  static const prod = Env(
    flavor: Flavor.prod,
    appName: 'App Core',
    baseUrl: 'https://dummyjson.com',
  );
}
