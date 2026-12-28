import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:byte_trading_mobile/core/theme/frost_tone.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

RRect _shape(Size size, double radius) => RRect.fromRectAndRadius(
  Offset.zero & size,
  Radius.circular(radius.clamp(0.0, size.shortestSide / 2)),
);

/// Bóng của [shape]: dịch xuống [dy], bè ra [spread], nhoè [blur] (như `box-shadow`).
void _drop(
  Canvas canvas,
  RRect shape,
  Color color, {
  required double dy,
  required double blur,
  double spread = 0,
}) {
  final cast = spread < 0
      ? shape.deflate(math.min(-spread, shape.shortestSide / 2))
      : shape.inflate(spread);
  canvas.drawRRect(
    cast.shift(Offset(0, dy)),
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
  );
}

/// Kính mờ dày: nút, chip, thanh chọn. Mặt trên đục, gờ kính lộ ra ở dưới.
class FrostPainter extends CustomPainter {
  const FrostPainter({
    required this.radius,
    required this.tone,
    this.lip = 6,
    this.pressed = 0,
    this.segment,
    this.segmentColors,
    this.segmentGlow,
  });

  final double radius;
  final FrostTone tone;

  /// Bề dày của gờ lộ ra dưới mặt kính.
  final double lip;

  /// 0 là bình thường, 1 là ấn hết: mặt kính lún xuống sát gờ.
  final double pressed;

  /// Ô đang chọn của thanh chọn, tính theo tỉ lệ bề ngang (đầu, cuối).
  final (double, double)? segment;
  final List<Color>? segmentColors;
  final Color? segmentGlow;

  /// Mặt kính lún xuống bao nhiêu khi ấn. Nội dung bên trên phải dịch theo.
  static double sink(double lip, double pressed) => lip * 0.6 * pressed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final down = sink(lip, pressed);
    final depth = lip - down;
    // Khối nhỏ như chip thì bớt bóng: vừa nhẹ vừa không lem sang hàng bên.
    final small = lip <= 3;

    canvas.save();
    canvas.translate(0, down);
    final rect = Offset.zero & size;
    final shape = _shape(size, radius);
    final shadow = tone.shadow;
    Color fade(double k) => shadow.withValues(alpha: shadow.a * k);

    _drop(canvas, shape, fade(0.18), dy: 2, blur: 10);
    if (!small) {
      _drop(canvas, shape, fade(0.6), dy: depth + 10, blur: 20, spread: -4);
    }
    final glow = segmentGlow;
    if (glow != null) {
      final active = RRect.fromRectAndRadius(
        _segmentRect(size),
        Radius.circular(size.height / 3),
      );
      _drop(canvas, active, glow, dy: depth + 4, blur: 14, spread: -5);
    }
    _drop(
      canvas,
      shape,
      shadow,
      dy: depth + (small ? 2 : 4),
      blur: small ? 5 : 7,
      spread: small ? -2 : -3,
    );
    _drop(canvas, shape, tone.lipBottom, dy: depth, blur: 3, spread: -2);
    if (!small) {
      _drop(
        canvas,
        shape,
        Color.lerp(tone.lipTop, tone.lipBottom, 0.4)!,
        dy: depth * 0.78,
        blur: 2,
        spread: -1.5,
      );
    }
    _drop(canvas, shape, tone.lipTop, dy: depth * 0.5, blur: 1, spread: -1);

