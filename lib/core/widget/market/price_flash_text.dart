import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class PriceFlashText extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final color = MarketFormat.colorFor(context.market, direction);
    return FlashBox(
      value: price,
      volume: volume,
      direction: direction,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Text(
          isIndex
              ? MarketFormat.indexValue(price)
              : MarketFormat.price(price, withUnit: withUnit),
          style: (style ?? AppTextStyles.bodyNumber).copyWith(color: color),
          maxLines: 1,
        ),
      ),
    );
  }
}

/// Nền nháy một lần mỗi khi [value] (hoặc [volume]) đổi trong phiên.
class FlashBox extends StatefulWidget {
  const FlashBox({
    super.key,
    required this.value,
    required this.direction,
    required this.child,
    this.volume,
  });

  final double? value;
  final num? volume;
  final PriceDirection direction;
  final Widget child;

  @override
  State<FlashBox> createState() => _FlashBoxState();
}

class _FlashBoxState extends State<FlashBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Color? _flashColor;

  @override
  void didUpdateWidget(covariant FlashBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value, previous = oldWidget.value;
    if (value == null || previous == null) return;
    // Ngoài phiên, số đổi chỉ là do tải lại dữ liệu, không phải lệnh khớp.
    if (getIt.isRegistered<MarketWsHub>() &&
        !getIt<MarketWsHub>().isMarketOpen) {
      return;
    }
    final delta = value - previous;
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final alpha =
            (1.0 - Curves.easeInCubic.transform(_controller.value)) * 0.55;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _flashColor?.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(4),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
