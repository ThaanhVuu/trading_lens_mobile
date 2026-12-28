import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/pinned_column_table.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

enum StatementKind { balance, income, cashflow }

/// Mã mẫu biểu của nguồn: thường, chứng khoán, ngân hàng... Dùng mã vì một số
/// chỉ tiêu không có tên loại báo cáo.
StatementKind? statementKindOf(int model) => switch (model) {
  1 || 89 || 101 => StatementKind.balance,
  2 || 90 || 102 => StatementKind.income,
  3 || 91 || 103 => StatementKind.cashflow,
  _ => switch (model % 100) {
    1 => StatementKind.balance,
    2 => StatementKind.income,
    3 => StatementKind.cashflow,
    _ => null,
  },
};

/// Một báo cáo dạng bảng: các kỳ (mới nhất trước) và từng chỉ tiêu theo kỳ.
class StatementTable {
  StatementTable(List<StatementRow> rows, StatementKind kind) {
    final dates = <String>{};
    final byItem = <int, Map<String, double>>{};
    final names = <int, String>{};
    for (final r in rows) {
      if (statementKindOf(r.model) != kind || r.label.isEmpty) continue;
      dates.add(r.fiscalDate);
      names[r.item] = r.label;
      final amount = r.amount;
      if (amount != null) (byItem[r.item] ??= {})[r.fiscalDate] = amount;
    }
    periods = dates.toList()..sort((a, b) => b.compareTo(a));
    lines = [
      for (final item in names.keys.toList()..sort())
        // Chỉ tiêu bằng 0 ở mọi kỳ chỉ làm bảng dài thêm.
        if (byItem[item]?.values.any((v) => v != 0) ?? false)
          (label: names[item]!, amounts: byItem[item]!),
    ];
  }

  late final List<String> periods;
  late final List<({String label, Map<String, double> amounts})> lines;
}

/// Số tiền theo tỷ đồng; số nhỏ (như lãi trên cổ phiếu) giữ nguyên đơn vị đồng.
String formatStatementAmount(double? value) {
  if (value == null) return '—';
  if (value != 0 && value.abs() < 1e6) {
    return NumberFormat('#,##0', 'vi_VN').format(value);
  }
  return NumberFormat('#,##0.0', 'vi_VN').format(value / 1e9);
}

String _periodLabel(String fiscalDate, bool quarterly) {
  final date = DateTime.tryParse(fiscalDate);
  if (date == null) return fiscalDate;
  return quarterly ? 'Q${(date.month + 2) ~/ 3}/${date.year}' : '${date.year}';
}

class FinancialTable extends StatefulWidget {
  const FinancialTable({
    super.key,
    required this.rows,
    required this.quarterly,
  });

  final List<StatementRow> rows;
  final bool quarterly;

  @override
  State<FinancialTable> createState() => _FinancialTableState();
}

class _FinancialTableState extends State<FinancialTable> {
  StatementKind _kind = StatementKind.income;

  @override
  Widget build(BuildContext context) {
    final table = StatementTable(widget.rows, _kind);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: NeuSegmentedGroove<StatementKind>(
            items: const [
              StatementKind.income,
              StatementKind.balance,
              StatementKind.cashflow,
            ],
            selected: _kind,
            onChanged: (k) => setState(() => _kind = k),
            labelBuilder: (k) => switch (k) {
              StatementKind.income => context.l10n.finIncome,
              StatementKind.balance => context.l10n.finBalance,
              StatementKind.cashflow => context.l10n.finCashflow,
            },
          ),
        ),
        if (table.lines.isEmpty)
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Text(context.l10n.finNone),
          )
        else
          PinnedColumnTable(
            corner: context.l10n.finUnit,
            columns: [
              for (final period in table.periods)
                _periodLabel(period, widget.quarterly),
            ],
            rows: [
              for (final line in table.lines)
                PinnedTableRow(
                  label: line.label,
                  cells: [
                    for (final period in table.periods)
                      formatStatementAmount(line.amounts[period]),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
