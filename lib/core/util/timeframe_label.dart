import 'package:byte_trading_mobile/l10n/app_localizations.dart';

/// Tên khung nến để đọc. Mã máy chủ `1m` và `1M` chỉ khác chữ hoa, dễ tưởng trùng.
String timeframeLabel(AppLocalizations l10n, String code) => switch (code) {
  '1m' => l10n.tfMinutes(1),
  '5m' => l10n.tfMinutes(5),
  '15m' => l10n.tfMinutes(15),
  '1h' => l10n.tfHour,
  '1D' => l10n.tfDay,
  '1W' => l10n.tfWeek,
  '1M' => l10n.tfMonth,
  _ => code,
};
