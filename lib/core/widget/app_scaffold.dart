import 'package:byte_trading_mobile/core/widget/lens/lens_ground.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Khung màn hình của app. Giống `CupertinoPageScaffold`, thêm nền riêng cho hai kiểu kính.
///
/// Mỗi màn tự vẽ nền (không vẽ chung một lớp dưới cùng), để lúc chuyển màn không nhìn
/// xuyên thấy màn trước.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.navigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    required this.child,
  });

  final ObstructingPreferredSizeWidget? navigationBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Màn không có thanh tiêu đề thì không ai đặt màu icon trạng thái, nó giữ màu
    // của màn trước.
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    if (!context.hasBackdrop) {
      return CupertinoPageScaffold(
        navigationBar: navigationBar,
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        child: child,
      );
    }

    final bar = navigationBar;
    final page = CupertinoPageScaffold(
      backgroundColor: context.palette.background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      // Thanh tiêu đề trong suốt thì Cupertino cho nội dung chui xuống dưới nó. Tự xếp
      // cột để bố cục giống hệt kiểu neumorphism.
      child: bar == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bar,
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: child,
                  ),
                ),
              ],
            ),
    );
    if (context.isLens) return LensGround(child: page);
    return context.isFrost
        ? FrostGround(child: page)
        : GlassBackground(child: page);
  }
}
