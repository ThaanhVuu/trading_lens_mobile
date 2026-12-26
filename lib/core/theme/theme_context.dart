import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';
import 'market_colors.dart';

/// Truy cập nhanh token từ `BuildContext`. Bản sáng/tối theo giao diện hiện tại của
/// `CupertinoApp` (mặc định là cài đặt hệ thống).
extension AppThemeContext on BuildContext {
  bool get _isDark => CupertinoTheme.brightnessOf(this) == Brightness.dark;

  /// Màu nền và chữ: `context.palette.surface`.
  AppPalette get palette => _isDark ? AppPalette.dark : AppPalette.light;

  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Màu thị trường: `context.market.up`.
  MarketColors get market => _isDark ? MarketColors.dark : MarketColors.light;
}
