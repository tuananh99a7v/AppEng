import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../error/failures.dart';
import '../theme/app_theme.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: isError ? colors.error : null),
      );
  }
}

extension FailureX on Failure {
  /// Message hiển thị cho người dùng, đã đa ngôn ngữ.
  String localizedMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      NetworkFailure() => l10n.errorNetwork,
      UnauthorizedFailure() => l10n.errorUnauthorized,
      InvalidCredentialsFailure() => l10n.errorInvalidCredentials,
      ForbiddenFailure() => l10n.errorForbidden,
      ServerFailure(statusCode: 429) => l10n.errorTooManyRequests,
      ServerFailure(:final message) => message,
      CacheFailure() || UnknownFailure() => l10n.errorUnknown,
    };
  }
}
