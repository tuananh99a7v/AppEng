import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/bloc/app_bloc_observer.dart';
import 'core/config/env.dart';
import 'core/di/injection.dart';
import 'core/utils/logger.dart';

/// Điểm khởi động chung cho mọi flavor (theo pattern của very_good_core).
Future<void> bootstrap(Env env) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (env.baseUrl.isEmpty) {
    throw StateError(
      'Chưa cấu hình API cho flavor ${env.flavor.name}: build với --dart-define=API_BASE_URL=https://...',
    );
  }
  Env.current = env;

  FlutterError.onError = (details) {
    AppLogger.e(details.exceptionAsString(), error: details.exception, stackTrace: details.stack);
    // TODO: gửi lên Crashlytics/Sentry.
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Uncaught error', error: error, stackTrace: stack);
    return true;
  };

  Bloc.observer = const AppBlocObserver();
  await configureDependencies(env);

  runApp(const App());
}
