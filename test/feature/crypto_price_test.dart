import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/feature/crypto/crypto_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('live price moves only the last candle', () {
    ChartBar bar(int day) => ChartBar(
      time: DateTime(2026, 12, day),
      open: 100,
      high: 110,
      low: 90,
      close: 105,
      volume: 7,
    );

    final bars = withPrice([bar(24), bar(25)], 120);

    expect(bars.first.close, 105);
    expect(bars.last.close, 120);
    expect(bars.last.high, 120);
    expect(bars.last.low, 90);
  });
}
