import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/overview/economy_card.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  EconomicIndicator indicator(String code, Map<String, double> points) =>
      EconomicIndicator(
        code: code,
        points: [
          for (final e in points.entries)
            EconomicPoint(
              period: DateTime.parse(e.key),
              value: e.value,
              quote: 'câu gốc $code',
            ),
        ],
      );

  final indicators = [
    indicator('GDP', {'2026-09-01': 9.95, '2026-06-01': 8.39}),
    indicator('CPI', {'2026-11-01': 3.14, '2026-10-01': 3.5}),
    indicator('TRADE_BALANCE', {'2026-11-01': 4.24, '2026-10-01': -1.2}),
  ];

  Future<void> pump(WidgetTester tester, DateTime release) async {
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: EconomyCard(indicators: indicators, releaseDate: release),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('puts the released figure next to the previous one', (
    tester,
  ) async {
    await pump(tester, DateTime(2026, 12, 3));

    expect(find.text('+3,14%'), findsOneWidget);
    expect(find.text('+3,50%'), findsOneWidget);
    expect(find.text('Dư 4,24 tỷ USD'), findsOneWidget);
    expect(find.text('Thiếu 1,20 tỷ USD'), findsOneWidget);
    // Tháng 11 không có GDP quý.
    expect(find.text('Tăng trưởng GDP (quý)'), findsNothing);

    await tester.tap(find.text('Lạm phát (CPI)'));
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo viết: “câu gốc CPI”'), findsOneWidget);
  });

  testWidgets('an upcoming quarter report shows only what came before', (
    tester,
  ) async {
    await pump(tester, DateTime(2027, 1, 6));

    expect(find.text('Chưa công bố'), findsNWidgets(3));
    expect(find.text('+9,95%'), findsOneWidget);
    expect(find.text('+3,14%'), findsOneWidget);
  });
}
