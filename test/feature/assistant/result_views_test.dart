import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:byte_trading_mobile/feature/assistant/result_views.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final sample = AssistantAnswer.fromJson({
  'table': {
    'title': 'P/E thấp, ROE cao',
    'columns': ['Mã', 'Tên', 'P/E', 'Ngày'],
    'rows': [
      ['HPG', 'Công ty Cổ phần Tập đoàn Hòa Phát', 5.64, '2026-12-25'],
      ['FPT', null, 9, '2026-12-25'],
    ],
    'truncated': true,
    'mixedPeriods': true,
    'sql': 'select symbol from stock',
  },
  'study': {
    'title': 'RSI',
    'symbols': <String>[],
    'conditions': ['RSI(14) < 30'],
    'holdSessions': 20,
    'result': {
      'trades': 3590,
      'avgPct': 0.59,
      'avgAfterCostPct': 0.19,
      'winRatePct': 53.15,
      'bestPct': 226.84,
      'worstPct': -78.95,
      'baselineAvgPct': 0.66,
      'baselineWinRatePct': 48.7,
      'indexAvgPct': 0.77,
      'verdict': 'NO_CLEAR_EDGE',
      'years': [
        {'year': 2021, 'trades': 281, 'avgPct': 8.04},
        {'year': 2022, 'trades': 792, 'avgPct': -4.12},
      ],
    },
  },
  'months': {
    'symbol': 'VNINDEX',
    'months': [
      {'month': 1, 'years': 10, 'up': 6, 'avgPct': 2.73},
      {'month': 2, 'years': 0, 'up': 0, 'avgPct': null},
    ],
  },
});

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  CupertinoApp(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: SingleChildScrollView(child: child),
  ),
);

void main() {
  testWidgets('table formats cells and reveals the query', (tester) async {
    await _pump(tester, ResultTableView(sample.table!));
    expect(find.text('5,64'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('25/12/2026'), findsNWidgets(2));
    expect(find.text('Chỉ hiện 2 dòng đầu.'), findsOneWidget);
    expect(find.textContaining('báo cáo năm gần nhất'), findsOneWidget);
    expect(find.text('select symbol from stock'), findsNothing);
    await tester.tap(find.text('Xem câu truy vấn'));
    await tester.pump();
    expect(find.text('select symbol from stock'), findsOneWidget);
  });

  testWidgets('study and months fit a small screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(
      tester,
      Column(
        children: [
          SignalStudyView(sample.study!),
          MonthStatsView(sample.months!),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Không khác biệt rõ ràng'), findsOneWidget);
    expect(find.text('3.590'), findsOneWidget);
    expect(find.text('tăng 6/10 năm'), findsOneWidget);
  });

  testWidgets('study without any case hides the figures', (tester) async {
    await _pump(
      tester,
      SignalStudyView(
        SignalStudy.fromJson({
          'symbols': ['FPT'],
          'conditions': ['%1D < -50'],
          'holdSessions': 20,
          'result': {'trades': 0, 'verdict': 'TOO_FEW', 'years': <Object>[]},
        }),
      ),
    );
    expect(find.text('Quá ít lần để kết luận'), findsOneWidget);
    expect(find.text('Tỷ lệ có lãi'), findsNothing);
  });
}
