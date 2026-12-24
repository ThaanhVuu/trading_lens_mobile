import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('đọc model kèm thông số từ API', () {
    final model = RankingModel.fromJson({
      'id': 'dl_news',
      'name': 'DL + tin tức',
      'primary': true,
      'metrics': {
        'test2026': {'cagr': -0.011, 'sharpe': -0.07, 'maxDrawdown': -0.124},
      },
    });

    expect(model.primary, isTrue);
    expect(model.test2026!.cagr, -0.011);
    expect(model.backtest, isNull);
  });

  test('đọc mã đứng đầu, lý do và cảnh báo thị trường', () {
    final picks = RankingPicks.fromJson({
      'tradingDate': '2026-12-24',
      'regime': {'bearish': true},
      'picks': [
        {
          'code': 'BFC',
          'rank': 1,
          'reasons': [
            {'factor': 'Đà giá', 'effect': 'down'},
          ],
        },
      ],
    });

    expect(picks.bearish, isTrue);
    expect(picks.picks.single.reasons.single.up, isFalse);
  });

  test('mã không đủ thanh khoản không có hạng', () {
    final pick = RankingPick.fromJson({'code': 'XYZ', 'rank': null});

    expect(pick.rank, isNull);
  });
}
