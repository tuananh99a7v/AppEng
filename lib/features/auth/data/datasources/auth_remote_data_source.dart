import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/interceptors/auth_interceptor.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthTokensModel> login({required String email, required String password});

  Future<AuthTokensModel> register({
    required String email,
    required String password,
    String? inviteCode,
  });

  Future<UserModel> getMe();

  /// Thu hồi phiên ứng với [refreshToken] ở server.
  Future<void> logout({required String refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthTokensModel> login({required String email, required String password}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
      options: Options(extra: {AuthInterceptor.skipAuthKey: true}),
    );
    return AuthTokensModel.fromJson(response.data!);
  }

  @override
  Future<AuthTokensModel> register({
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {'email': email, 'password': password, 'inviteCode': inviteCode},
      options: Options(extra: {AuthInterceptor.skipAuthKey: true}),
    );
    return AuthTokensModel.fromJson(response.data!);
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
    return UserModel.fromJson(response.data!);
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    await _dio.post<void>(ApiEndpoints.logout, data: {'refreshToken': refreshToken});
  }
}
