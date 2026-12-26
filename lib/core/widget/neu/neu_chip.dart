import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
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
    final fg = selected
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

    // Ôm vừa chữ, không giãn hết dòng khi nằm trong Wrap.
    return IntrinsicWidth(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Center(
            child: selected
                ? NeuInset(
                    height: height,
                    depth: 3,
                    radius: AppRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: content,
                  )
                : NeuBox(
                    height: height,
                    depth: 3,
                    radius: AppRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: content,
                  ),
          ),
        ),
      ),
    );
  }
}
