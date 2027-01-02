import 'package:byte_trading_mobile/core/widget/lens/lens_glass.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Thanh tiêu đề của app. Là `CupertinoNavigationBar`, riêng kiểu kính mờ thì cao hơn để
/// đủ chỗ cho các nút kính tròn.
class AppNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const AppNavigationBar({
    super.key,
    this.middle,
    this.trailing,
    this.backgroundColor,
    this.border = _defaultBorder,
  });

  final Widget? middle;

  /// Nút biểu tượng thì dùng [NavIconButton] để mọi kiểu giao diện đều vẽ đúng.
  final Widget? trailing;
  final Color? backgroundColor;
  final Border? border;

  /// Giống mặc định của `CupertinoNavigationBar`.
  static const _defaultBorder = Border(
    bottom: BorderSide(color: Color(0x4D000000), width: 0),
  );

  static const double _frostHeight = 60;

  CupertinoNavigationBar get _bar => CupertinoNavigationBar(
    middle: middle,
    trailing: trailing,
    backgroundColor: backgroundColor,
    border: border,
  );

  @override
  Size get preferredSize => _bar.preferredSize;

  @override
  bool shouldFullyObstruct(BuildContext context) =>
      _bar.shouldFullyObstruct(context);

  @override
  Widget build(BuildContext context) {
    if (context.isLens) {
      return CupertinoNavigationBar(
        leading: ModalRoute.of(context)?.canPop ?? false
            ? NavIconButton(
                icon: CupertinoIcons.back,
                color: context.palette.textPrimary,
                label: CupertinoLocalizations.of(context).backButtonLabel,
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
        middle: this.middle,
        trailing: trailing,
        backgroundColor: backgroundColor,
        border: border,
        // Không thì lúc chuyển màn nút bay trên lớp phủ, mất nền để bẻ cong.
        transitionBetweenRoutes: false,
        // Nền có mép rõ, thanh tiêu đề mà làm mờ thì lộ ra một vệt nhoè.
        enableBackgroundFilterBlur: false,
      );
    }
    if (context.isFlat) {
      return CupertinoNavigationBar(
        middle: this.middle,
        trailing: trailing,
        backgroundColor: backgroundColor,
        border: Border(bottom: BorderSide(color: context.palette.outline)),
      );
    }
    if (!context.isFrost) return _bar;

    final middle = this.middle;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: _frostHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: NavigationToolbar(
            leading: canPop
                ? Center(
                    widthFactor: 1,
                    child: NavIconButton(
                      icon: CupertinoIcons.back,
                      color: context.palette.textPrimary,
                      label: CupertinoLocalizations.of(context).backButtonLabel,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  )
                : null,
            middle: middle == null
                ? null
                : DefaultTextStyle(
                    style: CupertinoTheme.of(context)
                        .textTheme
                        .navTitleTextStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: FrostTextShadow(
                      child: Semantics(header: true, child: middle),
                    ),
                  ),
            trailing: trailing,
          ),
        ),
      ),
    );
  }
}

/// Nút biểu tượng trên thanh tiêu đề. Kiểu kính mờ là nút kính tròn.
class NavIconButton extends StatelessWidget {
  const NavIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.color,
    this.size = 20,
    this.padding = EdgeInsets.zero,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;

  /// Bỏ trống là màu nhấn.
  final Color? color;
  final double size;

  /// Chỉ dùng ở các kiểu không có nút tròn.
  final EdgeInsetsGeometry padding;

  /// Vừa trong thanh tiêu đề cao 44, vùng chạm vẫn đủ 44.
  static const double _lensSize = 36;

  @override
  Widget build(BuildContext context) {
    final image = Icon(
      icon,
      size: size,
      color: color ?? context.palette.accent,
      semanticLabel: label,
    );
    if (!context.isFrost) {
      return CupertinoButton(
        padding: padding,
        onPressed: onPressed,
        child: context.isLens
            ? LensGlass(
                radius: _lensSize / 2,
                lift: 0.06,
                depth: 3,
                child: SizedBox.square(
                  dimension: _lensSize,
                  child: Center(child: image),
                ),
              )
            : image,
      );
    }
    return NeuPressable(
      width: AppSizes.minTouch,
      height: AppSizes.minTouch,
      radius: AppRadius.pill,
      depth: 4,
      onPressed: onPressed,
      child: image,
    );
  }
}
