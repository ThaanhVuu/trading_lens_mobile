import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends AssistantRepository {
  _Repo() : super(Dio());

  String? error;
  final List<(String, String?, int)> asked = [];

  @override
  Future<AssistantAnswer> ask(
    String question, {
    String? symbol,
    List<AssistantTurn> history = const [],
  }) async {
    asked.add((question, symbol, history.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (error case final code?) throw ApiException(code);
    return AssistantAnswer.fromJson({
      'answer': 'P/E của FPT là 8,6.',
      'symbols': [
        {
          'symbol': 'FPT',
          'priceDate': '2026-12-25',
          'close': 47100,
          'changePct': 3.52,
          'pe': 8.63,
          'rank': 95,
          'rankTotal': 137,
        },
      ],
      'market': {
        'tradingDate': '2026-12-25',
        'vnindex': 1573.14,
        'changePct': 0.13,
        'advancing': 292,
        'declining': 289,
        'unchanged': 147,
      },
      'portfolio': {'marketValue': 4710000, 'pnl': 143160},
      'remaining': 9,
    });
  }
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    CupertinoApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('suggested question shows the answer and its source data', (
    tester,
  ) async {
    final repo = _Repo();
    await _pump(
      tester,
      AssistantScreen(repository: repo, signedIn: true, symbol: 'FPT'),
    );
    await tester.tap(find.text('FPT có gì đáng chú ý?'));
    await tester.pump();
    expect(find.text('Đang xem số liệu…'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(repo.asked.single, ('FPT có gì đáng chú ý?', 'FPT', 0));
    expect(find.text('P/E của FPT là 8,6.'), findsOneWidget);
    expect(
      find.text('Phiên 25/12/2026 · P/E 8,6 · Hạng 95/137'),
      findsOneWidget,
    );
    expect(find.textContaining('292 mã tăng'), findsOneWidget);
    expect(find.textContaining('+143.160 đ'), findsOneWidget);
    expect(find.textContaining('Còn 9 câu hỏi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('typed follow-up carries history, blank input is ignored', (
    tester,
  ) async {
    final repo = _Repo();
    await _pump(tester, AssistantScreen(repository: repo, signedIn: true));
    await tester.tap(find.bySemanticsLabel('Gửi'));
    await tester.pump();
    expect(repo.asked, isEmpty);

    for (final text in [' FPT? ', 'còn ROE?']) {
      await tester.enterText(find.byType(EditableText), text);
      await tester.tap(find.bySemanticsLabel('Gửi'));
      await tester.pumpAndSettle();
    }
    expect(repo.asked, [('FPT?', null, 0), ('còn ROE?', null, 1)]);
  });

  testWidgets('shows the limit error and can ask again', (tester) async {
    final repo = _Repo()..error = 'market.assistant_limit';
    await _pump(tester, AssistantScreen(repository: repo, signedIn: true));
    await tester.tap(find.text('Thị trường hôm nay thế nào?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hết lượt hỏi hôm nay'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Hỏi lại'));
    await tester.pumpAndSettle();
    expect(find.text('P/E của FPT là 8,6.'), findsOneWidget);
    expect(find.text('Thị trường hôm nay thế nào?'), findsOneWidget);
  });

  testWidgets(
    'fits a small screen with large text and asks guests to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        AssistantScreen(repository: _Repo(), signedIn: true, symbol: 'FPT'),
      );
      await tester.tap(find.text('FPT có gì đáng chú ý?'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await _pump(
        tester,
        AssistantScreen(repository: _Repo(), signedIn: false),
      );
      expect(find.byType(CupertinoTextField), findsNothing);
    },
  );
}
