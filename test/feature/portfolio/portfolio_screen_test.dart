import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_screen.dart';
import 'package:byte_trading_mobile/feature/portfolio/trade_sheet.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends PortfolioRepository {
  _Repo() : super(Dio());

  bool fail = false;
  Map<String, Object?>? recorded;

  @override
  Future<PortfolioData> fetch() async {
    if (fail) throw const ApiException(ApiException.network);
    return PortfolioData.fromJson({
      'marketValue': 4710000,
      'cost': 4566840,
      'pnl': 143160,
      'realized': -5000,
      'positions': [
        {
          'symbol': 'FPT',
          'quantity': 100,
          'averageCost': 45668.4,
          'price': 47100,
          'marketValue': 4710000,
          'pnl': 143160,
          'pnlPct': 3.13,
        },
      ],
      'trades': [
        {
          'id': '1',
          'symbol': 'FPT',
          'side': 'BUY',
          'quantity': 100,
          'price': 45600,
          'tradeDate': '2026-12-01',
        },
      ],
    });
  }

  @override
  Future<List<PortfolioPoint>> fetchHistory() async => [
    for (final (pnl, index) in [(0, 0), (143160, -280456)])
      PortfolioPoint.fromJson({'pnl': pnl, 'benchmarkPnl': index}),
  ];

  @override
  Future<PortfolioReview> review() async => PortfolioReview.fromJson({
    'findings': [
      {
        'kind': 'SINGLE_STOCK',
        'level': 'WARN',
        'subject': 'FPT',
        'value': 54.5,
      },
      {'kind': 'VS_INDEX', 'level': 'INFO', 'amount': -22500000},
      {'kind': 'FROM_THE_FUTURE', 'level': 'INFO'},
    ],
    'comment': null,
  });

  @override
  Future<void> record({
    required String symbol,
    required bool buy,
    required int quantity,
    double? price,
    String? date,
  }) async {
    recorded = {'symbol': symbol, 'quantity': quantity, 'price': price};
    if (!buy) {
      throw const ApiException('market.portfolio_not_enough_shares');
    }
  }
}

Widget _app(Widget home) => CupertinoApp(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets('shows value, holdings and the VNINDEX comparison', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(PortfolioScreen(repository: _Repo(), signedIn: true)),
    );
    await tester.pumpAndSettle();
    expect(find.text('4.710.000 đ'), findsOneWidget);
    expect(find.textContaining('+143.160'), findsNWidgets(2));
    expect(find.textContaining('−280.456 đ'), findsOneWidget);
    expect(find.text('Mua FPT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the load error', (tester) async {
    await tester.pumpWidget(
      _app(PortfolioScreen(repository: _Repo()..fail = true, signedIn: true)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
  });

  testWidgets('sends grouped numbers and keeps the form open on error', (
    tester,
  ) async {
    final repo = _Repo();
    await tester.pumpWidget(
      _app(
        CupertinoPageScaffold(
          child: SingleChildScrollView(
            child: TradeForm(repository: repo, symbol: 'FPT'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bán'));
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(1), '1.000');
    await tester.enterText(fields.at(2), '45,600');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(repo.recorded, {'symbol': 'FPT', 'quantity': 1000, 'price': 45600});
    expect(find.textContaining('Không đủ cổ phiếu'), findsOneWidget);
  });

  testWidgets('the review lists findings even when the AI is silent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4200);
    addTearDown(tester.view.reset);
    var hasTrades = false;
    await tester.pumpWidget(
      _app(
        PortfolioScreen(
          repository: _Repo(),
          signedIn: true,
          onHasTrades: () => hasTrades = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(hasTrades, isTrue);
    await tester.tap(find.text('Nhận xét danh mục'));
    await tester.pumpAndSettle();
    expect(find.text('FPT chiếm 54,5 % danh mục'), findsOneWidget);
    expect(find.textContaining('Kém 22.500.000 đ'), findsOneWidget);
    expect(find.textContaining('AI chưa viết được'), findsOneWidget);
  });
}
