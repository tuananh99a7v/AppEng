import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../config/env.dart';
import '../network/dio_client.dart';
import '../network/session_events.dart';
import '../storage/local_storage.dart';
import '../storage/token_storage.dart';

final getIt = GetIt.instance;

/// Quy ước đăng ký:
/// - Singleton: hạ tầng (Dio, storage), repository, datasource, use case, bloc cấp app.
/// - Factory: bloc/cubit cấp màn hình (mỗi lần mở màn hình tạo instance mới).
Future<void> configureDependencies(Env env) async {
  await _registerCore(env);
  _registerAuth();
  _registerSettings();
}

Future<void> _registerCore(Env env) async {
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<Env>(env)
    ..registerSingleton<LocalStorage>(LocalStorage(prefs))
    ..registerLazySingleton<TokenStorage>(() => TokenStorage(const FlutterSecureStorage()))
    ..registerLazySingleton<SessionEvents>(SessionEvents.new)
    ..registerLazySingleton<Dio>(
      () => DioClient.create(env: getIt(), tokenStorage: getIt(), sessionEvents: getIt()),
    );
}

void _registerAuth() {
  getIt
    ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(getIt()))
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: getIt(), tokenStorage: getIt()),
    )
    ..registerLazySingleton(() => LoginUseCase(getIt()))
    ..registerLazySingleton(() => LogoutUseCase(getIt()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(getIt()))
    ..registerLazySingleton(
      () => AuthBloc(getCurrentUser: getIt(), logout: getIt(), sessionEvents: getIt()),
    )
    ..registerFactory(() => LoginCubit(getIt()));
}

void _registerSettings() {
  getIt.registerLazySingleton(() => SettingsCubit(getIt()));
}
