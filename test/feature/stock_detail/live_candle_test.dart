import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/stock_detail/live_candle.dart';
import 'package:flutter_test/flutter_test.dart';

ChartBar _bar(DateTime time) => ChartBar(
  time: time,
  open: 100,
  high: 102,
  low: 99,
  close: 101,
  volume: 1000,
);

// 07:03 UTC là 14:03 giờ Việt Nam.
PriceTick _tick(double price, {DateTime? at}) => PriceTick(
  code: 'HPG',
  close: price,
  emittedAt: at ?? DateTime.utc(2026, 12, 25, 7, 3, 20),
);

void main() {
  test('giá trong cùng phút cập nhật nến cuối, phút mới mở nến mới', () {
    final bars = [_bar(DateTime(2026, 12, 25, 14, 3))];

    final same = applyTickToBars(bars, _tick(105), '1m', addedVolume: 50);
    expect(same, hasLength(1));
    expect(same.last.open, 100);
    expect(same.last.high, 105);
    expect(same.last.low, 99);
    expect(same.last.close, 105);
    expect(same.last.volume, 1050);

    final next = applyTickToBars(
      same,
      _tick(98, at: DateTime.utc(2026, 12, 25, 7, 4)),
      '1m',
      addedVolume: 10,
    );
    expect(next, hasLength(2));
    expect(next.last.time, DateTime(2026, 12, 25, 14, 4));
    expect(next.last.open, 98);
    expect(next.last.volume, 10);
  });

  test('bỏ qua lệnh cũ và giá lấy từ kho', () {
    final bars = [_bar(DateTime(2026, 12, 25, 14, 10))];

    expect(applyTickToBars(bars, _tick(105), '1m'), same(bars));
    expect(
      applyTickToBars(bars, const PriceTick(code: 'HPG', close: 105), '1D'),
      same(bars),
    );
  });

  test('mốc nến chia giống máy chủ', () {
    final time = DateTime(2026, 12, 25, 14, 38);
    expect(candleStart(time, '5m'), DateTime(2026, 12, 25, 14, 35));
    expect(candleStart(time, '1h'), DateTime(2026, 12, 25, 14));
    expect(candleStart(time, '1D'), DateTime(2026, 12, 25));
    expect(candleStart(time, '1W'), DateTime(2026, 12, 21));
    expect(candleStart(time, '1M'), DateTime(2026, 12));
  });

  test('đối chiếu với máy chủ: lấp nến thiếu, không lùi về dữ liệu cũ', () {
    final yesterday = _bar(DateTime(2026, 12, 24, 14, 45));
    final a = _bar(DateTime(2026, 12, 25, 14, 1));
    final b = _bar(DateTime(2026, 12, 25, 14, 2));
    final running = applyTickToBars([b], _tick(110), '1m').last; // 14:03

    // Lúc mở trang sàn trả chậm nên app chỉ có hôm qua và nến đang chạy.
    expect(reconcileBars([yesterday, running], [yesterday, a, b]), [
      yesterday,
      a,
      b,
      running,
    ]);

    final full = [yesterday, a, b, running];
    expect(reconcileBars(full, [yesterday]), same(full));

    final merged = reconcileBars(full, [yesterday, a, b, _bar(running.time)]);
    expect(merged.last.close, 110);
    expect(merged.last.high, 110);
    expect(merged.last.low, 99);
    expect(merged.last.volume, 1000);
  });
}
