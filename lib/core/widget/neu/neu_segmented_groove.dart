import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_segments.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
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
    this.activeLabelBuilder,
    this.height = 36,
  });

  final List<T> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T item) labelBuilder;

  /// Longer label for the selected item. When set, the selected segment widens
  /// to fit it and the other segments share the remaining width.
  final String Function(T item)? activeLabelBuilder;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (context.isFrost) return _frost(context);
    return _groove(
      context,
      SizedBox(
        height: height - AppSpacing.sm,
        child: activeLabelBuilder == null
            ? Row(
                children: [
                  for (final item in items)
                    Expanded(child: _segment(context, item)),
                ],
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final total = constraints.maxWidth;
                  final active = _activeWidth(context, total);
                  final idle = (total - active) / (items.length - 1);
                  return Row(
                    children: [
                      for (final item in items)
                        AnimatedContainer(
                          key: ValueKey(item),
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          width: item == selected ? active : idle,
                          child: _segment(context, item),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  /// SSI: hàng tab gạch chân. Các kiểu khác: rãnh lõm.
  Widget _groove(BuildContext context, Widget child) => context.isSsi
      ? DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.palette.outline)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: child,
          ),
        )
      : NeuInset(
          depth: 3,
          radius: AppRadius.pill,
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: child,
        );

  Widget _frost(BuildContext context) {
    final index = items.indexOf(selected);
    if (activeLabelBuilder == null) {
      return FrostSegments(
        start: index < 0 ? 0 : index / items.length,
        end: index < 0 ? 0 : (index + 1) / items.length,
        height: height,
        child: Row(
          children: [
            for (final item in items) Expanded(child: _segment(context, item)),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = constraints.maxWidth;
        final active = _activeWidth(context, total);
        final idle = (total - active) / (items.length - 1);
        return FrostSegments(
          start: idle * index / total,
          end: (idle * index + active) / total,
          height: height,
          child: Row(
            children: [
              for (final item in items)
                AnimatedContainer(
                  key: ValueKey(item),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: item == selected ? active : idle,
                  child: _segment(context, item),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Width the selected label needs, never narrower than an equal share and
  /// never so wide that the other segments become unreadable.
  double _activeWidth(BuildContext context, double total) {
    final painter = TextPainter(
      text: TextSpan(
        text: activeLabelBuilder!(selected),
        style: DefaultTextStyle.of(context).style.merge(_activeStyle(context)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final needed = painter.width.ceilToDouble() + AppSpacing.lg * 2;
    painter.dispose();
    return needed.clamp(total / items.length, total * 0.65);
  }

  TextStyle _activeStyle(BuildContext context) => AppTextStyles.label.copyWith(
    color: context.isFrost ? context.palette.onAccent : context.palette.accent,
    fontWeight: FontWeight.w700,
  );

  Widget _segment(BuildContext context, T item) {
    final isActive = item == selected;
    final text = Text(
      isActive
          ? (activeLabelBuilder ?? labelBuilder)(item)
          : labelBuilder(item),
      style: isActive
          ? _activeStyle(context)
          : AppTextStyles.label.copyWith(
              color: context.isFrost
                  ? context.palette.textPrimary
                  : context.palette.textSecondary,
              fontWeight: FontWeight.w500,
            ),
      maxLines: 1,
    );
    // Nhãn dài hơn ô thì thu nhỏ chữ, không cắt bớt.
    final label = FittedBox(fit: BoxFit.scaleDown, child: text);

    if (context.isFrost) {
      return Semantics(
        button: true,
        selected: isActive,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Center(child: FrostTextShadow(child: label)),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(item),
      child: isActive && context.isSsi
          ? Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: context.palette.accentFill,
                    width: 2,
                  ),
                ),
              ),
              child: label,
            )
          : isActive
          ? NeuBox(
              depth: 2,
              radius: AppRadius.pill,
              height: height - AppSpacing.sm,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: label,
            )
          : Center(child: label),
    );
  }
}
