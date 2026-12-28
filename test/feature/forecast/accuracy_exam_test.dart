import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/forecast/accuracy_exam.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

ExamRow _row(int horizon, String direction, int rows, List<double> moves) =>
    ExamRow.fromJson({
      'horizon': horizon,
      'direction': direction,
      'rows': rows,
      'up': moves[0],
      'flat': moves[1],
      'down': moves[2],
      'mae': 2.0,
      'naiveMae': horizon == 1 ? 2.1 : 1.0,
    });

void main() {
  testWidgets('weighs the hit rate by how often each call was made', (
    tester,
  ) async {
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SingleChildScrollView(
          child: ExamSection(
            exam: [
              _row(1, 'UP', 100, [40, 30, 30]),
              _row(1, 'FLAT', 300, [20, 60, 20]),
              _row(7, 'UP', 10, [32, 29, 39]),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // (100×40 + 300×60) / 400 = 55; luôn nói đi ngang: (100×30 + 300×60) / 400 = 52,5.
    expect(find.text('Đúng hướng 55 trên 100 lần'), findsOneWidget);
    expect(find.text('53%'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.textContaining('400 lần đoán'), findsOneWidget);
    expect(find.text('AI nói “Tăng”: đúng 40 trên 100 lần'), findsOneWidget);
    expect(find.textContaining('Hai cách ngang nhau'), findsOneWidget);

    await tester.tap(find.text('Sau 7 phiên'));
    await tester.pumpAndSettle();
    expect(find.text('Đúng hướng 32 trên 100 lần'), findsOneWidget);
    expect(find.textContaining('AI đoán giá kém hơn'), findsOneWidget);
  });
}
