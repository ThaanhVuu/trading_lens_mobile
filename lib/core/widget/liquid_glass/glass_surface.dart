import 'dart:ui' as ui;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Vẽ một tấm kính: nền mờ sáng dần lên góc trên trái, viền bắt sáng, bóng chỉ ở ngoài.
///
/// Không làm mờ phần phía sau: nền app là dải màu mượt, mờ hay không nhìn như nhau, mà mỗi
/// `BackdropFilter` lại tốn một lượt vẽ. Lớp nằm trên nội dung thì dùng [GlassBlur].
class GlassPainter extends CustomPainter {
  const GlassPainter({
    required this.radius,
    required this.palette,
    this.color,
    this.pressed = 0,
    this.sunken = false,
    this.depth = 4,
  });

  final double radius;
  final AppPalette palette;

  /// Tô đặc thay cho kính trong, vd. bong bóng chat màu `accent`.
  final Color? color;

  /// 0 là bình thường, 1 là đang ấn: kính sáng lên và bóng tắt.
  final double pressed;

  /// Rãnh lõm: ô nhập, mục đang chọn.
  final bool sunken;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final r = Radius.circular(radius.clamp(0.0, size.shortestSide / 2));
    final shape = RRect.fromRectAndRadius(rect, r);

    if (!sunken && pressed < 1) {
      // Khoét đúng hình tấm kính để bóng không lọt vào trong làm đục kính. Không dùng
      // `BlurStyle.outer`: khối lớn bị vẽ thừa một ô sẫm ở giữa.
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(depth * 8))
          ..addRRect(shape),
      );
      canvas.drawRRect(
        shape.shift(Offset(0, depth * 0.75)),
        Paint()
          ..color = palette.shadowDark.withValues(
            alpha: palette.shadowDark.a * (1 - pressed),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * 1.5),
      );
      canvas.restore();
    }

    final fill = Paint();
    if (sunken) {
      fill.color = palette.glassSunken;
    } else if (color != null) {
      fill.color = color!;
    } else {
      final base = palette.surface;
      fill.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          base.withValues(alpha: (base.a * (1.35 + 0.4 * pressed)).clamp(0, 1)),
          base.withValues(alpha: (base.a * (0.8 + 0.4 * pressed)).clamp(0, 1)),
        ],
      ).createShader(rect);
    }
    canvas.drawRRect(shape, fill);

    // Rãnh lõm bắt sáng ở mép dưới, tấm nổi bắt sáng ở mép trên.
    final light = palette.shadowLight;
    final faint = light.withValues(alpha: light.a * 0.15);
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: sunken
              ? [faint, faint, light.withValues(alpha: light.a * 0.6)]
              : [light, faint, light.withValues(alpha: light.a * 0.5)],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GlassPainter old) =>
      old.radius != radius ||
      old.palette != palette ||
      old.color != color ||
      old.pressed != pressed ||
      old.sunken != sunken ||
      old.depth != depth;
}

/// Làm mờ nội dung phía sau hộp thoại và bottom sheet, dùng cho hai kiểu kính. Kiểu
/// neumorphism thì giữ nguyên.
class GlassBlur extends StatelessWidget {
  const GlassBlur({super.key, required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.hasBackdrop) return child;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: child,
      ),
    );
  }
}

/// Nền chuyển màu để kính có thứ mà lộ ra. Đứng yên nên chỉ vẽ một lần.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _BackgroundPainter(context.palette.glassBackdrop),
          ),
        ),
      ),
      child,
    ],
  );
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter(this.colors);

  /// Màu nền, rồi ba quầng sáng.
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = colors.first);
    const centers = [
      Alignment(-1, -0.9),
      Alignment(1.1, -0.1),
      Alignment(-0.6, 1.1),
    ];
    for (final (i, center) in centers.indexed) {
      final color = colors[i + 1];
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: center,
            radius: 1.1,
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.colors != colors;
}
