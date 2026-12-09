import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

enum Flavor { dev, staging, prod }

/// Cấu hình theo môi trường. Được khởi tạo một lần trong `main_<flavor>.dart`.
///
/// Địa chỉ API ghi đè được bằng `--dart-define=API_BASE_URL=...`, ví dụ khi chạy trên
/// điện thoại thật: `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5190`
/// (backend cần lắng nghe trên 0.0.0.0 thay vì localhost).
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

  bool get isDev => flavor == Flavor.dev;

  static late final Env current;

  static const _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static final dev = Env(
    flavor: Flavor.dev,
    appName: 'App Core [DEV]',
    baseUrl: _baseUrlOverride.isNotEmpty ? _baseUrlOverride : _localApi(),
    enableLog: true,
  );

  /// Staging/prod bắt buộc truyền `--dart-define=API_BASE_URL=...` khi build.
  static const staging = Env(
    flavor: Flavor.staging,
    appName: 'App Core [STG]',
    baseUrl: _baseUrlOverride,
    enableLog: true,
  );

  static const prod = Env(flavor: Flavor.prod, appName: 'App Core', baseUrl: _baseUrlOverride);

  /// Backend AppEngApi chạy trên máy dev (`dotnet run`, cổng 5190).
  /// Android emulator truy cập máy host qua 10.0.2.2; iOS simulator dùng thẳng localhost.
  static String _localApi() =>
      !kIsWeb && Platform.isAndroid ? 'http://10.0.2.2:5190' : 'http://localhost:5190';
}
