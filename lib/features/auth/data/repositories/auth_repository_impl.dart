import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_guard.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  }) : _remote = remoteDataSource,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokenStorage;

  @override
  Future<Result<User>> login({required String email, required String password}) async {
    final result = await guard(() async {
      final tokens = await _remote.login(email: email, password: password);
      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return (await _remote.getMe()).toEntity();
    });

    // Login trả 401 nghĩa là sai thông tin đăng nhập, không phải "phiên hết hạn".
    return switch (result) {
      Err(failure: UnauthorizedFailure()) => const Err(InvalidCredentialsFailure()),
      _ => result,
    };
  }

  @override
  Future<Result<User>> register({
    required String email,
    required String password,
    String? inviteCode,
  }) {
    return guard(() async {
      final tokens = await _remote.register(
        email: email,
        password: password,
        inviteCode: inviteCode,
      );
      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return (await _remote.getMe()).toEntity();
    });
  }

  @override
  Future<Result<User>> getCurrentUser() {
    return guard(() async {
      if (await _tokenStorage.accessToken == null) {
        throw const UnauthorizedException();
      }
      final user = await _remote.getMe();
      return user.toEntity();
    });
  }

  @override
  Future<Result<void>> logout() {
    return guard(() async {
      final refreshToken = await _tokenStorage.refreshToken;
      if (refreshToken != null) {
        try {
          await _remote.logout(refreshToken: refreshToken);
        } catch (e) {
          // Không chặn đăng xuất trên máy nếu server lỗi / mất mạng.
          AppLogger.d('Server logout failed: $e', tag: 'AUTH');
        }
      }
      await _tokenStorage.clear();
    });
  }
}
