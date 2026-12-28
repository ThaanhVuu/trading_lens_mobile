import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

enum StatusTone { success, warning, info, danger, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.tone});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (tone) {
      StatusTone.success => palette.statusSuccess,
      StatusTone.warning => palette.statusWarning,
      StatusTone.info => palette.statusInfo,
      StatusTone.danger => palette.danger,
      StatusTone.neutral => palette.textSecondary,
    };

    const padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: 2,
    );
    final text = Text(
      label,
      style: AppTextStyles.caption.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      maxLines: 1,
    );
    if (context.isFrost) {
      return FrostTag(color: color, padding: padding, child: text);
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: text,
    );
  }
}
