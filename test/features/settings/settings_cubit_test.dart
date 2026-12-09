import 'package:app_core/core/storage/local_storage.dart';
import 'package:app_core/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<LocalStorage> storage([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return LocalStorage(await SharedPreferences.getInstance());
  }

  test('mặc định theo hệ thống khi chưa chọn', () async {
    final cubit = SettingsCubit(await storage());
    expect(cubit.state.themeMode, ThemeMode.system);
  });

  test('giá trị lưu không hợp lệ thì quay về hệ thống', () async {
    final cubit = SettingsCubit(await storage({LocalStorage.themeModeKey: 'purple'}));
    expect(cubit.state.themeMode, ThemeMode.system);
  });

  for (final mode in ThemeMode.values) {
    test('chọn ${mode.name} được lưu và khôi phục khi mở lại app', () async {
      final local = await storage();
      await SettingsCubit(local).changeTheme(mode);
      expect(SettingsCubit(local).state.themeMode, mode);
    });
  }
}
