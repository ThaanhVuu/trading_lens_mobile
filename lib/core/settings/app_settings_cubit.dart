import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference { dark, light, system }

class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.themePreference = AppThemePreference.dark,
    this.localeCode = 'vi',
    this.style = AppStyle.neumorphic,
  });

  final AppThemePreference themePreference;
  final String localeCode;
  final AppStyle style;

  Brightness? get brightness => switch (themePreference) {
    AppThemePreference.dark => Brightness.dark,
    AppThemePreference.light => Brightness.light,
    AppThemePreference.system => null,
  };

  Locale get locale => Locale(localeCode);

  AppSettingsState copyWith({
    AppThemePreference? themePreference,
    String? localeCode,
    AppStyle? style,
  }) {
    return AppSettingsState(
      themePreference: themePreference ?? this.themePreference,
      localeCode: localeCode ?? this.localeCode,
      style: style ?? this.style,
    );
  }

  @override
  List<Object?> get props => [themePreference, localeCode, style];
}

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._prefs)
    : super(
        AppSettingsState(
          themePreference: _parseTheme(_prefs.getString(_themeKey)),
          localeCode: _prefs.getString(_localeKey) ?? 'vi',
          style: _prefs.getString(_styleKey) == AppStyle.glass.name
              ? AppStyle.glass
              : AppStyle.neumorphic,
        ),
      );

  static const _themeKey = 'app_theme_mode';
  static const _styleKey = 'app_style';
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

  Future<void> setStyle(AppStyle style) async {
    emit(state.copyWith(style: style));
    await _prefs.setString(_styleKey, style.name);
  }

  Future<void> setLocale(String code) async {
    final normalized = code == 'en' ? 'en' : 'vi';
    emit(state.copyWith(localeCode: normalized));
    await _prefs.setString(_localeKey, normalized);
  }
}
