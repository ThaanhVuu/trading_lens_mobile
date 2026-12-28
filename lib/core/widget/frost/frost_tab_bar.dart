import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_panel.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Thanh tab của kiểu kính mờ: một viên thuốc kính trong, chỉ có chữ, ngăn nhau bằng vạch
/// mảnh. Vạch cạnh mục đang chọn chuyển màu nhấn.
class FrostTabBar extends StatelessWidget {
  const FrostTabBar({
    super.key,
    required this.labels,
    required this.currentIndex,
    required this.onTap,
  });

  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double _height = 58;
  static const double _edge = 8;
  static const double _separator = 2;

  TextStyle _style(BuildContext context, {required bool selected}) =>
      AppTextStyles.body.copyWith(
        color: context.palette.textPrimary,
        letterSpacing: -0.3,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        shadows: context.frost.textShadow,
      );

  @override
  Widget build(BuildContext context) {
    final material = context.frost;

    return FrostPanel(
      radius: _height / 2,
      fill: material.ground[1].withValues(alpha: 0.8),
      child: SizedBox(
        height: _height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _edge),
          child: LayoutBuilder(
            builder: (context, box) => _row(context, box.maxWidth),
          ),
        ),
      ),
    );
  }

  /// Mỗi mục rộng theo chữ của nó, phần còn lại chia đều, để khoảng cách giữa các chữ
  /// bằng nhau.
  Widget _row(BuildContext context, double width) {
    final widths = [
      for (final (i, label) in labels.indexed)
        _measure(context, label, _style(context, selected: i == currentIndex)),
    ];
    final free = width - _separator * (labels.length - 1);
    final text = widths.fold<double>(0, (sum, w) => sum + w);
    // Chữ quá dài thì cả hàng thu nhỏ cùng tỉ lệ.
    final fit = math.min(1.0, (free - labels.length * 8) / text);
    final pad = (free - text * fit) / labels.length;

    return Row(
      children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0)
            _Separator(active: i == currentIndex || i - 1 == currentIndex),
          SizedBox(
            width: widths[i] * fit + pad,
            child: Semantics(
              button: true,
              selected: i == currentIndex,
              label: label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: _style(context, selected: i == currentIndex),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  double _measure(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _Separator extends StatelessWidget {
  const _Separator({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: FrostTabBar._separator,
    child: Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: active ? 2 : 1,
        height: 15,
        color: active ? context.frost.ring : context.palette.outline,
      ),
    ),
  );
}
