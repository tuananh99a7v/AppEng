import 'package:app_core/features/auth/data/models/user_model.dart';
import 'package:app_core/features/auth/domain/entities/permissions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses /api/Auth/me response', () {
    final user = UserModel.fromJson({
      'id': '0b6a0c1e-1111-2222-3333-444455556666',
      'email': 'learner@test.local',
      'userName': 'learner@test.local',
      'roles': ['Learner'],
      'permissions': ['Vocabulary.View', 'Lessons.View'],
      'isAdministrator': false,
    }).toEntity();

    expect(user.id, '0b6a0c1e-1111-2222-3333-444455556666');
    expect(user.roles, ['Learner']);
    expect(user.can(Permissions.vocabularyView), isTrue);
    expect(user.can(Permissions.vocabularyCreate), isFalse);
  });

  test('administrator can do everything', () {
    final admin = UserModel.fromJson({
      'id': 'a',
      'email': 'administrator@localhost',
      'userName': 'administrator@localhost',
      'roles': ['Administrator'],
      'permissions': <String>[],
      'isAdministrator': true,
    }).toEntity();

    expect(admin.can(Permissions.rolesDelete), isTrue);
    expect(admin.can('Anything.Else'), isTrue);
  });

  test('parses token response', () {
    final tokens = AuthTokensModel.fromJson({
      'accessToken': 'a',
      'accessTokenExpiresAt': '2026-12-09T15:00:00+00:00',
      'refreshToken': 'r',
      'refreshTokenExpiresAt': '2027-01-08T15:00:00+00:00',
      'tokenType': 'Bearer',
    });

    expect(tokens.accessToken, 'a');
    expect(tokens.refreshToken, 'r');
  });
}
