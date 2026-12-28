import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Đoán bừa một trong ba hướng thì đúng một phần ba.
const _randomHit = 100 / 3;

/// Kết quả bài thi 2026 của dự báo hướng giá, nói bằng số lần đúng trên 100 lần.
class ExamSection extends StatefulWidget {
  const ExamSection({super.key, required this.exam});

  final List<ExamRow> exam;

  @override
  State<ExamSection> createState() => _ExamSectionState();
}

class _ExamSectionState extends State<ExamSection> {
  late int _horizon = _horizons.first;

  List<int> get _horizons => {for (final r in widget.exam) r.horizon}.toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final market = context.market;
    final rows = widget.exam.where((r) => r.horizon == _horizon).toList();
    final hit = examAverage(rows, (r) => r.hit);
    final alwaysFlat = examAverage(rows, (r) => r.flat);
    final mae = examAverage(rows, (r) => r.mae);
    final naive = examAverage(rows, (r) => r.naiveMae);
    final total = rows.fold(0, (sum, r) => sum + r.rows);
    final note = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final heading = AppTextStyles.headline.copyWith(color: palette.textPrimary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuSegmentedGroove<int>(
          items: _horizons,
          selected: _horizon,
          onChanged: (h) => setState(() => _horizon = h),
          labelBuilder: (h) => l10n.examHorizon(h),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.examHeadline(hit.round()),
                style: AppTextStyles.title.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              _HitBar(l10n.examAi, hit, palette.accent),
              _HitBar(l10n.examAlwaysFlat, alwaysFlat, palette.textSecondary),
              _HitBar(l10n.examRandom, _randomHit, palette.textSecondary),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.examBasis(MarketFormat.decimal(total, 0)), style: note),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.examCallsTitle, style: heading),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.examCallsNote, style: note),
              for (final direction in const ['UP', 'FLAT', 'DOWN'])
                for (final row in rows.where((r) => r.direction == direction))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: _CallRow(row: row),
                  ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                children: [
                  for (final (label, color) in [
                    (l10n.examUp, market.fill.up),
                    (l10n.examFlat, market.fill.reference),
                    (l10n.examDown, market.fill.down),
                  ])
                    Text(
                      '■ $label',
                      style: AppTextStyles.caption.copyWith(color: color),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.examPriceTitle, style: heading),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.examPrice(
                  MarketFormat.decimal(mae),
                  MarketFormat.decimal(naive),
                ),
                style: AppTextStyles.body.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                // Chênh dưới một phần mười sai số thì coi như ngang nhau.
                (naive - mae).abs() < naive * 0.1
                    ? l10n.examPriceSame
                    : mae < naive
                    ? l10n.examPriceBetter
                    : l10n.examPriceWorse,
                style: note,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HitBar extends StatelessWidget {
  const _HitBar(this.label, this.value, this.color);

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = AppTextStyles.label.copyWith(color: palette.textPrimary);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: text)),
              Text(
                '${value.round()}%',
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _Bar([(value, color), (100 - value, palette.outline)]),
        ],
      ),
    );
  }
}

/// Một thanh chia theo tỷ lệ các phần.
class _Bar extends StatelessWidget {
  const _Bar(this.parts);

  final List<(double, Color)> parts;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: AppRadius.pillAll,
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            for (final (value, color) in parts)
              if (value > 0)
                Expanded(
                  flex: (value * 10).round(),
                  child: ColoredBox(
                    color: color,
                    child: const SizedBox.expand(),
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}

class _CallRow extends StatelessWidget {
  const _CallRow({required this.row});

  final ExamRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final market = context.market;
    final said = switch (row.direction) {
      'UP' => l10n.examUp,
      'DOWN' => l10n.examDown,
      _ => l10n.examFlat,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.examCall(said, row.hit.round()),
          style: AppTextStyles.label.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: l10n.examCallDetail(
            row.up.round(),
            row.flat.round(),
            row.down.round(),
          ),
          child: _Bar([
            (row.up, market.fill.up),
            (row.flat, market.fill.reference),
            (row.down, market.fill.down),
          ]),
        ),
      ],
    );
  }
}

/// Bảng xếp hạng: giả sử mua theo danh sách AI chọn suốt năm 2026.
class RankingExamCard extends StatefulWidget {
  const RankingExamCard({super.key, required this.repository});

  final RankingRepository repository;

  @override
  State<RankingExamCard> createState() => _RankingExamCardState();
}

class _RankingExamCardState extends State<RankingExamCard> {
  RankingModel? _model;
  List<CurvePoint> _curve = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final models = await widget.repository.models();
      final model = models.where((m) => m.primary).firstOrNull;
      if (model == null) return;
      final curve = await widget.repository.performance(model.id);
      if (mounted) {
        setState(() {
          _model = model;
          _curve = curve;
        });
      }
    } on Exception {
      // Phần phụ của trang: không tải được thì ẩn đi.
      return;
    }
  }

  static String _change(double equity) {
    final pct = (equity - 1) * 100;
    return '${pct < 0 ? '-' : '+'}${MarketFormat.decimal(pct.abs())}%';
  }

  @override
  Widget build(BuildContext context) {
    if (_model == null || _curve.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final palette = context.palette;
    final note = AppTextStyles.label.copyWith(color: palette.textSecondary);
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.examRankingTitle,
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.examRanking(
              _change(_curve.last.equity),
              _change(_curve.last.index),
            ),
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 120,
            child: EquityCurveChart(
              points: [for (final p in _curve) p.equity],
              compare: [for (final p in _curve) p.index],
              color: palette.accent,
              baseline: 1,
            ),
          ),
          Text(l10n.rankingChartLegend, style: note),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.examRankingNote, style: note),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => context.push(AppRouter.ranking),
            child: Text(
              l10n.examOpenRanking,
              style: AppTextStyles.label.copyWith(color: palette.accent),
            ),
          ),
        ],
      ),
    );
  }
}
