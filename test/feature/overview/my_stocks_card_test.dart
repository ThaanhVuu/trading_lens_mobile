import 'dart:async';

import 'package:byte_trading_mobile/core/widget/confirm_delete.dart';
import 'package:byte_trading_mobile/core/widget/password_field.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/overview/my_stocks_card.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hub extends MarketWsHub {
  _Hub() : super(wsUrl: 'ws://unused');

  final ticks = StreamController<PriceTick>.broadcast(sync: true);
  final codes = <String>{};

  @override
  Stream<PriceTick> get tickStream => ticks.stream;

  @override
  void subscribe(Iterable<String> codes) => this.codes.addAll(codes);

  @override
  void unsubscribe(Iterable<String> codes) => this.codes.removeAll(codes);
}

class _Repo implements WatchlistAlertRepository {
  List<String> codes = ['FPT', 'VCB'];

  @override
  Future<List<Watchlist>> listWatchlists() async => [
    for (final id in ['1', '2'])
      Watchlist.fromJson({
        'id': id,
        'name': id,
        'items': [
          for (final code in codes) {'code': code, 'close': 47100},
        ],
      }),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget child, {bool visible = true}) => CupertinoApp(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: TickerMode(
    enabled: visible,
    child: SingleChildScrollView(child: child),
  ),
);

void main() {
  testWidgets('shows each followed stock once and reloads on return', (
    tester,
  ) async {
    final hub = _Hub();
    final repo = _Repo();
    final card = MyStocksCard(repository: repo, hub: hub);
    await tester.pumpWidget(_app(card));
    await tester.pumpAndSettle();
    expect(find.text('FPT'), findsOneWidget);
    expect(hub.codes, {'FPT', 'VCB'});

    repo.codes = ['HPG'];
    await tester.pumpWidget(_app(card, visible: false));
    await tester.pumpWidget(_app(card));
    await tester.pumpAndSettle();
    expect(find.text('FPT'), findsNothing);
    expect(hub.codes, {'HPG'});

    await tester.pumpWidget(const SizedBox());
    expect(hub.codes, isEmpty);
  });

  testWidgets('deleting asks first and cancelling keeps the item', (
    tester,
  ) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => CupertinoButton(
            onPressed: () async =>
                answers.add(await confirmDelete(context, title: 'Xóa?')),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    for (final choice in ['Hủy', 'Xóa']) {
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
    }
    expect(answers, [false, true]);
  });

  testWidgets('the eye shows and hides the password', (tester) async {
    await tester.pumpWidget(
      _app(PasswordField(placeholder: 'Mật khẩu', onChanged: (_) {})),
    );
    bool hidden() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byType(PasswordEye));
    await tester.pump();
    expect(hidden(), isFalse);
  });
}
