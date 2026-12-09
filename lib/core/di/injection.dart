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
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/practice/data/practice_repository_impl.dart';
import '../../features/practice/domain/practice.dart';
import '../../features/practice/presentation/cubit/grammar_cubit.dart';
import '../../features/practice/presentation/cubit/lookup_cubit.dart';
import '../../features/practice/presentation/cubit/practice_session_cubit.dart';
import '../../features/review/data/review_repository_impl.dart';
import '../../features/review/domain/entities/review.dart';
import '../../features/review/domain/repositories/review_repository.dart';
import '../../features/review/presentation/cubit/review_session_cubit.dart';
import '../../features/settings/data/learning_settings_repository_impl.dart';
import '../../features/settings/domain/learning_settings.dart';
import '../../features/settings/presentation/cubit/learning_settings_cubit.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/stats/data/stats_repository_impl.dart';
import '../../features/stats/domain/stats.dart';
import '../../features/stats/presentation/cubit/stats_cubit.dart';
import '../../features/words/data/datasources/words_remote_data_source.dart';
import '../../features/words/data/repositories/words_repository_impl.dart';
import '../../features/words/domain/repositories/words_repository.dart';
import '../../features/words/presentation/cubit/word_form_cubit.dart';
import '../../features/words/presentation/cubit/words_list_cubit.dart';
import '../config/env.dart';
import '../network/dio_client.dart';
import '../network/session_events.dart';
import '../storage/local_storage.dart';
import '../storage/token_storage.dart';
import '../tts/tts_service.dart';

final getIt = GetIt.instance;

/// Quy ước đăng ký:
/// - Singleton: hạ tầng (Dio, storage), repository, datasource, use case, bloc cấp app.
/// - Factory: bloc/cubit cấp màn hình (mỗi lần mở màn hình tạo instance mới).
Future<void> configureDependencies(Env env) async {
  await _registerCore(env);
  _registerAuth();
  _registerSettings();
  _registerVocabulary();
}

Future<void> _registerCore(Env env) async {
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<Env>(env)
    ..registerSingleton<LocalStorage>(LocalStorage(prefs))
    ..registerLazySingleton<TokenStorage>(() => TokenStorage(const FlutterSecureStorage()))
    ..registerLazySingleton<SessionEvents>(SessionEvents.new)
    ..registerLazySingleton<TtsService>(TtsService.new)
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
    ..registerLazySingleton(() => RegisterUseCase(getIt()))
    ..registerLazySingleton(() => LogoutUseCase(getIt()))
    ..registerLazySingleton(() => GetCurrentUserUseCase(getIt()))
    ..registerLazySingleton(
      () => AuthBloc(getCurrentUser: getIt(), logout: getIt(), sessionEvents: getIt()),
    )
    ..registerFactory(() => LoginCubit(getIt()))
    ..registerFactory(() => RegisterCubit(getIt()));
}

void _registerSettings() {
  getIt
    ..registerLazySingleton(() => SettingsCubit(getIt()))
    ..registerLazySingleton<LearningSettingsRepository>(
      () => LearningSettingsRepositoryImpl(getIt()),
    )
    ..registerFactory(() => LearningSettingsCubit(getIt()));
}

void _registerVocabulary() {
  getIt
    ..registerLazySingleton(() => WordsRemoteDataSource(getIt()))
    ..registerLazySingleton<WordsRepository>(() => WordsRepositoryImpl(getIt()))
    ..registerFactory(() => WordsListCubit(getIt()))
    ..registerFactory(() => WordFormCubit(getIt()))
    ..registerLazySingleton(() => ReviewRemoteDataSource(getIt()))
    ..registerLazySingleton<ReviewRepository>(() => ReviewRepositoryImpl(getIt()))
    ..registerFactoryParam<ReviewSessionCubit, ReviewMode, void>(
      (mode, _) => ReviewSessionCubit(getIt(), mode: mode),
    )
    ..registerLazySingleton<StatsRepository>(() => StatsRepositoryImpl(getIt()))
    ..registerFactory(() => StatsCubit(getIt()))
    ..registerLazySingleton<PracticeRepository>(() => PracticeRepositoryImpl(getIt()))
    ..registerFactory(() => LookupCubit(getIt()))
    ..registerFactory(() => GrammarCubit(getIt()))
    ..registerFactoryParam<PracticeSessionCubit, PracticeType, void>(
      (type, _) => PracticeSessionCubit(getIt(), type: type),
    );
}
