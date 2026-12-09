// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'App Core';

  @override
  String get login => 'Đăng nhập';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get email => 'Email';

  @override
  String get invalidEmail => 'Email không hợp lệ';

  @override
  String get password => 'Mật khẩu';

  @override
  String get fieldRequired => 'Không được để trống';

  @override
  String get home => 'Trang chủ';

  @override
  String get settings => 'Cài đặt';

  @override
  String get theme => 'Giao diện';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get retry => 'Thử lại';

  @override
  String get empty => 'Không có dữ liệu';

  @override
  String get errorNetwork => 'Không có kết nối mạng';

  @override
  String get errorUnknown => 'Đã có lỗi xảy ra';

  @override
  String get errorUnauthorized => 'Phiên đăng nhập hết hạn, vui lòng đăng nhập lại';

  @override
  String get errorInvalidCredentials => 'Sai email hoặc mật khẩu';

  @override
  String get errorForbidden => 'Bạn không có quyền thực hiện thao tác này';

  @override
  String hello(String name) {
    return 'Xin chào, $name';
  }
}