    _face(canvas, rect, shape);
    _rims(canvas, rect, shape);
    canvas.restore();
  }

  Rect _segmentRect(Size size) {
    final (start, end) = segment ?? (0.0, 1.0);
    return Rect.fromLTRB(start * size.width, 0, end * size.width, size.height);
  }

  void _face(Canvas canvas, Rect rect, RRect shape) {
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.faceEdge, tone.faceDeep, tone.face, tone.faceEdge],
          stops: const [0, 0.26, 0.7, 1],
        ).createShader(rect),
    );
    // Chỗ trũng hơi sẫm lệch về bên phải, mép trái bắt sáng.
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [tone.faceDeep, tone.faceDeep.withValues(alpha: 0)],
          null,
          TileMode.clamp,
          Float64List.fromList([
            rect.width * 0.75, 0, 0, 0, //
            0, rect.height * 0.6, 0, 0, //
            0, 0, 1, 0, //
            rect.width * 0.74, rect.height * 0.46, 0, 1, //
          ]),
        ),
    );
    final edge = math.min(26.0, rect.width * 0.3);
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(edge, 0), [
          tone.side,
          tone.side.withValues(alpha: 0),
        ]),
    );

    final colors = segmentColors;
    if (segment != null && colors != null) {
      final active = _segmentRect(rect.size);
      canvas.save();
      canvas.clipRRect(shape);
      canvas.drawRect(
        active,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
            stops: const [0, 0.45, 1],
          ).createShader(active),
      );
      canvas.restore();
    }
  }

  void _rims(Canvas canvas, Rect rect, RRect shape) {
    final rim = tone.rim;
    Color faded(double k) => rim.withValues(alpha: rim.a * k);

    // Viền ngoài: mờ ở giữa, sáng dần về đáy.
    canvas.drawRRect(
      shape.deflate(0.8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.rimTop, tone.rimTop, faded(0.3), faded(0.78)],
          stops: const [0, 0.12, 0.45, 0.9],
        ).createShader(rect),
    );

    // Vệt sáng thứ hai chạy trong mép trên rồi vòng xuống góc phải.
    final inner = shape.deflate(rect.height < 28 ? 2.4 : 3.3);
    final r = inner.trRadiusX;
    if (inner.width < r * 2 || inner.height <= 0) return;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rect.height < 28 ? 1 : 1.4;
    final corner = inner.right - r;
    final start = math.max(inner.left + r * 0.7, rect.width * 0.05);
    if (corner > start) {
      canvas.drawLine(
        Offset(start, inner.top),
        Offset(corner, inner.top),
        line
          ..shader = ui.Gradient.linear(
            Offset(start, 0),
            Offset(math.min(start + rect.width * 0.2, corner), 0),
            [faded(0), rim],
          ),
      );
    }
    final bottom = math.max(inner.top + r, rect.height * 0.46);
    canvas.drawPath(
      Path()
        ..moveTo(corner, inner.top)
        ..arcToPoint(
          Offset(inner.right, inner.top + r),
          radius: Radius.circular(r),
        )
        ..lineTo(inner.right, bottom),
      line
        ..shader = ui.Gradient.linear(
          Offset(0, inner.top + rect.height * 0.08),
          Offset(0, rect.height * 0.46),
          [rim, faded(0)],
        ),
    );
  }

  @override
  bool shouldRepaint(FrostPainter old) =>
      old.radius != radius ||
      old.tone != tone ||
      old.lip != lip ||
      old.pressed != pressed ||
      old.segment != segment ||
      old.segmentGlow != segmentGlow;
}

/// Kính trong: thẻ, ô nhập, thanh điều hướng. Thấy nền xuyên qua, mép bẻ cong ánh sáng.
class ClearPainter extends CustomPainter {
  const ClearPainter({
    required this.radius,
    required this.tone,
    this.scale = 0.75,
    this.pressed = 0,
    this.fill,
  });

  final double radius;
  final ClearTone tone;

  /// Độ dày của kính, 1 là tấm lớn nhất: bóng và gờ dài theo số này.
  final double scale;
  final double pressed;

  /// Nền đặc phía dưới lớp kính, cho lớp nằm đè lên nội dung.
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = _shape(size, radius);
    if (scale > 0) _shadows(canvas, rect, shape);

    final fill = this.fill;
    if (fill != null) canvas.drawRRect(shape, Paint()..color = fill);

