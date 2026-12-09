import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/local_storage.dart';

class SettingsState extends Equatable {
  const SettingsState({this.themeMode = ThemeMode.system, this.locale = const Locale('vi')});

  final ThemeMode themeMode;
  final Locale locale;

  SettingsState copyWith({ThemeMode? themeMode, Locale? locale}) {
    return SettingsState(themeMode: themeMode ?? this.themeMode, locale: locale ?? this.locale);
  }

  @override
  List<Object?> get props => [themeMode, locale];
}

/// Feature đơn giản, chỉ đọc/ghi local nên không cần tầng domain/data riêng.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._storage) : super(_restore(_storage));

  final LocalStorage _storage;

  static SettingsState _restore(LocalStorage storage) {
    final themeName = storage.getString(LocalStorage.themeModeKey);
    final languageCode = storage.getString(LocalStorage.localeKey);
    return SettingsState(
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == themeName,
        orElse: () => ThemeMode.system,
      ),
      locale: Locale(languageCode ?? 'vi'),
    );
  }

  Future<void> changeTheme(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _storage.setString(LocalStorage.themeModeKey, mode.name);
  }

  Future<void> changeLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _storage.setString(LocalStorage.localeKey, locale.languageCode);
  }
}
