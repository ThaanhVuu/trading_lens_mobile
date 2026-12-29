import 'dart:ui' as ui;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Ảnh nền mà mặt kính cần để bẻ cong: một bản rõ, một bản đã làm mờ.
class LensImages {
  const LensImages(this.program, this.sharp, this.soft);

  final ui.FragmentProgram program;
  final ui.Image sharp;
  final ui.Image soft;
}

/// Cho mặt kính bên dưới biết nền nằm ở đâu và ảnh nền đã sẵn sàng chưa.
class LensScene extends InheritedWidget {
  const LensScene({
    super.key,
    required this.ground,
    required this.images,
    required super.child,
  });

  final GlobalKey ground;
  final LensImages? images;

  static LensScene? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LensScene>();

  @override
  bool updateShouldNotify(LensScene old) =>
      old.images != images || old.ground != ground;
}

/// Nền của kiểu Liquid Glass 2: các dải uốn mép rõ, để mép kính có thứ mà bẻ cong.
class LensGround extends StatefulWidget {
  const LensGround({super.key, required this.child});

  final Widget child;

  @override
  State<LensGround> createState() => _LensGroundState();
}

class _LensGroundState extends State<LensGround> {
  static Future<ui.FragmentProgram>? _program;

  /// Mọi màn cùng cỡ dùng chung một cặp ảnh. Giữ vài cặp gần nhất là đủ cho sáng, tối
  /// và ô xem trước.
  static final _cache = <(AppPalette, Size), Future<LensImages>>{};

  final _key = GlobalKey();
  LensImages? _images;
  (AppPalette, Size)? _wanted;

  void _prepare(AppPalette palette, Size size) {
    final wanted = (palette, size);
    if (size.isEmpty || _wanted == wanted) return;
    _wanted = wanted;
    if (!_cache.containsKey(wanted) && _cache.length >= 6) {
      _cache.remove(_cache.keys.first);
    }
    final images = _cache[wanted] ??= _render(palette, size);
    images.then(
      (value) {
        if (mounted && _wanted == wanted) setState(() => _images = value);
      },
      // Không dựng được ảnh thì kính vẽ kiểu đơn giản, màn hình vẫn dùng bình thường.
      onError: (_) {
        _cache.remove(wanted);
      },
    );
  }

  static Future<LensImages> _render(AppPalette palette, Size size) async {
    final program = await (_program ??= ui.FragmentProgram.fromAsset(
      'shaders/lens_surface.frag',
    ));
    final painter = LensGroundPainter(palette.glassBackdrop);
    Future<ui.Image> image(double scale, double blur) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(scale);
      if (blur > 0) {
        canvas.saveLayer(
          null,
          Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              tileMode: TileMode.clamp,
            ),
        );
      }
      painter.paint(canvas, size);
      if (blur > 0) canvas.restore();
      final picture = recorder.endRecording();
      return picture
          .toImage((size.width * scale).ceil(), (size.height * scale).ceil())
          .whenComplete(picture.dispose);
    }

    return LensImages(program, await image(1.5, 0), await image(0.5, 14));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, box) {
        if (box.hasBoundedWidth && box.hasBoundedHeight) {
          _prepare(palette, box.biggest);
        }
        return LensScene(
          ground: _key,
          images: _images,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: _key,
                    painter: LensGroundPainter(palette.glassBackdrop),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        );
      },
    );
  }
}

class LensGroundPainter extends CustomPainter {
  const LensGroundPainter(this.colors);

  /// Màu trên cùng và dưới cùng của nền, rồi màu từng dải.
  final List<Color> colors;

  /// Mỗi dải: chỗ bắt đầu ở mép trái và mép phải (theo chiều cao), độ uốn, màu.
  static const _bands = [
    (0.02, 0.22, 0.07, 2),
    (0.26, 0.14, -0.09, 3),
    (0.33, 0.46, 0.08, 4),
    (0.58, 0.44, -0.07, 2),
    (0.62, 0.76, 0.09, 5),
    (0.88, 0.70, -0.06, 3),
    (0.90, 1.02, 0.05, 4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final (w, h) = (size.width, size.height);
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..color = colors[0]);
    for (final (left, right, bend, color) in _bands) {
      final path = Path()
        ..moveTo(0, left * h)
        ..cubicTo(
          w * 0.35,
          (left + bend) * h,
          w * 0.6,
          (right - bend) * h,
          w,
          right * h,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      final top = (left < right ? left : right) * h - 0.05 * h;
      // Mép dải rõ nét, càng xuống càng chìm vào nền: mép này là thứ kính bẻ cong.
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, top),
            Offset(0, top + 0.34 * h),
            [colors[color], colors[1]],
          ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LensGroundPainter old) => old.colors != colors;
}
