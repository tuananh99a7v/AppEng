/// Tên permission — phải khớp với `AppEng.Domain.Constants.Permissions` ở backend.
/// Dùng với `User.can(...)` / `PermissionGate` để ẩn/hiện chức năng.
abstract final class Permissions {
  static const usersView = 'Users.View';
  static const usersManageRoles = 'Users.ManageRoles';

  static const rolesView = 'Roles.View';
  static const rolesCreate = 'Roles.Create';
  static const rolesUpdate = 'Roles.Update';
  static const rolesDelete = 'Roles.Delete';

  static const vocabularyView = 'Vocabulary.View';
  static const vocabularyCreate = 'Vocabulary.Create';
  static const vocabularyUpdate = 'Vocabulary.Update';
  static const vocabularyDelete = 'Vocabulary.Delete';

  /// Tra từ điển, dịch, kiểm tra ngữ pháp, bài tập.
  static const languageUse = 'Language.Use';
}
