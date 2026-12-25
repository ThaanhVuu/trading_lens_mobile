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

  String get _unit => widget.crypto ? 'ngày' : 'phiên';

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
      child: FutureBuilder<Forecast>(
        future: _forecast,
        builder: (context, snapshot) {
          final Widget body;
          if (snapshot.connectionState != ConnectionState.done) {
            body = const NeuSkeleton(height: 96);
          } else if (snapshot.hasError) {
            body = CupertinoButton(
              onPressed: () => setState(() {
                _forecast = widget.repository.fetchForecast(widget.code);
              }),
              child: const Text('Không tải được dự báo. Thử lại'),
            );
          } else if (snapshot.data!.items.isEmpty) {
            body = Text('Chưa có dự báo cho mã này.', style: secondary);
          } else {
            body = _content(context, snapshot.data!, secondary);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Dự báo giá',
                style: AppTextStyles.label.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.sm),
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
              'Dự báo cũ: đã có giá mới hơn ngày dự báo.',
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
          '${f.model} · từ giá đóng cửa ${MarketFormat.date(f.baseDate)}'
          ' · tạo ${MarketFormat.dateTime(f.createdAt)}',
          style: secondary,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Chỉ để tham khảo, không phải khuyến nghị đầu tư. Giá ước tính sai '
          'số ngang với việc đoán giá giữ nguyên.',
          style: secondary,
        ),
        CupertinoButton(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          onPressed: () => context.push(
            '/forecast-accuracy?market=${widget.crypto ? 'crypto' : 'stock'}',
          ),
          child: const Text('Độ chính xác lịch sử'),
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
      'UP' => ('▲ Tăng', PriceDirection.up),
      'DOWN' => ('▼ Giảm', PriceDirection.down),
      _ => ('Đi ngang', PriceDirection.ref),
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
                'ước tính ${_price(item.price)} '
                '(${MarketFormat.signedPct(item.changePct)})',
                style: secondary,
              ),
            ],
          ),
        ),
        Text(
          'tin cậy ${item.confidence?.round() ?? '—'}%',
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
          'khoảng ${_price(item.low)} – ${_price(item.high)}',
          style: AppTextStyles.labelNumber.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      ),
    ],
  );
}
