import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/overview/economic_item.dart';
import 'package:byte_trading_mobile/feature/overview/economic_item_screen.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements OverviewRepository {
  _Repo(this.json);

  final Map<String, dynamic> json;

  @override
  Future<EconomicItem> fetchCalendarItem(String date, String title) async =>
      EconomicItem.fromJson(json);
}

void main() {
  Future<void> pump(WidgetTester tester, Map<String, dynamic> json) async {
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: EconomicItemScreen(
          title: 'Doanh thu bán lẻ hàng hóa quý IV và năm 2026',
          releaseDate: '2027-01-03',
          repository: _Repo(json),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says the quarter is not out and shows the previous one', (
    tester,
  ) async {
    await pump(tester, {
      'period': '2026-09-01',
      'releasedOn': '2026-10-03',
      'source': 'https://nso.test',
      'pending': true,
      'sentences': <String>[],
      'tables': [
        {
          'title': 'Tổng mức bán lẻ',
          'unit': 'Tỷ đồng',
          'columns': [
            {'name': 'Quý III', 'growth': false},
            {'name': 'So với cùng kỳ', 'growth': true},
          ],
          'rows': [
            {
              'label': 'Bán lẻ hàng hóa',
              'indent': 1,
              'highlight': true,
              'values': [1522738.93, 13.36],
            },
            {
              'label': 'Dịch vụ khác',
              'indent': 1,
              'highlight': false,
              'values': [221077.12, null],
            },
          ],
        },
      ],
    });

    expect(find.textContaining('dự kiến công bố ngày 03/01/2027'), findsOne);
    expect(
      find.text('Số liệu quý III/2026, công bố ngày 03/10/2026'),
      findsOne,
    );
    expect(find.text('1.522.739 tỷ đồng'), findsOne);
    // Một lần ở phần tóm tắt, một lần trong bảng.
    expect(find.text('+13,36%'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('admits when the report has no such figure', (tester) async {
    await pump(tester, {
      'period': '2026-11-01',
      'releasedOn': '2026-12-03',
      'source': 'https://nso.test',
      'pending': true,
      'sentences': <String>[],
      'tables': <Object>[],
    });

    expect(find.textContaining('không có số này'), findsOne);
    expect(find.textContaining('Kỳ này chưa có số'), findsNothing);
  });

  test('units go only where they are certain', () {
    const amount = EconomicColumn('Quý III');
    expect(economicValue(8.5, amount, 'Triệu USD'), '8,50 triệu USD');
    expect(economicValue(59477.4, amount, 'Nghìn tấn; Triệu USD'), '59.477');
    expect(
      economicValue(75.33, const EconomicColumn('Cơ cấu (%)'), 'Tỷ đồng'),
      '75,33',
    );
  });
}
