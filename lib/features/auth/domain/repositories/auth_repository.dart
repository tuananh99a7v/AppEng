import '../../../../core/utils/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  /// Đăng nhập rồi lấy thông tin user (role, permission).
  /// Sai email/mật khẩu ⇒ `InvalidCredentialsFailure`.
  Future<Result<User>> login({required String email, required String password});

  /// Đăng ký (role mặc định Learner) rồi đăng nhập luôn. Mã mời sai ⇒ `ServerFailure` 400 kèm thông báo.
  Future<Result<User>> register({
    required String email,
    required String password,
    String? inviteCode,
  });

  /// Lấy user hiện tại từ token đã lưu. Trả về [Err] nếu chưa đăng nhập.
  Future<Result<User>> getCurrentUser();

  /// Thu hồi phiên ở server (nếu được) rồi xoá token trên máy. Luôn thành công ở phía máy.
  Future<Result<void>> logout();
}
