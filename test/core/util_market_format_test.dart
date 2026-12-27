import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decimals use a comma and server dates read day first', () {
    expect(MarketFormat.decimal(8.63), '8,63');
    expect(MarketFormat.decimal(-0.07), '−0,07');
    expect(MarketFormat.isoDate('2027-01-03'), '03/01/2027');
  });

  test('money units follow the language', () {
    addTearDown(() => MarketFormat.english = false);
    expect(MarketFormat.compactVnd(9.7e12), '9,7 nghìn tỷ');
    MarketFormat.english = true;
    expect(MarketFormat.compactVnd(9.7e12), '9,7 tn');
  });

  test('companyName drops the legal form but keeps the real name', () {
    for (final (full, short) in [
      ('Công ty Cổ phần Tập đoàn Hòa Phát', 'Tập đoàn Hòa Phát'),
      ('CTCP LIZEN', 'LIZEN'),
      ('Công ty TNHH MTV Cấp nước', 'Cấp nước'),
      ('Tổng Công ty Khí Việt Nam - CTCP', 'Tổng Công ty Khí Việt Nam'),
      ('Ngân hàng Thương mại Cổ phần Á Châu', 'Ngân hàng Á Châu'),
      ('Cổ phiếu Công ty cổ phần Chứng khoán KAFI', 'Chứng khoán KAFI'),
      ('Công ty Cổ phần chứng khoán SSI', 'Chứng khoán SSI'),
      ('Vinamilk', 'Vinamilk'),
    ]) {
      expect(MarketFormat.companyName(full), short);
    }
  });
}
