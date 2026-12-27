import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';
import 'app_style.dart';
import 'app_text_styles.dart';

/// Ghép token thành `CupertinoThemeData` (DESIGN.md mục 11).
abstract final class AppTheme {
  static CupertinoDynamicColor _color(Color light, Color dark) =>
      CupertinoDynamicColor.withBrightness(color: light, darkColor: dark);

  static CupertinoThemeData theme({
    Brightness? brightness,
    AppStyle style = AppStyle.neumorphic,
  }) {
    final l = AppPalette.of(style, Brightness.light);
    final d = AppPalette.of(style, Brightness.dark);
    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: _color(l.accent, d.accent),
      primaryContrastingColor: _color(l.onAccent, d.onAccent),
      scaffoldBackgroundColor: _color(l.background, d.background),
      barBackgroundColor: _color(l.surface, d.surface),
      textTheme: AppTextStyles.textTheme(light: l, dark: d),
    );
  }
}
