import 'package:byte_trading_mobile/core/theme/theme_context.dart';

import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

/// Chỗ cho hàng mốc thời gian dưới cột khối lượng.
const _timeAxisH = 16.0;

class ChartBar {
  const ChartBar({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  final int volume;
}

class IndicatorOverlaySeries {
  const IndicatorOverlaySeries({
    required this.label,
    required this.color,
    required this.valuesByIndex,
  });

  final String label;
  final Color color;
  final Map<int, double> valuesByIndex;
}

class IndicatorPaneSeries {
  const IndicatorPaneSeries({
    required this.label,
    required this.color,
    required this.valuesByIndex,
    this.secondaryValuesByIndex = const {},
    this.secondaryColor,
    this.guideLevels = const [],
  });

  final String label;
  final Color color;
  final Map<int, double> valuesByIndex;
  final Map<int, double> secondaryValuesByIndex;
  final Color? secondaryColor;
  final List<double> guideLevels;
}

class CandleChart extends StatefulWidget {
  const CandleChart({
    super.key,
    required this.bars,
    this.referencePrice,
    this.axisFormat = MarketFormat.chartAxisPrice,
    this.overlays = const [],
    this.oscillatorPane,
    this.height = 220,
  });

  final List<ChartBar> bars;
  final double? referencePrice;
  final String Function(num?) axisFormat;
  final List<IndicatorOverlaySeries> overlays;
  final IndicatorPaneSeries? oscillatorPane;
  final double height;

  @override
  State<CandleChart> createState() => _CandleChartState();
}

class _CandleChartState extends State<CandleChart> {
  int _visibleCount = 48;
  int _endOffset = 0;
  int? _crosshairLocalIndex;
  double? _crosshairY;

  @override
  void didUpdateWidget(covariant CandleChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.bars;
    final after = widget.bars;
    // Nến mới mở trong phiên: người đang xem lại quá khứ không bị kéo về cuối.
    if (_endOffset > 0 &&
        before.isNotEmpty &&
        after.length == before.length + 1 &&
        after.first.time == before.first.time) {
      _endOffset++;
      return;
    }
    if (before.length != after.length) {
      _endOffset = 0;
      _crosshairLocalIndex = null;
    }
  }

  void _updateCrosshair(Offset pos, double chartW, int count) {
    if (count <= 0 || chartW <= 0) return;
    final step = chartW / count;
    final idx = (pos.dx / step).floor().clamp(0, count - 1);
    setState(() {
      _crosshairLocalIndex = idx;
      _crosshairY = pos.dy;
    });
  }

  void _clearCrosshair() {
    setState(() {
      _crosshairLocalIndex = null;
      _crosshairY = null;
    });
  }

  void _zoom(double factor) {
    final total = widget.bars.length;
    if (total <= 10) return;
    setState(() {
      _visibleCount = (_visibleCount * factor).round().clamp(16, total);
      _endOffset = _endOffset.clamp(0, math.max(0, total - _visibleCount));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final market = isDark ? MarketColors.dark : MarketColors.light;

    if (widget.bars.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(
            context.l10n.chartNoData,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
        ),
      );
    }

    final total = widget.bars.length;
    final count = _visibleCount.clamp(1, total);
    final endIndex = (total - _endOffset).clamp(count, total);
    final startIndex = endIndex - count;
    final visibleBars = widget.bars.sublist(startIndex, endIndex);
    // Nến ngày trở lên luôn ở 00:00.
    final intraday = widget.bars.any((b) => b.time.hour != 0);

    final activeBar =
        _crosshairLocalIndex != null &&
            _crosshairLocalIndex! >= 0 &&
            _crosshairLocalIndex! < visibleBars.length
        ? visibleBars[_crosshairLocalIndex!]
        : visibleBars.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Thời gian và OHLC của nến đang xem
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat(intraday ? 'dd/MM/yyyy HH:mm' : 'dd/MM/yyyy')
                    .format(activeBar.time),
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _zoom(0.75),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Icon(
                  CupertinoIcons.plus_circle,
                  size: 16,
                  color: palette.textSecondary,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _zoom(1.35),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Icon(
                  CupertinoIcons.minus_circle,
                  size: 16,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
        Text(
          'O ${widget.axisFormat(activeBar.open)} · '
          'H ${widget.axisFormat(activeBar.high)} · '
          'L ${widget.axisFormat(activeBar.low)} · '
          'C ${widget.axisFormat(activeBar.close)}',
          style: AppTextStyles.caption.copyWith(
            color: palette.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        // Two-layer candlestick canvas
        SizedBox(
          height: widget.height + _timeAxisH,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const axisWidth = 46.0;
              final chartW = math.max(10.0, constraints.maxWidth - axisWidth);

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPressStart: (d) =>
                    _updateCrosshair(d.localPosition, chartW, count),
                onLongPressMoveUpdate: (d) =>
                    _updateCrosshair(d.localPosition, chartW, count),
                onLongPressEnd: (_) => _clearCrosshair(),
                onHorizontalDragUpdate: (d) {
                  final step = chartW / count;
                  final deltaBars = (d.delta.dx / math.max(4, step)).round();
                  if (deltaBars != 0) {
                    setState(() {
                      _endOffset = (_endOffset + deltaBars).clamp(
                        0,
                        math.max(0, total - count),
                      );
                    });
                  }
                },
                child: Stack(
                  children: [
                    // Layer 1: static grid + candles + volume + overlays
                    RepaintBoundary(
                      child: CustomPaint(
                        size: Size(
                          constraints.maxWidth,
                          widget.height + _timeAxisH,
                        ),
                        painter: _CandleBasePainter(
                          bars: visibleBars,
                          startIndex: startIndex,
                          axisWidth: axisWidth,
                          referencePrice: widget.referencePrice,
                          axisFormat: widget.axisFormat,
                          overlays: widget.overlays,
                          palette: palette,
                          market: market,
                          intraday: intraday,
                        ),
                      ),
                    ),
                    // Layer 2: crosshair only
                    if (_crosshairLocalIndex != null)
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size(
                            constraints.maxWidth,
                            widget.height + _timeAxisH,
                          ),
                          painter: _CrosshairPainter(
                            index: _crosshairLocalIndex!,
                            count: count,
                            axisWidth: axisWidth,
                            y: _crosshairY,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        if (widget.oscillatorPane != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(height: 1, color: palette.outline),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.oscillatorPane!.label,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _lastOscValue(widget.oscillatorPane!, endIndex - 1),
                style: AppTextStyles.caption.copyWith(
                  color: widget.oscillatorPane!.color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 68,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _OscillatorPainter(
                  pane: widget.oscillatorPane!,
                  startIndex: startIndex,
                  count: count,
                  outline: palette.outline,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _lastOscValue(IndicatorPaneSeries pane, int lastIdx) {
    final v = pane.valuesByIndex[lastIdx];
    if (v == null || !v.isFinite) return '—';
    return MarketFormat.decimal(v);
  }
}

class _CandleBasePainter extends CustomPainter {
  _CandleBasePainter({
    required this.bars,
    required this.startIndex,
    required this.axisWidth,
    required this.referencePrice,
    required this.axisFormat,
    required this.overlays,
    required this.palette,
    required this.market,
    required this.intraday,
  });

  final List<ChartBar> bars;
  final int startIndex;
  final double axisWidth;
  final double? referencePrice;
  final String Function(num?) axisFormat;
  final List<IndicatorOverlaySeries> overlays;
  final AppPalette palette;
  final MarketColors market;
  final bool intraday;

  @override
  void paint(Canvas canvas, Size size) {
    final chartW = size.width - axisWidth;
    final plotH = size.height - _timeAxisH;
    final priceH = plotH * 0.78;
    final volTop = plotH * 0.80;
    final volH = plotH - volTop - 2;

    var minP = bars.first.low;
    var maxP = bars.first.high;
    var maxV = 1;
    for (final b in bars) {
      if (b.low < minP) minP = b.low;
      if (b.high > maxP) maxP = b.high;
      if (b.volume > maxV) maxV = b.volume;
    }
    if (referencePrice != null && referencePrice! > 0) {
      if (referencePrice! < minP) minP = referencePrice!;
      if (referencePrice! > maxP) maxP = referencePrice!;
    }
    final pad = (maxP - minP).abs() < 1e-6 ? 1.0 : (maxP - minP) * 0.06;
    minP -= pad;
    maxP += pad;
    final rangeP = (maxP - minP).abs() < 1e-6 ? 1.0 : (maxP - minP);

    double yForPrice(double p) => ((maxP - p) / rangeP) * (priceH - 6) + 3;

    // Horizontal grid lines (outline at 60%, no vertical grid per DESIGN.md)
    final gridPaint = Paint()
      ..color = palette.outline.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = (priceH - 6) * (i / 3) + 3;
      canvas.drawLine(Offset(0, y), Offset(chartW, y), gridPaint);
      final priceVal = maxP - rangeP * (i / 3);
      final tp = TextPainter(
        text: TextSpan(
          text: axisFormat(priceVal),
          style: AppTextStyles.caption.copyWith(
            color: palette.textSecondary,
            fontSize: 10,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: axisWidth - 2);
      tp.paint(canvas, Offset(chartW + 4, y - tp.height / 2));
    }

    // Reference dashed line
    if (referencePrice != null && referencePrice! > 0) {
      final refY = yForPrice(referencePrice!);
      final refPaint = Paint()
        ..color = market.reference
        ..strokeWidth = 1;
      for (double x = 0; x < chartW; x += 6) {
        canvas.drawLine(Offset(x, refY), Offset(x + 3, refY), refPaint);
      }
    }

    final step = chartW / bars.length;
    final bodyW = math.max(2.0, step * 0.62);

    // Candles & Volume
    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final cx = i * step + step / 2;
      final isUp = b.close >= b.open;
      final col = isUp ? market.up : market.down;

      final wickPaint = Paint()
        ..color = col
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(cx, yForPrice(b.high)),
        Offset(cx, yForPrice(b.low)),
        wickPaint,
      );

      final openY = yForPrice(b.open);
      final closeY = yForPrice(b.close);
      final topY = math.min(openY, closeY);
      final barH = math.max(1.5, (closeY - openY).abs());
      canvas.drawRect(
        Rect.fromLTWH(cx - bodyW / 2, topY, bodyW, barH),
        Paint()..color = col,
      );

      final vH = (b.volume / maxV) * volH;
      canvas.drawRect(
        Rect.fromLTWH(cx - bodyW / 2, plotH - vH, bodyW, vH),
        Paint()..color = col.withValues(alpha: 0.35),
      );
    }

    _paintTimeAxis(canvas, chartW, plotH, step);

    // Indicator overlay lines
    for (final ov in overlays) {
      final path = Path();
      var started = false;
      for (var i = 0; i < bars.length; i++) {
        final v = ov.valuesByIndex[startIndex + i];
        if (v == null || !v.isFinite) {
          started = false;
          continue;
        }
        final cx = i * step + step / 2;
        final cy = yForPrice(v);
        if (!started) {
          path.moveTo(cx, cy);
          started = true;
        } else {
          path.lineTo(cx, cy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = ov.color
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke,
      );
    }
  }

  /// Bốn mốc thời gian trải đều. Cách ghi tùy khoảng đang xem dài bao lâu.
  void _paintTimeAxis(Canvas canvas, double chartW, double top, double step) {
    final first = bars.first.time;
    final last = bars.last.time;
    final oneDay =
        first.year == last.year &&
        first.month == last.month &&
        first.day == last.day;
    final format = DateFormat(
      intraday
          ? (oneDay ? 'HH:mm' : 'dd/MM HH:mm')
          : (last.difference(first).inDays > 300 ? 'MM/yyyy' : 'dd/MM'),
    );
    final every = math.max(1, (bars.length / 4).ceil());
    for (var i = every ~/ 2; i < bars.length; i += every) {
      final tp = TextPainter(
        text: TextSpan(
          text: format.format(bars[i].time),
          style: AppTextStyles.caption.copyWith(
            color: palette.textSecondary,
            fontSize: 10,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double right = math.max(0, chartW - tp.width);
      final double x = math.min(
        right,
        math.max(0, i * step + step / 2 - tp.width / 2),
      );
      tp.paint(canvas, Offset(x, top + 3));
    }
  }

  @override
  bool shouldRepaint(covariant _CandleBasePainter oldDelegate) =>
      oldDelegate.bars != bars ||
      oldDelegate.overlays != overlays ||
      oldDelegate.referencePrice != referencePrice ||
      oldDelegate.palette != palette;
}

class _CrosshairPainter extends CustomPainter {
  _CrosshairPainter({
    required this.index,
    required this.count,
    required this.axisWidth,
    required this.y,
    required this.color,
  });

  final int index;
  final int count;
  final double axisWidth;
  final double? y;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final chartW = size.width - axisWidth;
    final step = chartW / math.max(1, count);
    final cx = index * step + step / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    for (double py = 0; py < size.height; py += 6) {
      canvas.drawLine(Offset(cx, py), Offset(cx, py + 3), paint);
    }
    if (y != null && y! >= 0 && y! <= size.height) {
      for (double px = 0; px < chartW; px += 6) {
        canvas.drawLine(Offset(px, y!), Offset(px + 3, y!), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrosshairPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.y != y;
}

class _OscillatorPainter extends CustomPainter {
  _OscillatorPainter({
    required this.pane,
    required this.startIndex,
    required this.count,
    required this.outline,
  });

  final IndicatorPaneSeries pane;
  final int startIndex;
  final int count;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final vals = <double>[];
    for (var i = 0; i < count; i++) {
      final v = pane.valuesByIndex[startIndex + i];
      if (v != null && v.isFinite) vals.add(v);
      final s = pane.secondaryValuesByIndex[startIndex + i];
      if (s != null && s.isFinite) vals.add(s);
    }
    for (final g in pane.guideLevels) {
      vals.add(g);
    }
    if (vals.isEmpty) return;

    var minV = vals.first;
    var maxV = vals.first;
    for (final v in vals) {
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    final range = (maxV - minV).abs() < 1e-6 ? 1.0 : (maxV - minV);
    double toY(double v) => 4 + (1 - (v - minV) / range) * (size.height - 8);

    final guidePaint = Paint()
      ..color = outline.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (final g in pane.guideLevels) {
      final gy = toY(g);
      for (double x = 0; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, gy), Offset(x + 3, gy), guidePaint);
      }
    }

    final step = size.width / math.max(1, count);
    void drawSeries(Map<int, double> map, Color color) {
      final path = Path();
      var started = false;
      for (var i = 0; i < count; i++) {
        final v = map[startIndex + i];
        if (v == null || !v.isFinite) {
          started = false;
          continue;
        }
        final cx = i * step + step / 2;
        final cy = toY(v);
        if (!started) {
          path.moveTo(cx, cy);
          started = true;
        } else {
          path.lineTo(cx, cy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke,
      );
    }

    drawSeries(pane.valuesByIndex, pane.color);
    if (pane.secondaryValuesByIndex.isNotEmpty && pane.secondaryColor != null) {
      drawSeries(pane.secondaryValuesByIndex, pane.secondaryColor!);
    }
  }

  @override
  bool shouldRepaint(covariant _OscillatorPainter oldDelegate) =>
      oldDelegate.pane != pane ||
      oldDelegate.startIndex != startIndex ||
      oldDelegate.count != count;
}
