import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Khung thanh tab của hai kiểu phẳng: dính mép dưới, rộng hết màn hình, nền đặc.
class FlatTabBar extends StatelessWidget {
  const FlatTabBar({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.outline)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
          height: _height,
          child: Stack(
            children: [
              // SSI: vạch màu nhấn trên mục đang chọn.
              if (context.isSsi)
                AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment: Alignment(
                    -1 + 2 * currentIndex / (children.length - 1),
                    -1,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / children.length,
                    child: Center(
                      heightFactor: 1,
                      child: Container(
                        width: 32,
                        height: 2,
                        color: palette.accentFill,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final child in children) Expanded(child: child),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
