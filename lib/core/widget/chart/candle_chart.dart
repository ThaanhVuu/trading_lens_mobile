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

/// Cột ghi giá bên phải.
const _axisWidth = 46.0;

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
    this.priceFormat = MarketFormat.price,
    this.overlays = const [],
    this.oscillatorPane,
    this.height = 220,
  });

  final List<ChartBar> bars;
  final double? referencePrice;
  final String Function(num?) axisFormat;

  /// Giá đầy đủ trong bảng chi tiết nến; trục thì viết gọn.
  final String Function(num?) priceFormat;
  final List<IndicatorOverlaySeries> overlays;
  final IndicatorPaneSeries? oscillatorPane;
  final double height;

  @override
  State<CandleChart> createState() => _CandleChartState();
}

class _CandleChartState extends State<CandleChart> {
  int _visibleCount = 48;
  int _endOffset = 0;
  double _dragRest = 0;

  /// Nến đang chọn, nhớ theo thời gian để kéo hay phóng vẫn đúng nến đó.
  DateTime? _selected;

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
    if (before.isEmpty ||
        after.isEmpty ||
        after.first.time != before.first.time ||
        after.length < before.length) {
      _endOffset = 0;
      _selected = null;
    } else if (before.length != after.length) {
      _endOffset = 0;
    }
  }

  void _selectAt(
    double dx,
    double chartW,
    List<ChartBar> visible, {
    bool toggle = false,
  }) {
    if (dx < 0 || dx > chartW) return;
    final step = chartW / visible.length;
    final time = visible[(dx / step).floor().clamp(0, visible.length - 1)].time;
    setState(() => _selected = toggle && _selected == time ? null : time);
  }

  /// Sang nến liền kề, kéo biểu đồ theo nếu nến đó nằm ngoài khung.
  void _step(int from, int delta, int count) {
    final total = widget.bars.length;
    final next = from + delta;
    if (next < 0 || next >= total) return;
    setState(() {
      _selected = widget.bars[next].time;
      final end = total - _endOffset;
      if (next < end - count) _endOffset = total - next - count;
      if (next >= end) _endOffset = total - next - 1;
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

    final found = _selected == null
        ? -1
        : widget.bars.indexWhere((b) => b.time == _selected);
    // Chưa chọn thì bảng cho xem nến cuối trong khung.
    final activeIndex = found >= 0 ? found : endIndex - 1;
    final activeBar = widget.bars[activeIndex];
    final selectedLocal = found >= startIndex && found < endIndex
        ? found - startIndex
        : null;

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
            _ChartButton(
              icon: CupertinoIcons.chevron_left,
              label: context.l10n.candlePrevious,
              onTap: activeIndex > 0
                  ? () => _step(activeIndex, -1, count)
                  : null,
            ),
            _ChartButton(
              icon: CupertinoIcons.chevron_right,
              label: context.l10n.candleNext,
              onTap: activeIndex < total - 1
                  ? () => _step(activeIndex, 1, count)
                  : null,
            ),
            _ChartButton(
              icon: CupertinoIcons.plus_circle,
              label: context.l10n.chartZoomIn,
              onTap: () => _zoom(0.75),
            ),
            _ChartButton(
              icon: CupertinoIcons.minus_circle,
              label: context.l10n.chartZoomOut,
              onTap: () => _zoom(1.35),
            ),
          ],
        ),
        _CandleDetails(
          bar: activeBar,
          previousClose: activeIndex > 0
              ? widget.bars[activeIndex - 1].close
              : null,
          format: widget.priceFormat,
        ),
        const SizedBox(height: AppSpacing.sm),
        // Two-layer candlestick canvas
        SizedBox(
          height: widget.height + _timeAxisH,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final chartW = math.max(10.0, constraints.maxWidth - _axisWidth);

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _selectAt(
                  d.localPosition.dx,
                  chartW,
                  visibleBars,
                  toggle: true,
                ),
                onLongPressStart: (d) =>
                    _selectAt(d.localPosition.dx, chartW, visibleBars),
                onLongPressMoveUpdate: (d) =>
                    _selectAt(d.localPosition.dx, chartW, visibleBars),
                onHorizontalDragStart: (_) => _dragRest = 0,
                onHorizontalDragUpdate: (d) {
                  // Cộng dồn phần lẻ, không thì kéo chậm biểu đồ đứng im.
                  _dragRest += d.delta.dx / math.max(4, chartW / count);
                  final deltaBars = _dragRest.truncate();
                  if (deltaBars == 0) return;
                  _dragRest -= deltaBars;
                  setState(() {
                    _endOffset = (_endOffset + deltaBars).clamp(
                      0,
                      math.max(0, total - count),
                    );
                  });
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
                          axisWidth: _axisWidth,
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
                    if (selectedLocal != null)
                      IgnorePointer(
                        child: CustomPaint(
                          size: Size(
                            constraints.maxWidth,
                            widget.height + _timeAxisH,
                          ),
                          painter: _CrosshairPainter(
                            index: selectedLocal,
                            count: count,
                            axisWidth: _axisWidth,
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
                _oscValue(widget.oscillatorPane!, activeIndex),
                style: AppTextStyles.caption.copyWith(
                  color: widget.oscillatorPane!.color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 68,
            // Chừa cột trục giá để đường thẳng hàng với nến phía trên.
            child: Padding(
              padding: const EdgeInsets.only(right: _axisWidth),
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
          ),
        ],
      ],
    );
  }

  String _oscValue(IndicatorPaneSeries pane, int index) {
    final v = pane.valuesByIndex[index];
    if (v == null || !v.isFinite) return '—';
    return MarketFormat.decimal(v);
  }
}

class _ChartButton extends StatelessWidget {
  const _ChartButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: AppSizes.minTouch,
        child: Icon(
          icon,
          size: 18,
          color: context.palette.textSecondary.withValues(
            alpha: onTap == null ? 0.35 : 1,
          ),
        ),
      ),
    ),
  );
}

