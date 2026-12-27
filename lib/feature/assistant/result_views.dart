import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

final _stockCode = RegExp(r'^(?=.*[A-Z])[A-Z0-9]{3}$');
final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

TextStyle _caption(BuildContext context) =>
    AppTextStyles.caption.copyWith(color: context.palette.textSecondary);

TextStyle _strong(BuildContext context) => AppTextStyles.label.copyWith(
  color: context.palette.textPrimary,
  fontWeight: FontWeight.w700,
);

Color _changeColor(BuildContext context, double? value) =>
    MarketFormat.colorFor(
      context.market,
      MarketFormat.resolveDirection(changePct: value ?? 0),
    );

class ResultTableView extends StatefulWidget {
  const ResultTableView(this.table, {super.key});

  final ResultTable table;

  @override
  State<ResultTableView> createState() => _ResultTableViewState();
}

class _ResultTableViewState extends State<ResultTableView> {
  bool _showSql = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final table = widget.table;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(table.title, style: _strong(context)),
        const SizedBox(height: AppSpacing.sm),
        if (table.rows.isEmpty)
          Text(l10n.assistantNoRows, style: _caption(context))
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const _CappedColumnWidth(),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    for (final (i, column) in table.columns.indexed)
                      _cell(
                        Text(
                          column,
                          style: _caption(context),
                          textAlign: _align(i),
                        ),
                      ),
                  ],
                ),
                for (final row in table.rows)
                  TableRow(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: palette.textSecondary.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    children: [
                      for (final (i, value) in row.indexed)
                        _cell(_value(context, value, _align(i))),
                    ],
                  ),
              ],
            ),
          ),
        if (table.truncated)
          Text(
            l10n.assistantMoreRows(table.rows.length),
            style: _caption(context),
          ),
        if (table.mixedPeriods)
          Text(l10n.assistantPeriods, style: _caption(context)),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => setState(() => _showSql = !_showSql),
          child: Text(
            l10n.assistantSql,
            style: AppTextStyles.caption.copyWith(color: palette.accent),
          ),
        ),
        if (_showSql) Text(table.sql, style: _caption(context)),
      ],
    );
  }

  /// Cột số căn phải để dễ so sánh.
  TextAlign _align(int column) =>
      widget.table.rows.any((r) => column < r.length && r[column] is num)
      ? TextAlign.right
      : TextAlign.left;

  Widget _cell(Widget child) => Padding(
    padding: const EdgeInsets.fromLTRB(
      0,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.sm,
    ),
    child: child,
  );

  Widget _value(BuildContext context, Object? value, TextAlign align) {
    final palette = context.palette;
    final text = switch (value) {
      null => '—',
      final num n => MarketFormat.decimal(n, n == n.roundToDouble() ? 0 : 2),
      final String s when _isoDate.hasMatch(s) => MarketFormat.isoDate(s),
      _ => value.toString(),
    };
    if (value is String && _stockCode.hasMatch(value)) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/stocks/$value'),
        child: Text(
          value,
          style: _strong(context).copyWith(color: palette.accent),
        ),
      );
    }
    return Text(
      text,
      textAlign: align,
      style: AppTextStyles.label.copyWith(color: palette.textPrimary),
    );
  }
}

/// Rộng vừa nội dung, chữ dài thì xuống dòng.
class _CappedColumnWidth extends IntrinsicColumnWidth {
  const _CappedColumnWidth();

  static const _max = 150.0;

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) {
    final width = super.maxIntrinsicWidth(cells, containerWidth);
    final min = minIntrinsicWidth(cells, containerWidth);
    return width > _max ? (min > _max ? min : _max) : width;
  }
}

class SignalStudyView extends StatelessWidget {
  const SignalStudyView(this.study, {super.key});

