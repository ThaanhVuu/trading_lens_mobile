import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/forecast/accuracy_exam.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// AI đoán đúng bao nhiêu: bài thi 2026, dự báo đã công bố và kết quả thử 2021–2025.
class ForecastAccuracyScreen extends StatefulWidget {
  const ForecastAccuracyScreen({
    super.key,
    required this.market,
    required this.repository,
    this.ranking,
  });

  final String market;
  final ForecastRepository repository;

  /// Có thì hiện thêm kết quả của bảng xếp hạng cổ phiếu.
  final RankingRepository? ranking;

  @override
  State<ForecastAccuracyScreen> createState() => _ForecastAccuracyScreenState();
}

class _ForecastAccuracyScreenState extends State<ForecastAccuracyScreen> {
  late Future<ForecastAccuracy> _accuracy = widget.repository.fetchAccuracy(
    widget.market,
  );

  String get _unit => widget.market == 'crypto'
      ? context.l10n.unitDay
      : context.l10n.unitSession;

  Map<String, String> get _models => {
    'lgbm': context.l10n.methodModel,
    'naive': context.l10n.methodNaive,
    'ma': context.l10n.methodMa,
  };

  static String _pct(double? v) =>
      v == null ? '—' : '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(context.l10n.accuracyTitle),
      ),
      child: SafeArea(
        child: FutureBuilder<ForecastAccuracy>(
          future: _accuracy,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.screenH),
                child: NeuSkeleton(height: 280),
              );
            }
            if (snapshot.hasError) {
              return NeuErrorView(
                message: context.l10n.accuracyLoadFailed,
                onRetry: () => setState(() {
                  _accuracy = widget.repository.fetchAccuracy(widget.market);
                }),
              );
            }
            return _content(context, snapshot.data!);
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ForecastAccuracy data) {
    final text = AppTextStyles.caption.copyWith(
      color: context.palette.textPrimary,
    );
    final secondary = text.copyWith(color: context.palette.textSecondary);
    final keys = <(String, int)>{
      for (final r in data.backtest) (r.group, r.horizon),
    };

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      children: [
        // Vài lần đoán chưa nói lên điều gì (tiền số mới có dự báo vài ngày).
        if (data.exam.fold(0, (sum, r) => sum + r.rows) >= 1000) ...[
          Text(context.l10n.examIntro, style: secondary),
          const SizedBox(height: AppSpacing.md),
          ExamSection(exam: data.exam),
          const SizedBox(height: AppSpacing.md),
        ],
        if (widget.ranking case final ranking?
            when widget.market == 'stock') ...[
          RankingExamCard(repository: ranking),
          const SizedBox(height: AppSpacing.md),
        ],
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.accuracyPublished, style: text),
              const SizedBox(height: AppSpacing.xs),
              if (data.live.isEmpty)
                Text(context.l10n.accuracyNone, style: secondary),
              for (final r in data.live)
                Text(
                  context.l10n.accuracyLine(
                    r.horizon,
                    _unit,
                    '${r.hitRate?.round() ?? '—'}',
                    r.rows,
                  ),
                  style: text,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          context.l10n.accuracyBacktestTitle,
          style: AppTextStyles.headline.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(context.l10n.accuracyIntro, style: secondary),
        for (final (group, horizon) in keys) ...[
          const SizedBox(height: AppSpacing.md),
          NeuSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('$group · $horizon $_unit', style: text),
                const SizedBox(height: AppSpacing.xs),
                _line(
                  '',
                  horizon == 30
                      ? context.l10n.accuracyInRange
                      : context.l10n.accuracyHit,
                  horizon == 30 ? '' : context.l10n.accuracyError,
                  secondary,
                ),
                for (final r in data.backtest.where(
                  (r) => r.group == group && r.horizon == horizon,
                ))
                  _line(
                    _models[r.model] ?? r.model,
                    _pct(horizon == 30 ? r.coverage : r.directionAcc),
                    horizon == 30 ? '' : _pct(r.mae),
                    text,
                  ),
                if (horizon == 30)
                  Text(context.l10n.accuracyTarget, style: secondary),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(String name, String first, String second, TextStyle style) =>
      Row(
        children: [
          Expanded(flex: 4, child: Text(name, style: style)),
          Expanded(flex: 4, child: Text(first, style: style)),
          Expanded(flex: 3, child: Text(second, style: style)),
        ],
      );
}
