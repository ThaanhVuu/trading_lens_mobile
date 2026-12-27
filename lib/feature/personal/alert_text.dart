import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';

const alertMetrics = [
  'PRICE',
  'CHANGE_PCT',
  'VOLUME',
  'VOLUME_RATIO',
  'RSI',
  'MACD_CROSS_UP',
  'MACD_CROSS_DOWN',
  'NEWS',
];

String alertMetricLabel(AppLocalizations l10n, String metric) =>
    switch (metric) {
      'PRICE' => l10n.alertMetricPrice,
      'CHANGE_PCT' => l10n.alertMetricChange,
      'VOLUME' => l10n.alertMetricVolume,
      'VOLUME_RATIO' => l10n.alertMetricVolumeRatio,
      'RSI' => l10n.alertMetricRsi,
      'MACD_CROSS_UP' => l10n.alertMetricMacdUp,
      'MACD_CROSS_DOWN' => l10n.alertMetricMacdDown,
      'NEWS' => l10n.alertMetricNews,
      _ => metric,
    };

/// "Giá ≥ 50.000", kèm số thực tế nếu đã kích hoạt.
String alertConditionText(AppLocalizations l10n, AlertCondition c) {
  final label = alertMetricLabel(l10n, c.metric);
  if (AlertCondition.isEvent(c.metric)) return label;
  String number(double v) =>
      MarketFormat.decimal(v, v == v.roundToDouble() ? 0 : 2);
  final text =
      '$label ${alertOperatorSymbol(c.operator)} ${number(c.threshold)}';
  final observed = c.observed;
  return observed == null
      ? text
      : '$text (${l10n.actualValue}: ${number(observed)})';
}
