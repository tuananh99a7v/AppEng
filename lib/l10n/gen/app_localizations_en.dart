// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'App Core';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get password => 'Password';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get retry => 'Retry';

  @override
  String get empty => 'No data';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get errorUnauthorized => 'Session expired, please login again';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password';

  @override
  String get errorForbidden => 'You do not have permission to do this';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }
}
