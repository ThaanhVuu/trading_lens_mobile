import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_panel.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Thẻ của hộp thoại, tự vẽ theo kiểu giao diện đang chọn.
class DialogSurface extends StatelessWidget {
  const DialogSurface({super.key, required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = context.isFlat ? 12.0 : 28.0;
    final body = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: child,
    );
    if (context.isFrost) {
      return FrostPanel(
        radius: radius,
        fill: palette.surfaceElevated,
        child: body,
      );
    }
    return GlassBlur(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.isGlass ? palette.surfaceElevated : palette.surface,
          borderRadius: BorderRadius.circular(radius),
          border: context.isFlat ? Border.all(color: palette.outline) : null,
          boxShadow: [
            BoxShadow(
              color: palette.shadowDark.withValues(alpha: 0.6),
              offset: const Offset(0, 12),
              blurRadius: 32,
            ),
          ],
        ),
        child: body,
      ),
    );
  }
}
