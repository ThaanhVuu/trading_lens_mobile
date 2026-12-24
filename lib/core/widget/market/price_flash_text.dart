import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class PriceFlashText extends StatefulWidget {
  const PriceFlashText({
    super.key,
    required this.price,
    required this.direction,
    this.style,
    this.withUnit = false,
    this.isIndex = false,
    this.volume,
  });

  final double? price;
  final PriceDirection direction;
  final TextStyle? style;
  final bool withUnit;
  final bool isIndex;

  /// Khối lượng đổi mà giá giữ nguyên vẫn là một lần khớp, cũng nháy.
  final num? volume;

  @override
  State<PriceFlashText> createState() => _PriceFlashTextState();
}

class _PriceFlashTextState extends State<PriceFlashText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Color? _flashColor;

  @override
  void didUpdateWidget(covariant PriceFlashText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final price = widget.price, previous = oldWidget.price;
    if (price == null || previous == null) return;
    // Ngoài phiên, số đổi chỉ là do tải lại dữ liệu, không phải lệnh khớp.
    if (getIt.isRegistered<MarketWsHub>() &&
        !getIt<MarketWsHub>().isMarketOpen) {
      return;
    }
    final delta = price - previous;
    if (delta.abs() > 0.0001) {
      _flashColor = delta > 0 ? context.market.up : context.market.down;
    } else if (oldWidget.volume != null && oldWidget.volume != widget.volume) {
      _flashColor = MarketFormat.colorFor(context.market, widget.direction);
    } else {
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = MarketFormat.colorFor(context.market, widget.direction);
    final label = widget.isIndex
        ? MarketFormat.indexValue(widget.price)
        : MarketFormat.price(widget.price, withUnit: widget.withUnit);
    final baseStyle = widget.style ?? AppTextStyles.bodyNumber;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final alpha = _flashColor == null
            ? 0.0
            : (1.0 - Curves.easeInCubic.transform(_controller.value)) * 0.55;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: _flashColor?.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(4),
          ),
          child: child,
        );
      },
      child: Text(
        label,
        style: baseStyle.copyWith(color: textColor),
        maxLines: 1,
      ),
    );
  }
}