    final h = rect.height;
    final soft = math.min(30.0, h * 0.42) / h;
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: tone.fill,
          stops: [0, soft, 0.78, 1],
        ).createShader(rect),
    );

    // Bóng hắt vào trong từ mép trên và mép phải.
    final reach = math.min(1.0, h / 44);
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawDRRect(
      RRect.fromRectAndRadius(rect.inflate(40), Radius.zero),
      RRect.fromLTRBR(
        rect.left - 6,
        rect.top + 3 * reach,
        rect.right - 1,
        rect.bottom + 14,
        shape.trRadius,
      ),
      Paint()
        ..color = tone.inner.withValues(
          alpha: tone.inner.a * (1 + 0.6 * pressed).clamp(0.0, 1.6),
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.5 * reach),
    );
    canvas.restore();

    _rims(canvas, rect, shape);
  }

  void _shadows(Canvas canvas, Rect rect, RRect shape) {
    final k = scale * (1 - 0.6 * pressed);
    // Khoét đúng hình tấm kính để bóng không lọt vào trong làm đục kính.
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(60))
        ..addRRect(shape),
    );
    _drop(canvas, shape, tone.ambient, dy: 2, blur: 10);
    _drop(canvas, shape, tone.shadow, dy: 20 * k, blur: 26 * k, spread: -8 * k);
    _drop(canvas, shape, tone.shadow, dy: 14 * k, blur: 11 * k, spread: -5 * k);
    _drop(canvas, shape, tone.lipSoft, dy: 9 * k, blur: 5 * k, spread: -3 * k);
    _drop(canvas, shape, tone.lip, dy: 5 * k, blur: 3 * k, spread: -1.5 * k);
    canvas.restore();
  }

  void _rims(Canvas canvas, Rect rect, RRect shape) {
    final h = rect.height;
    // Rãnh mảnh thì viền mảnh theo, không thì viền nuốt hết ruột.
    final width = h < 20 ? 1.0 : 1.7;
    final ring = shape.deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawRRect(
      ring,
      paint
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          [
            tone.hairline,
            tone.hairline.withValues(alpha: tone.hairline.a * 0.72),
            tone.rimTop,
            tone.rimMid,
            tone.rimLow,
            tone.rimBottom,
          ],
          [
            0,
            math.min(0.9 / h, 0.05),
            math.min(1.9 / h, 0.1),
            0.38,
            0.68,
            math.max(0.7, 1 - 4 / h),
          ],
        ),
    );
    canvas.drawRRect(
      ring,
      paint
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(math.min(40.0, rect.width * 0.2), 0),
          [tone.rimLeft, tone.rimLeft.withValues(alpha: 0)],
        ),
    );
    if (h < 20) return;
    canvas.drawRRect(
      shape.deflate(width + 0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(
          Offset(rect.width * 0.55, 0),
          Offset(rect.width, 0),
          [tone.innerRight.withValues(alpha: 0), tone.innerRight],
        ),
    );
  }

  @override
  bool shouldRepaint(ClearPainter old) =>
      old.radius != radius ||
      old.tone != tone ||
      old.scale != scale ||
      old.pressed != pressed ||
      old.fill != fill;
}

/// Nền của kiểu kính mờ: xám chuyển nhẹ từ trên xuống, có hai vệt sáng mềm.
class FrostGround extends StatelessWidget {
  const FrostGround({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _GroundPainter(
              FrostMaterial.of(CupertinoTheme.brightnessOf(context)),
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.material);

  final FrostMaterial material;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: material.ground,
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
    void patch(Color color, Offset center, double rx, double ry) =>
        canvas.drawRect(
          rect,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset.zero,
              1,
              [color, color.withValues(alpha: 0)],
              null,
              TileMode.clamp,
              Float64List.fromList([
                size.width * rx, 0, 0, 0, //
                0, size.height * ry, 0, 0, //
                0, 0, 1, 0, //
                size.width * center.dx, size.height * center.dy, 0, 1, //
              ]),
            ),
        );
    patch(material.haze, const Offset(0.24, 0.2), 0.38, 0.18);
    patch(material.glow, const Offset(0.62, 0.06), 0.5, 0.28);
  }

  @override
  bool shouldRepaint(_GroundPainter old) => old.material != material;
}

/// Vạch chia khắc vào kính: một đường sẫm, một đường sáng sát dưới.
class EngravedBorder extends Border {
  EngravedBorder({required this.dark, required this.light, this.inset = 0})
    : super(top: BorderSide(color: dark));

  final Color dark;
  final Color light;

  /// Lùi hai đầu vào, để vạch không chạm viền thẻ.
  final double inset;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) => paintEngraved(
    canvas,
    Rect.fromLTRB(rect.left + inset, rect.top, rect.right - inset, rect.bottom),
    dark: dark,
    light: light,
  );

  @override
  bool operator ==(Object other) =>
      other is EngravedBorder &&
      other.dark == dark &&
      other.light == light &&
      other.inset == inset;

  @override
  int get hashCode => Object.hash(dark, light, inset);
}

void paintEngraved(
  Canvas canvas,
  Rect rect, {
  required Color dark,
  required Color light,
}) {
  final paint = Paint();
  canvas.drawRect(
    Rect.fromLTWH(rect.left, rect.top, rect.width, 1),
    paint..color = dark,
  );
  canvas.drawRect(
    Rect.fromLTWH(rect.left, rect.top + 1, rect.width, 1),
    paint..color = light,
  );
}
