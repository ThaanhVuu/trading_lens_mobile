import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class EquityCurveChart extends StatelessWidget {
  const EquityCurveChart({
    super.key,
    required this.points,
    required this.color,
    this.baseline,
    this.compare,
  });

  final List<double> points;
  final Color color;
  final double? baseline;

  /// Đường tham chiếu vẽ mờ, cùng thang đo với [points].
  final List<double>? compare;

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _EquityPainter(
          points: points,
          color: color,
          outline: palette.outline,
          baseline: baseline,
          compare: compare,
        ),
      ),
    );
  }
}

class _EquityPainter extends CustomPainter {
  _EquityPainter({
    required this.points,
    required this.color,
    required this.outline,
    this.baseline,
    this.compare,
  });

  final List<double> points;
  final Color color;
  final Color outline;
  final double? baseline;
  final List<double>? compare;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0 || size.height <= 0) return;

    var minVal = points.first;
    var maxVal = points.first;
    for (final p in [...points, ...?compare]) {
      if (p < minVal) minVal = p;
      if (p > maxVal) maxVal = p;
    }
    if (baseline != null) {
      if (baseline! < minVal) minVal = baseline!;
      if (baseline! > maxVal) maxVal = baseline!;
    }
    final range = (maxVal - minVal).abs() < 1e-6 ? 1.0 : (maxVal - minVal);
    final padY = 8.0;
    final usableH = size.height - padY * 2;

    double toY(double v) => padY + (1 - (v - minVal) / range) * usableH;

    final gridPaint = Paint()
      ..color = outline.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = padY + usableH * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (baseline != null) {
      final baseY = toY(baseline!);
      final basePaint = Paint()
        ..color = outline
        ..strokeWidth = 1.2;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, baseY), Offset(x + 4, baseY), basePaint);
      }
    }

    final other = compare;
    if (other != null && other.length > 1) {
      final path = Path()..moveTo(0, toY(other.first));
      for (var i = 1; i < other.length; i++) {
        path.lineTo(size.width * (i / (other.length - 1)), toY(other[i]));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF8A93A3)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke,
      );
    }

    final linePath = Path();
    final fillPath = Path();
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = toY(points[i]);
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _EquityPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.compare != compare ||
      oldDelegate.color != color ||
      oldDelegate.outline != outline;
}

class SparklineChart extends StatelessWidget {
  const SparklineChart({super.key, required this.values, this.isUp = true});

  final List<double> values;
  final bool isUp;

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final market = isDark ? MarketColors.dark : MarketColors.light;
    return EquityCurveChart(
      points: values,
      color: isUp ? market.up : market.down,
    );
  }
}
