import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class NeuSegmentedGroove<T> extends StatelessWidget {
  const NeuSegmentedGroove({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    required this.labelBuilder,
    this.height = 36,
  });

  final List<T> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T item) labelBuilder;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return NeuInset(
      depth: 3,
      radius: AppRadius.pill,
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: SizedBox(
        height: height - AppSpacing.sm,
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(item),
                  child: item == selected
                      ? NeuBox(
                          depth: 2,
                          radius: AppRadius.pill,
                          height: height - AppSpacing.sm,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: Text(
                            labelBuilder(item),
                            style: AppTextStyles.label.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      : Center(
                          child: Text(
                            labelBuilder(item),
                            style: AppTextStyles.label.copyWith(
                              color: palette.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
