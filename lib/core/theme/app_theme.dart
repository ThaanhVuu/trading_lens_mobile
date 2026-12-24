import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Ghép token thành `CupertinoThemeData` (DESIGN.md mục 11).
abstract final class AppTheme {
  static CupertinoDynamicColor _color(Color light, Color dark) =>
      CupertinoDynamicColor.withBrightness(color: light, darkColor: dark);

  static CupertinoThemeData theme({Brightness? brightness}) {
    const l = AppPalette.light;
    const d = AppPalette.dark;
    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: _color(l.accent, d.accent),
      primaryContrastingColor: _color(l.onAccent, d.onAccent),
      scaffoldBackgroundColor: _color(l.background, d.background),
      barBackgroundColor: _color(l.surface, d.surface),
      textTheme: AppTextStyles.textTheme(),
    );
  }
}
