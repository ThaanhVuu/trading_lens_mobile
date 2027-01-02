import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_colors.dart';
import 'app_style.dart';
import 'frost_tone.dart';
import 'market_colors.dart';

/// Truy cập nhanh token từ `BuildContext`. Bản sáng/tối theo giao diện hiện tại của
/// `CupertinoApp` (mặc định là cài đặt hệ thống).
extension AppThemeContext on BuildContext {
  bool get _isDark => CupertinoTheme.brightnessOf(this) == Brightness.dark;

  /// Màu nền và chữ: `context.palette.surface`.
  AppPalette get palette =>
      AppPalette.of(AppStyleScope.of(this), CupertinoTheme.brightnessOf(this));

  /// Đang dùng một trong hai kiểu kính trong (Liquid Glass 1 và 2).
  bool get isGlass => AppStyleScope.of(this) == AppStyle.glass || isLens;

  /// Đang dùng Liquid Glass 2: như [isGlass] nhưng mép kính bẻ cong nền.
  bool get isLens => AppStyleScope.of(this) == AppStyle.lens;

  /// Đang dùng kiểu kính mờ có gờ nổi.
  bool get isFrost => AppStyleScope.of(this) == AppStyle.frost;

  /// Đang dùng kiểu SSI.
  bool get isSsi => AppStyleScope.of(this) == AppStyle.ssi;

  /// Đang dùng một trong hai kiểu phẳng (TradingView, SSI).
  bool get isFlat => AppStyleScope.of(this) == AppStyle.tradingView || isSsi;

  /// Nền màn hình do app tự vẽ, còn màu `background` là trong suốt.
  bool get hasBackdrop => isGlass || isFrost;

  /// Màu chất liệu của kiểu kính mờ. Chỉ dùng khi [isFrost].
  FrostMaterial get frost =>
      FrostMaterial.of(CupertinoTheme.brightnessOf(this));

  /// Vạch chia phía trên một hàng. [inset] là lề ngang của hàng khi hàng chạy sát mép thẻ.
  Border rowDivider({double inset = 0}) => isFrost
      ? EngravedBorder(
          dark: frost.engraveDark,
          light: frost.engraveLight,
          inset: inset,
        )
      : Border(top: BorderSide(color: palette.outline));

  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Màu thị trường: `context.market.up`.
  MarketColors get market => switch (AppStyleScope.of(this)) {
    AppStyle.neumorphic => _isDark ? MarketColors.dark : MarketColors.light,
    AppStyle.glass ||
    AppStyle.lens => _isDark ? MarketColors.glassDark : MarketColors.light,
    AppStyle.frost =>
      _isDark ? MarketColors.frostDark : MarketColors.frostLight,
    AppStyle.tradingView =>
      _isDark ? MarketColors.tradingViewDark : MarketColors.tradingViewLight,
    AppStyle.ssi => _isDark ? MarketColors.ssiDark : MarketColors.light,
  };
}
