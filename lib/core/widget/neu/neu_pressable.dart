import 'package:byte_trading_mobile/core/widget/flat/flat_surface.dart';
import 'package:byte_trading_mobile/core/widget/lens/lens_glass.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/inset_shadow_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Nút kiểu neumorphism (DESIGN.md mục 5.4): khối **nổi**, ấn vào thì **lõm** xuống và
/// thu nhỏ 2 %, thả tay thì nổi lại. Chuyển động 140 ms (mục 7).
///
/// [onPressed] là null thì nút bị vô hiệu: mờ 40 %, không nhận chạm.
///
/// ```dart
/// NeuPressable(
///   height: AppSizes.inputHeight,
///   radius: AppRadius.pill,
///   onPressed: isLoading ? null : cubit.submit,
///   child: Text('Đăng nhập'),
/// )
/// ```
class NeuPressable extends StatefulWidget {
  const NeuPressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.width,
    this.height,
    this.radius = AppRadius.md,
    this.depth = 5,
    this.padding,
    this.semanticLabel,
    this.fill,
    this.card = false,
  });

  final Widget child;

  /// Việc cần làm khi bấm. Null = vô hiệu.
  final VoidCallback? onPressed;

  final double? width;
  final double? height;
  final double radius;

  /// Độ nổi khi chưa ấn (thang ở DESIGN.md mục 4: 3 nút nhỏ, 5 nút thường).
  final double depth;

  final EdgeInsetsGeometry? padding;

  /// Nhãn cho trình đọc màn hình. Bắt buộc nên có khi [child] chỉ là biểu tượng
  /// (vd. nút ẩn/hiện mật khẩu), vì biểu tượng không có chữ để đọc.
  final String? semanticLabel;

  /// Nút chính của màn hình thì tô đặc màu này, chữ dùng `palette.onAccent`.
  /// Null là nút nổi cùng màu nền.
  final Color? fill;

  /// Cả thẻ nội dung bấm được chứ không phải nút: kiểu kính mờ vẽ bằng kính trong như
  /// các thẻ khác.
  final bool card;

  @override
  State<NeuPressable> createState() => _NeuPressableState();
}

class _NeuPressableState extends State<NeuPressable> {
  /// Ngón tay đang đặt trên nút hay không. Trạng thái thuần giao diện nên nằm ở đây,
  /// không nằm trong Cubit.
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    // Chỉ gọi setState khi thật sự đổi, tránh vẽ lại thừa.
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    // Tôn trọng cài đặt "giảm chuyển động" của hệ thống (DESIGN.md mục 7).
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        // Nhận chạm trên cả vùng nút, kể cả chỗ trống không có chữ.
        behavior: HitTestBehavior.opaque,
        // Vô hiệu thì không gắn hàm nào: nút không phản ứng.
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        // Kéo tay ra ngoài rồi mới nhấc: nổi lại, KHÔNG tính là bấm.
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: _enabled ? 1 : 0.4,
          // t chạy dần từ 0 (nổi) tới 1 (lõm) trong 140 ms mỗi khi _pressed đổi.
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: _pressed ? 1.0 : 0.0),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            // child truyền vào đây được dựng MỘT lần, builder chỉ bọc lại nó mỗi khung hình.
            child: widget.child,
            builder: (context, t, child) {
              final outerDepth = widget.depth * (1 - t); // bóng nổi mờ dần
              final innerDepth = widget.depth * 0.8 * t; // bóng lõm hiện dần

              final content = Container(
                width: widget.width,
                height: widget.height,
                padding: widget.padding,
                // Giống NeuBox: chỉ căn giữa khi có chiều cao cố định, tránh nút bị kéo cao.
                alignment: widget.height != null ? Alignment.center : null,
                // Thu nhỏ nội dung tối đa 2 % khi ấn.
                child: Transform.scale(scale: 1 - 0.02 * t, child: child),
              );

              if (context.isFrost) return _frost(context, t, content);
              if (context.isFlat) {
                return FlatSurface(
                  width: widget.width,
                  height: widget.height,
                  radius: widget.radius,
                  color: widget.fill,
                  pressed: t,
                  child: content,
                );
              }
              if (context.isLens) {
                // Kính phồng lên và sáng thêm khi ấn, như nút của iOS.
                return Transform.scale(
                  scale: 1 + (widget.card ? 0.012 : 0.035) * t,
                  child: LensGlass(
                    radius: widget.radius,
                    color: widget.fill,
                    lift:
                        (widget.card || widget.fill != null ? 0 : 0.06) +
                        0.08 * t,
                    depth: widget.depth,
                    child: content,
                  ),
                );
              }

              final fill = widget.fill;
              if (fill != null) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color.lerp(fill, const Color(0xFF000000), 0.12 * t),
                    borderRadius: BorderRadius.circular(widget.radius),
                    boxShadow: outerDepth <= 0
                        ? const []
                        : [
                            BoxShadow(
                              color: palette.shadowDark,
                              offset: Offset(0, outerDepth * 0.6),
                              blurRadius: outerDepth * 2,
                            ),
                          ],
                  ),
                  child: content,
                );
              }

              if (context.isGlass) {
                return CustomPaint(
                  painter: GlassPainter(
                    radius: widget.radius,
                    palette: palette,
                    pressed: t,
                    depth: widget.depth,
                  ),
                  child: content,
                );
              }

              return DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(widget.radius),
                  boxShadow: outerDepth <= 0
                      ? const []
                      : [
                          BoxShadow(
                            color: palette.shadowDark,
                            offset: Offset(outerDepth, outerDepth),
                            blurRadius: outerDepth * 2,
                          ),
                          BoxShadow(
                            color: palette.shadowLight,
                            offset: Offset(-outerDepth, -outerDepth),
                            blurRadius: outerDepth * 2,
                          ),
                        ],
                ),
                child: CustomPaint(
                  painter: InsetShadowPainter(
                    radius: widget.radius,
                    lightColor: palette.shadowLight,
                    darkColor: palette.shadowDark,
                    depth: innerDepth,
                  ),
                  child: content,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _frost(BuildContext context, double t, Widget content) {
    final radius = FrostMetrics.radius(widget.radius);
    if (widget.card) {
      return CustomPaint(
        painter: ClearPainter(
          radius: radius,
          tone: context.frost.clear,
          scale: FrostMetrics.clear(widget.depth),
          pressed: t,
        ),
        child: content,
      );
    }
    final lip = FrostMetrics.lip(widget.depth, height: widget.height);
    return CustomPaint(
      painter: FrostPainter(
        radius: radius,
        tone: FrostMetrics.tone(context, widget.fill),
        lip: lip,
        pressed: t,
      ),
      child: Transform.translate(
        offset: Offset(0, FrostPainter.sink(lip, t)),
        child: FrostTextShadow(child: content),
      ),
    );
  }
}