/// Số của một nến, viết bằng chữ thay cho O/H/L/C để người mới đọc được.
class _CandleDetails extends StatelessWidget {
  const _CandleDetails({
    required this.bar,
    required this.previousClose,
    required this.format,
  });

  final ChartBar bar;
  final double? previousClose;
  final String Function(num?) format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final previous = previousClose;
    final change = previous == null || previous == 0
        ? null
        : (bar.close / previous - 1) * 100;
    final rows = [
      [
        (l10n.candleOpen, format(bar.open), palette.textPrimary),
        (l10n.candleHigh, format(bar.high), palette.textPrimary),
        (l10n.candleLow, format(bar.low), palette.textPrimary),
      ],
      [
        (l10n.candleClose, format(bar.close), palette.textPrimary),
        (
          l10n.candleChange,
          change == null ? '—' : MarketFormat.signedPct(change),
          change == null
              ? palette.textPrimary
              : MarketFormat.colorFor(
                  context.market,
                  MarketFormat.resolveDirection(changePct: change),
                ),
        ),
        (
          l10n.candleVolume,
          MarketFormat.compactVolume(bar.volume),
          palette.textPrimary,
        ),
      ],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                for (final (label, value, color) in row)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value,
                            style: AppTextStyles.labelNumber.copyWith(
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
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
    required this.color,
  });

  final int index;
  final int count;
  final double axisWidth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final step = (size.width - axisWidth) / math.max(1, count);
    final cx = index * step + step / 2;
    final bottom = size.height - _timeAxisH;
    final width = math.max(8.0, step);
    // Dải mờ để thấy nến nào đang chọn mà không che nến.
    canvas.drawRect(
      Rect.fromLTWH(cx - width / 2, 0, width, bottom),
      Paint()..color = color.withValues(alpha: 0.18),
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < bottom; y += 6) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 3), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrosshairPainter oldDelegate) =>
      oldDelegate.index != index ||
      oldDelegate.count != count ||
      oldDelegate.color != color;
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
