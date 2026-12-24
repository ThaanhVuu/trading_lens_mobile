import 'package:cupertino_ui/cupertino_ui.dart';

/// Vẽ bóng **lõm** (bóng nằm bên trong) cho một hình chữ nhật bo góc.
///
/// `BoxShadow` của Flutter chỉ vẽ bóng ra ngoài, nên ta tự vẽ:
/// 1. Cắt vùng vẽ theo đúng hình khối: mọi thứ vẽ ra ngoài viền đều bị ẩn.
/// 2. Vẽ một hình chữ nhật thật lớn có khoét một lỗ đúng bằng hình khối, rồi làm nhoè.
/// 3. Dịch cái lỗ lệch đi một chút: phần nhoè ở mép lỗ tràn vào trong khối thành bóng.
/// 4. Làm hai lần: bóng tối lệch xuống dưới phải, bóng sáng lệch lên trên trái.
class InsetShadowPainter extends CustomPainter {
  const InsetShadowPainter({
    required this.radius,
    required this.lightColor,
    required this.darkColor,
    required this.depth,
  });

  final double radius;
  final Color lightColor;
  final Color darkColor;

  /// Độ lõm: độ lệch của bóng, độ nhoè bằng 2 lần giá trị này.
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    if (depth <= 0 || size.isEmpty) return;

    // Bo góc không được lớn hơn nửa cạnh ngắn (AppRadius.pill = 999 vẫn ra hình tròn).
    final r = radius.clamp(0.0, size.shortestSide / 2);
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(r),
    );
    final sigma = Shadow.convertRadiusToSigma(depth * 2);

    canvas.save();
    canvas.clipRRect(shape); // (1) chỉ vẽ được bên trong khối

    void drawShadow(Color color, Offset offset) {
      // (2) hình chữ nhật lớn hơn khối, khoét lỗ hình khối đã dịch (3).
      // evenOdd: vùng nằm trong cả hai hình bị coi là "lỗ", không tô.
      final path = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(depth * 6))
        ..addRRect(shape.shift(offset));
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
      );
    }

    // (4) Lỗ dịch xuống dưới phải → bóng tối hiện ở mép trên trái bên trong.
    drawShadow(darkColor, Offset(depth, depth));
    // Lỗ dịch lên trên trái → bóng sáng hiện ở mép dưới phải bên trong.
    drawShadow(lightColor, Offset(-depth, -depth));

    canvas.restore();
  }

  /// Chỉ vẽ lại khi có thông số thay đổi (đổi theme sáng/tối, đổi độ lõm).
  @override
  bool shouldRepaint(InsetShadowPainter old) =>
      old.radius != radius ||
      old.lightColor != lightColor ||
      old.darkColor != darkColor ||
      old.depth != depth;
}
