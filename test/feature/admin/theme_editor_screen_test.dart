import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/feature/admin/themes/theme_editor_screen.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends MarketRepository {
  _Repo() : super(Dio());

  final calls = <String>[];
  ApiException? error;

  @override
  Future<void> saveTheme({
    String? slug,
    required String label,
    required List<String> symbols,
    required String source,
    required String sourceName,
  }) async {
    if (error case final e?) throw e;
    calls.add('save $slug $label ${symbols.join(',')} $sourceName $source');
  }

  @override
  Future<void> deleteTheme(String slug) async => calls.add('delete $slug');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const group = GroupMembers(
    code: 'xuat-khau',
    label: 'Xuất khẩu',
    symbols: ['VHC', 'TNG'],
    kind: 'THEME',
    source: 'https://example.com/a',
    sourceName: 'Mirae Asset, 7/2026',
  );

  Future<void> pump(
    WidgetTester tester,
    _Repo repo, {
    GroupMembers? group,
  }) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ThemeEditorScreen(group: group, repository: repo),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeSymbols(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(InputField).last,
        matching: find.byType(EditableText),
      ),
      text,
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('drops a tapped symbol, adds a pasted list and saves', (
    tester,
  ) async {
    final repo = _Repo();
    await pump(tester, repo, group: group);

    await tester.tap(find.text('TNG'));
    await tester.pump();
    await typeSymbols(tester, 'anv, idi vhc');
    await tester.tap(find.text('Thêm'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Các mã (3)'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repo.calls, [
      'save xuat-khau Xuất khẩu VHC,ANV,IDI Mirae Asset, 7/2026 '
          'https://example.com/a',
    ]);
  });

  testWidgets('shows which symbols the server does not know', (tester) async {
    final repo = _Repo()
      ..error = const ApiException('market.theme_symbols_unknown', [
        'Không có mã: ABCD',
      ]);
    await pump(tester, repo, group: group);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Không có mã: ABCD'), findsOneWidget);
  });

  testWidgets('an empty new theme is not sent; delete asks first', (
    tester,
  ) async {
    final repo = _Repo();
    await pump(tester, repo);
    expect(find.text('Xóa chủ đề này'), findsNothing);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, repo, group: group);
    await tester.tap(find.text('Xóa chủ đề này'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete xuat-khau']);
  });
}
