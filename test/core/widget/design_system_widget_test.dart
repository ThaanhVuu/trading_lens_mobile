import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleBars = List.generate(
    24,
    (i) => ChartBar(
      time: DateTime(2026, 12, i + 1),
      open: 130000 + i * 200.0,
      high: 131000 + i * 200.0,
      low: 129500 + i * 200.0,
      close: 130500 + i * 200.0,
      volume: 100000 + i * 5000,
    ),
  );

  for (final brightness in [Brightness.dark, Brightness.light]) {
    testWidgets('Core design kit renders cleanly in ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          theme: AppTheme.theme(brightness: brightness),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CupertinoPageScaffold(
            child: ListView(
              children: [
                const SymbolTile(
                  code: 'FPT',
                  subtitle: 'FPT Corp',
                  exchange: 'HOSE',
                  price: 138500,
                  reference: 135200,
                  changePct: 2.44,
                  volume: 6842100,
                ),
                const ChangeChip(changePct: -1.73),
                CandleChart(bars: sampleBars, referencePrice: 135200),
                const DisclaimerFooter(),
              ],
            ),
          ),
        ),
      );

      expect(find.text('FPT'), findsOneWidget);
      expect(find.textContaining('Chỉ mang tính tham khảo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
