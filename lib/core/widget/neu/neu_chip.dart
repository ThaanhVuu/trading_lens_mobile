import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/frost_tone.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class NeuChip extends StatelessWidget {
  const NeuChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor,
    this.height = 32,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? activeColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (context.isFrost) return _frost(context);
    // Liquid Glass 2 và hai kiểu phẳng: chip đang chọn tô màu nhấn. Chip có màu riêng giữ kiểu
    // lõm để màu chữ vẫn là màu của nó.
    final filled =
        (context.isLens || context.isFlat) && selected && activeColor == null;
    final fg = filled
        ? palette.onAccent
        : selected
        ? (activeColor ?? palette.accent)
        : palette.textSecondary;

    final content = Text(
      label,
      style: AppTextStyles.label.copyWith(
        color: fg,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      maxLines: 1,
    );

    return _tappable(
      selected && !filled
          ? NeuInset(
              height: height,
              depth: 3,
              radius: AppRadius.pill,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: content,
            )
          : NeuBox(
              height: height,
              color: filled ? palette.accent : null,
              depth: 3,
              radius: AppRadius.pill,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: content,
            ),
    );
  }

  /// Kính mờ: chip đang chọn nhuộm màu nhấn, hoặc pha [activeColor] nếu có màu riêng.
  Widget _frost(BuildContext context) {
    final palette = context.palette;
    final material = context.frost;
    final tint = selected ? activeColor : null;
    return _tappable(
      CustomPaint(
        painter: FrostPainter(
          radius: height / 2,
          lip: FrostMetrics.lip(3, height: height),
          tone: tint != null && tint != palette.accent
              ? FrostTone.tinted(tint, dark: material.dark)
              : selected
              ? material.primary
              : material.neutral,
        ),
        child: Container(
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label,
            maxLines: 1,
            style: AppTextStyles.label.copyWith(
              color: tint != null && tint != palette.accent
                  ? tint
                  : selected
                  ? palette.onAccent
                  : palette.textPrimary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  /// Ôm vừa chữ, không giãn hết dòng khi nằm trong Wrap.
  Widget _tappable(Widget child) => IntrinsicWidth(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Center(child: child),
      ),
    ),
  );
}
