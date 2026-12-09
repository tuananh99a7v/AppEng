import 'dart:async';

/// Kênh phát sự kiện phiên đăng nhập hết hạn từ tầng network
/// (khi refresh token thất bại) lên AuthBloc.
class SessionEvents {
  final _expiredController = StreamController<void>.broadcast();

  Stream<void> get onExpired => _expiredController.stream;

  void notifyExpired() => _expiredController.add(null);

  Future<void> dispose() => _expiredController.close();
}
