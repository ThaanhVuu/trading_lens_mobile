import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';
import 'app_style.dart';
import 'market_colors.dart';

/// Truy cập nhanh token từ `BuildContext`. Bản sáng/tối theo giao diện hiện tại của
/// `CupertinoApp` (mặc định là cài đặt hệ thống).
extension AppThemeContext on BuildContext {
  bool get _isDark => CupertinoTheme.brightnessOf(this) == Brightness.dark;

  /// Màu nền và chữ: `context.palette.surface`.
  AppPalette get palette =>
      AppPalette.of(AppStyleScope.of(this), CupertinoTheme.brightnessOf(this));

  /// Đang dùng kiểu kính (liquid glass) thay cho neumorphism.
  bool get isGlass => AppStyleScope.of(this) == AppStyle.glass;

  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Màu thị trường: `context.market.up`.
  MarketColors get market => !_isDark
      ? MarketColors.light
      : isGlass
      ? MarketColors.glassDark
      : MarketColors.dark;
}
