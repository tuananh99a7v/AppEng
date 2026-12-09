import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_guard.dart';
import '../../../../core/storage/token_storage.dart';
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
  Future<Result<User>> login({required String username, required String password}) {
    return guard(() async {
      final response = await _remote.login(username: username, password: password);
      await _tokenStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      return response.user.toEntity();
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
  Future<Result<void>> logout() => guard(_tokenStorage.clear);
}
