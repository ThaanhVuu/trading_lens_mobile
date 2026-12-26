import 'package:byte_trading_mobile/feature/stock_detail/simulate_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lãi lỗ trừ phí hai chiều và chấm đúng sai theo tín hiệu', () {
    expect(simReturn(100, 100), closeTo(-0.003, 0.0001));
    expect(simReturn(100, 110), closeTo(0.0967, 0.0001));

    // Giá tăng không đủ bù phí thì bảo mua vẫn là sai.
    expect(simVerdict('BUY', 100, 100.2), isFalse);
    expect(simVerdict('BUY', 100, 101), isTrue);
    expect(simVerdict('SELL', 100, 95), isTrue);
    expect(simVerdict('SELL', 100, 105), isFalse);
    expect(simVerdict('NEUTRAL', 100, 105), isNull);
  });
}
