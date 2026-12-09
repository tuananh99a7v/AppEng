import '../../../../core/utils/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<Result<User>> login({required String username, required String password});

  /// Lấy user hiện tại từ token đã lưu. Trả về [Err] nếu chưa đăng nhập.
  Future<Result<User>> getCurrentUser();

  Future<Result<void>> logout();
}
