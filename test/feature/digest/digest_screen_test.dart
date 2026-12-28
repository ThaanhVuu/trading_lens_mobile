import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:byte_trading_mobile/feature/digest/digest_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends DigestRepository {
  _Repo() : super(Dio());

  bool subscribed = false;
  bool linked = false;

  @override
  Future<Digest> fetch() async => Digest.fromJson(const {
    'tradingDate': '2026-12-25',
    'title': 'VNINDEX tăng nhẹ',
    'points': ['Ý một.', 'Ý hai.'],
    'aiWritten': true,
  });

  @override
  Future<MyDigest> fetchMine() async => MyDigest.fromJson({
    'subscribed': subscribed,
    'movers': [
      {'symbol': 'FPT', 'close': 47100, 'changePct': 3.5},
    ],
  });

  @override
  Future<bool> isTelegramLinked() async => linked;

  @override
  Future<void> setSubscribed(bool value) async => subscribed = value;
}

class _NoTelegramRepo extends _Repo {
  @override
  Future<bool> isTelegramLinked() async =>
      throw const ApiException(ApiException.network);
}

Widget _app(Widget home) => CupertinoApp(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets('turning Telegram on without a link offers linking', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3600);
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(
        DigestScreen(
          repository: repo,
          signedIn: true,
          onLinkTelegram: () async => repo.linked = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ý hai.'), findsOneWidget);
    expect(find.text('FPT'), findsOneWidget);
    expect(find.text('Liên kết Telegram'), findsNothing);

    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(repo.subscribed, isTrue);
    await tester.tap(find.text('Liên kết Telegram'));
    await tester.pumpAndSettle();
    expect(find.textContaining('chưa liên kết'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guests read the digest and are asked to sign in', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        DigestScreen(
          repository: _Repo(),
          signedIn: false,
          onLinkTelegram: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('VNINDEX tăng nhẹ'), findsOneWidget);
    expect(find.byType(CupertinoSwitch), findsNothing);
  });

  testWidgets('a failed Telegram check leaves the digest readable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        DigestScreen(
          repository: _NoTelegramRepo()..subscribed = true,
          signedIn: true,
          onLinkTelegram: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ý hai.'), findsOneWidget);
    expect(find.text('FPT'), findsOneWidget);
    expect(find.textContaining('Chưa kiểm tra được Telegram'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });
}
