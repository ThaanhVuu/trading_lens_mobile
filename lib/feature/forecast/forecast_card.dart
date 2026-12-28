import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Dự báo 1, 3, 7 bước và khoảng giá 30 bước của một mã.
class ForecastCard extends StatefulWidget {
  const ForecastCard({
    super.key,
    required this.code,
    required this.repository,
    this.crypto = false,
  });

  final String code;
  final ForecastRepository repository;
  final bool crypto;

  @override
  State<ForecastCard> createState() => _ForecastCardState();
}

class _ForecastCardState extends State<ForecastCard>
    with AutomaticKeepAliveClientMixin {
  /// Cuộn khỏi màn hình rồi quay lại không phải tải lại.
  @override
  bool get wantKeepAlive => true;

  late Future<Forecast> _forecast = widget.repository.fetchForecast(
    widget.code,
  );

  String get _unit =>
      widget.crypto ? context.l10n.unitDay : context.l10n.unitSession;

  String _price(double? v) =>
      widget.crypto ? MarketFormat.usdt(v) : MarketFormat.price(v);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = context.palette;
    final secondary = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );

    return NeuSectionCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: FutureBuilder<Forecast>(
        future: _forecast,
        builder: (context, snapshot) {
          final Widget body;
          if (snapshot.connectionState != ConnectionState.done) {
            body = const NeuSkeleton(height: 96);
          } else if (snapshot.error case ApiException(:final l10nKey)
              when isPlanError(l10nKey)) {
            body = ApiErrorView(errorKey: l10nKey);
          } else if (snapshot.hasError) {
            body = CupertinoButton(
              onPressed: () => setState(() {
                _forecast = widget.repository.fetchForecast(widget.code);
              }),
              child: Text(context.l10n.forecastRetry),
            );
          } else if (snapshot.data!.items.isEmpty) {
            body = Text(context.l10n.forecastNone, style: secondary);
          } else {
            body = _content(context, snapshot.data!, secondary);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                context.l10n.forecastTitle,
                terms: const [MarketTerm.forecast],
              ),
              body,
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, Forecast f, TextStyle secondary) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (f.stale)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              context.l10n.forecastStale,
              style: AppTextStyles.caption.copyWith(color: palette.accent),
            ),
          ),
        for (final item in f.items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: item.direction == null
                ? _range(item, secondary)
                : _direction(context, item, secondary),
          ),
        Text(
          context.l10n.forecastMeta(
            f.model ?? '',
            MarketFormat.date(f.baseDate),
            MarketFormat.dateTime(f.createdAt),
          ),
          style: secondary,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(context.l10n.forecastDisclaimer, style: secondary),
        CupertinoButton(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          onPressed: () => context.push(
            '/forecast-accuracy?market=${widget.crypto ? 'crypto' : 'stock'}',
          ),
          child: Text(
            context.l10n.forecastHistory,
            style: AppTextStyles.label.copyWith(color: palette.accent),
          ),
        ),
      ],
    );
  }

  Widget _direction(
    BuildContext context,
    ForecastItem item,
    TextStyle secondary,
  ) {
    final (label, direction) = switch (item.direction) {
      'UP' => (context.l10n.forecastUp, PriceDirection.up),
      'DOWN' => (context.l10n.forecastDown, PriceDirection.down),
      _ => (context.l10n.forecastFlat, PriceDirection.ref),
    };
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text('${item.horizon} $_unit', style: secondary),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: MarketFormat.colorFor(context.market, direction),
                ),
              ),
              Text(
                '${context.l10n.forecastEstimate(_price(item.price))}'
                '(${MarketFormat.signedPct(item.changePct)})',
                style: secondary,
              ),
            ],
          ),
        ),
        Text(
          context.l10n.forecastConfidence('${item.confidence?.round() ?? '—'}'),
          style: AppTextStyles.labelNumber.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _range(ForecastItem item, TextStyle secondary) => Row(
    children: [
      SizedBox(
        width: 64,
        child: Text('${item.horizon} $_unit', style: secondary),
      ),
      Expanded(
        child: Text(
          context.l10n.forecastRange(_price(item.low), _price(item.high)),
          style: AppTextStyles.labelNumber.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      ),
    ],
  );
}
