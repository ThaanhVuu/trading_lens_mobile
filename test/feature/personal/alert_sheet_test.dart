import 'package:byte_trading_mobile/feature/personal/alert_text.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads extra conditions and describes them', () {
    final alert = PriceAlert.fromJson(const {
      'symbol': 'FPT',
      'metric': 'RSI',
      'operator': 'LT',
      'threshold': 30,
      'extra': [
        {'metric': 'VOLUME_RATIO', 'operator': 'GTE', 'threshold': 1.5},
        {'metric': 'NEWS', 'operator': 'GTE', 'threshold': 1},
      ],
    });
    final l10n = lookupAppLocalizations(const Locale('vi'));
    expect(alert.extra.map((c) => alertConditionText(l10n, c)), [
      'KL / TB 20 phiên ≥ 1,50',
      'Có tin mới',
    ]);
  });
}
