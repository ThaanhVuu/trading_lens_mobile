import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

typedef QuickAction = ({IconData icon, String label, VoidCallback onTap});

/// Một hàng nút nhỏ chia đều: biểu tượng ở trên, nhãn ở dưới.
class QuickActions extends StatelessWidget {
  const QuickActions(this.actions, {super.key});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, action) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            Expanded(
              child: NeuPressable(
                depth: 4,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.md,
                ),
                onPressed: action.onTap,
                child: Column(
                  children: [
                    Icon(action.icon, size: 22, color: palette.accent),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      action.label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
