import 'package:byte_trading_mobile/feature/stock_detail/financial_table.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:flutter_test/flutter_test.dart';

StatementRow row(int model, int item, String date, double amount) =>
    StatementRow(
      period: 'QUARTER',
      fiscalDate: date,
      statement: '',
      model: model,
      item: item,
      label: 'item $item',
      amount: amount,
    );

void main() {
  test('pivots one statement by period, newest first, dropping zero lines', () {
    final table = StatementTable([
      row(90, 2, '2026-06-30', 5e9),
      row(90, 2, '2026-09-30', 7e9),
      row(90, 3, '2026-09-30', 0),
      row(89, 1, '2026-09-30', 9e9),
    ], StatementKind.income);

    expect(table.periods, ['2026-09-30', '2026-06-30']);
    expect(table.lines.map((l) => l.label), ['item 2']);
    expect(table.lines.single.amounts['2026-09-30'], 7e9);
  });

  test('formats billions but keeps per-share values', () {
    expect(formatStatementAmount(62669083327239), '62.669,1');
    expect(formatStatementAmount(2150), '2.150');
    expect(formatStatementAmount(null), '—');
  });
}
