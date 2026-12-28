import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/pinned_column_table.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/overview/economic_item.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Con số của một dòng trong lịch công bố: số chính, câu trong báo cáo, bảng đủ.
class EconomicItemScreen extends StatefulWidget {
  const EconomicItemScreen({
    super.key,
    required this.title,
    required this.releaseDate,
    this.repository,
  });

  final String title;

  /// `yyyy-MM-dd`.
  final String releaseDate;
  final OverviewRepository? repository;

  @override
  State<EconomicItemScreen> createState() => _EconomicItemScreenState();
}

class _EconomicItemScreenState extends State<EconomicItemScreen> {
  EconomicItem? _item;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final item = await (widget.repository ?? getIt<OverviewRepository>())
          .fetchCalendarItem(widget.releaseDate, widget.title);
      if (mounted) setState(() => _item = item);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final item = _item;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.econItemScreen),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              widget.title,
              style: AppTextStyles.title.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_errorKey != null)
              NeuErrorView(message: l10n.apiError(_errorKey!), onRetry: _load)
            else if (item == null)
              const NeuSkeleton(height: 320)
            else
              ..._content(item),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(EconomicItem item) {
    final l10n = context.l10n;
    final palette = context.palette;
    final body = AppTextStyles.body.copyWith(color: palette.textPrimary);
    final caption = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final heading = AppTextStyles.headline.copyWith(color: palette.textPrimary);
    final empty = item.sentences.isEmpty && item.tables.isEmpty;
    final main = item.tables.firstOrNull;
    // Nhiều dòng cùng ứng thì xem trong bảng, tóm tắt chỉ thêm dài.
    final key = main == null
        ? const <EconomicRow>[]
        : main.rows.where((r) => r.highlight).take(2).toList();

    return [
      if (empty)
        NeuSectionCard(child: Text(l10n.econItemNone, style: body))
      else ...[
        if (item.pending) ...[
          NeuSectionCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(CupertinoIcons.clock, size: 20, color: palette.accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.econItemPending(
                      MarketFormat.isoDate(widget.releaseDate),
                      _period(item.period),
                    ),
                    style: body,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(
          l10n.econItemReleased(
            _period(item.period),
            MarketFormat.isoDate(item.releasedOn),
          ),
          style: caption,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      for (final row in key) ...[
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(row.label, style: heading),
              for (final (i, column) in main!.columns.indexed)
                if (i < row.values.length && row.values[i] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(column.name, style: caption),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 2,
                          child: Text(
                            economicValue(row.values[i], column, main.unit),
                            textAlign: TextAlign.end,
                            style: AppTextStyles.bodyNumber.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (item.sentences.isNotEmpty) ...[
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.econItemReport, style: heading),
              for (final sentence in item.sentences)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(sentence, style: body),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      for (final table in item.tables) ...[
        NeuSectionCard(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(table.title, style: heading),
              ),
              PinnedColumnTable(
                corner: table.unit,
                columns: [for (final c in table.columns) c.name],
                columnWidth: 112,
                headerHeight: 88,
                rows: [
                  for (final row in table.rows)
                    PinnedTableRow(
                      label: row.label,
                      indent: row.indent,
                      strong: row.highlight,
                      cells: [
                        for (final (i, value) in row.values.indexed)
                          economicValue(value, table.columns[i]),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (!empty) Text(l10n.econItemNote, style: caption),
      CupertinoButton(
        onPressed: () async {
          final uri = Uri.tryParse(item.source);
          if (uri == null || !uri.hasScheme) return;
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        },
        child: Text(
          l10n.econItemOpen(_period(item.period)),
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: palette.accent),
        ),
      ),
    ];
  }

  String _period(DateTime? period) {
    if (period == null) return '—';
    if (period.month % 3 != 0) {
      return context.l10n.econPeriodMonth(period.month, '${period.year}');
    }
    return context.l10n.econPeriodQuarter(
      const ['I', 'II', 'III', 'IV'][period.month ~/ 3 - 1],
      '${period.year}',
    );
  }
}

/// [unit] chỉ gắn vào số tuyệt đối; cột đã ghi đơn vị trong tên thì thôi.
String economicValue(double? value, EconomicColumn column, [String unit = '']) {
  if (value == null) return '—';
  final digits = value == value.roundToDouble() ? 0 : 2;
  if (column.growth) {
    return '${value > 0 ? '+' : ''}${MarketFormat.decimal(value, digits)}%';
  }
  final number = MarketFormat.decimal(value, value.abs() >= 1000 ? 0 : digits);
  // "Nghìn tấn; Triệu USD" là hai đơn vị cho hai loại cột, không gắn bừa được.
  return unit.isEmpty || unit.contains(';') || column.name.contains('(')
      ? number
      : '$number ${unit.toLowerCase().replaceAll('usd', 'USD')}';
}
