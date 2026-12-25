import 'dart:math' as math;

import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';

/// Giờ khớp theo giờ Việt Nam, cùng dạng không múi giờ như nến từ máy chủ.
/// `null` khi giá lấy từ kho, vì đó không phải một lệnh vừa khớp.
DateTime? tradeTimeVn(PriceTick tick) {
  final at = tick.emittedAt?.toUtc().add(const Duration(hours: 7));
  return at == null
      ? null
      : DateTime(at.year, at.month, at.day, at.hour, at.minute);
}

/// Mốc của nến chứa [time], chia giống máy chủ.
DateTime candleStart(DateTime time, String timeframe) {
  final day = DateTime(time.year, time.month, time.day);
  final minutes = switch (timeframe) {
    '1m' => 1,
    '5m' => 5,
    '15m' => 15,
    '30m' => 30,
    '1h' => 60,
    _ => 0,
  };
  if (minutes > 0) {
    return DateTime(
      time.year,
      time.month,
      time.day,
      time.hour,
      time.minute ~/ minutes * minutes,
    );
  }
  return switch (timeframe) {
    '1W' => DateTime(day.year, day.month, day.day - (day.weekday - 1)),
    '1M' => DateTime(day.year, day.month),
    _ => day,
  };
}

/// Cập nhật nến cuối hoặc mở nến mới. [addedVolume] là phần khối lượng khớp
/// thêm kể từ giá trước. Lệnh cũ hơn nến cuối thì bỏ qua.
List<ChartBar> applyTickToBars(
  List<ChartBar> bars,
  PriceTick tick,
  String timeframe, {
  int addedVolume = 0,
}) {
  final time = tradeTimeVn(tick);
  if (time == null || bars.isEmpty || tick.close <= 0) return bars;
  final start = candleStart(time, timeframe);
  final last = bars.last;
  if (start.isBefore(last.time)) return bars;
  final price = tick.close;
  if (start.isAfter(last.time)) {
    return [
      ...bars,
      ChartBar(
        time: start,
        open: price,
        high: price,
        low: price,
        close: price,
        volume: addedVolume,
      ),
    ];
  }
  return [
    ...bars.take(bars.length - 1),
    ChartBar(
      time: last.time,
      open: last.open,
      high: price > last.high ? price : last.high,
      low: price < last.low ? price : last.low,
      close: price,
      volume: last.volume + addedVolume,
    ),
  ];
}

/// Đối chiếu với nến máy chủ: các nến đã đóng lấy theo máy chủ, còn nến đang
/// chạy giữ giá mới hơn mà app đã nhận. Máy chủ trả thiếu phiên hôm nay (sàn
/// chậm) thì giữ nguyên [local].
List<ChartBar> reconcileBars(List<ChartBar> local, List<ChartBar> server) {
  if (server.isEmpty) return local;
  if (local.isEmpty) return server;
  if (local.length > 1 &&
      server.last.time.isBefore(local[local.length - 2].time)) {
    return local;
  }
  final running = local.last;
  final last = server.last;
  if (running.time.isBefore(last.time)) return server;
  if (running.time.isAfter(last.time)) return [...server, running];
  return [
    ...server.take(server.length - 1),
    ChartBar(
      time: last.time,
      open: last.open,
      high: math.max(last.high, running.high),
      low: math.min(last.low, running.low),
      close: running.close,
      volume: math.max(last.volume, running.volume),
    ),
  ];
}