  final SignalStudy study;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final (verdict, color) = switch (study.verdict) {
      StudyVerdict.tooFew => (l10n.studyVerdictFew, palette.textSecondary),
      StudyVerdict.noClearEdge => (
        l10n.studyVerdictNone,
        palette.textSecondary,
      ),
      StudyVerdict.better => (
        l10n.studyVerdictBetter,
        _changeColor(context, 1),
      ),
      StudyVerdict.worse => (l10n.studyVerdictWorse, _changeColor(context, -1)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(verdict, style: _strong(context).copyWith(color: color)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${study.symbols.isEmpty ? l10n.studyScope : study.symbols.join(', ')}. '
          '${l10n.studyRule(study.conditions.join(' + '), study.holdSessions)}',
          style: _caption(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        _row(context, l10n.studyTrades, MarketFormat.decimal(study.trades, 0)),
        if (study.trades > 0) ...[
          _row(context, l10n.studyAverage, _pct(study.avgPct)),
          _row(context, l10n.studyAfterCost, _pct(study.avgAfterCostPct)),
          _row(context, l10n.studyBaseline, _pct(study.baselineAvgPct)),
          _row(context, l10n.studyIndex, _pct(study.indexAvgPct)),
          _row(
            context,
            l10n.studyWinRate,
            '${MarketFormat.decimal(study.winRatePct, 1)} % '
            '(${l10n.studyBaseline.toLowerCase()}: '
            '${MarketFormat.decimal(study.baselineWinRatePct, 1)} %)',
          ),
          _row(
            context,
            l10n.studyRange,
            '${_pct(study.bestPct)} / ${_pct(study.worstPct)}',
          ),
          const SizedBox(height: AppSpacing.md),
          _BarList(
            title: l10n.studyYears,
            bars: [
              for (final y in study.years)
                (label: '${y.year}', value: y.avgPct, note: '${y.trades}×'),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.studyNote, style: _caption(context)),
      ],
    );
  }

  static String _pct(double? value) =>
      value == null ? '—' : MarketFormat.signedPct(value);

  Widget _row(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: _caption(context))),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(
              color: context.palette.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class MonthStatsView extends StatelessWidget {
  const MonthStatsView(this.stats, {super.key});

  final MonthStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: _BarList(
        title: stats.symbol,
        bars: [
          for (final m in stats.months)
            (
              label: l10n.studyMonth(m.month),
              value: m.avgPct,
              note: l10n.studyMonthUp(m.up, m.years),
            ),
        ],
      ),
    );
  }
}

/// Mỗi dòng một thanh: âm sang trái, dương sang phải vạch giữa.
class _BarList extends StatelessWidget {
  const _BarList({required this.title, required this.bars});

  final String title;
  final List<({String label, double? value, String note})> bars;

  @override
  Widget build(BuildContext context) {
    final largest = bars.fold<double>(
      0,
      (max, b) => (b.value?.abs() ?? 0) > max ? b.value!.abs() : max,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: _strong(context)),
        const SizedBox(height: AppSpacing.xs),
        for (final bar in bars)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(bar.label, style: _caption(context)),
                ),
                Expanded(flex: 4, child: _bar(context, bar.value, largest)),
                Expanded(
                  flex: 3,
                  child: Text(
                    bar.value == null ? '—' : MarketFormat.signedPct(bar.value),
                    textAlign: TextAlign.right,
                    style: AppTextStyles.caption.copyWith(
                      color: _changeColor(context, bar.value),
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    bar.note,
                    textAlign: TextAlign.right,
                    style: _caption(context),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _bar(BuildContext context, double? value, double largest) {
    final share = largest == 0 ? 0.0 : (value ?? 0).abs() / largest;
    Widget half(bool positive) => Expanded(
      child: Align(
        alignment: positive ? Alignment.centerLeft : Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: (value ?? 0) != 0 && (value! > 0) == positive
              ? share
              : 0,
          child: SizedBox(
            height: 8,
            child: ColoredBox(color: _changeColor(context, value)),
          ),
        ),
      ),
    );
    return Row(
      children: [
        half(false),
        Container(width: 1, height: 14, color: context.palette.textSecondary),
        half(true),
      ],
    );
  }
}
