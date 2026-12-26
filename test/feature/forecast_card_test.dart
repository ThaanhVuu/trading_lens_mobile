import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_card.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends ForecastRepository {
  _Repo(this.json) : super(Dio());

  final Map<String, dynamic> json;

  @override
  Future<Forecast> fetchForecast(String code) async => Forecast.fromJson(json);
}

void main() {
  Future<void> pump(WidgetTester tester, Map<String, dynamic> json) async {
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ForecastCard(code: 'HPG', repository: _Repo(json)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows direction, confidence and the 30 step range', (
    tester,
  ) async {
    await pump(tester, {
      'model': 'LightGBM',
      'baseDate': '2026-12-24',
      'stale': true,
      'items': [
        {
          'horizon': 1,
          'direction': 'UP',
          'confidence': 50.3,
          'price': 18410.0,
          'changePct': 0.6,
        },
        {'horizon': 30, 'low': 14506.0, 'high': 19688.0},
      ],
    });

    expect(find.text('▲ Tăng'), findsOneWidget);
    expect(find.text('tin cậy 50%'), findsOneWidget);
    expect(find.textContaining('khoảng 14.506'), findsOneWidget);
    expect(find.textContaining('Dự báo cũ'), findsOneWidget);
    expect(find.textContaining('không phải khuyến nghị'), findsOneWidget);
  });

  testWidgets('says so when there is no forecast', (tester) async {
    await pump(tester, {'items': <Object>[]});

    expect(find.text('Chưa có dự báo cho mã này.'), findsOneWidget);
  });
}
