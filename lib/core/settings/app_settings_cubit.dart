import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference { dark, light, system }

class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.themePreference = AppThemePreference.dark,
    this.localeCode = 'vi',
  });

  final AppThemePreference themePreference;
  final String localeCode;

  Brightness? get brightness => switch (themePreference) {
    AppThemePreference.dark => Brightness.dark,
    AppThemePreference.light => Brightness.light,
    AppThemePreference.system => null,
  };

  Locale get locale => Locale(localeCode);

  AppSettingsState copyWith({
    AppThemePreference? themePreference,
    String? localeCode,
  }) {
    return AppSettingsState(
      themePreference: themePreference ?? this.themePreference,
      localeCode: localeCode ?? this.localeCode,
    );
  }

  @override
  List<Object?> get props => [themePreference, localeCode];
}

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._prefs)
    : super(
        AppSettingsState(
          themePreference: _parseTheme(_prefs.getString(_themeKey)),
          localeCode: _prefs.getString(_localeKey) ?? 'vi',
        ),
      );

  static const _themeKey = 'app_theme_mode';
  static const _localeKey = 'app_locale_code';

  final SharedPreferences _prefs;

  static AppThemePreference _parseTheme(String? raw) {
    return switch (raw) {
      'light' => AppThemePreference.light,
      'system' => AppThemePreference.system,
      _ => AppThemePreference.dark,
    };
  }

  Future<void> setTheme(AppThemePreference preference) async {
    emit(state.copyWith(themePreference: preference));
    await _prefs.setString(_themeKey, preference.name);
  }

  Future<void> setLocale(String code) async {
    final normalized = code == 'en' ? 'en' : 'vi';
    emit(state.copyWith(localeCode: normalized));
    await _prefs.setString(_localeKey, normalized);
  }
}
