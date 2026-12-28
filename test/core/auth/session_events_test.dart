import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/session_ended_notice.dart';
import 'package:byte_trading_mobile/core/auth/session_events.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Server implements HttpClientAdapter {
  var events = StreamController<Uint8List>();
  int connections = 0;

  /// Máy chủ báo tin này trước khi trả lời yêu cầu đăng xuất.
  bool announceLogout = false;

  void push(String event) => events.add(utf8.encode('event:$event\ndata:\n\n'));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == ApiEndpoints.deviceEvents) {
      connections++;
      events = StreamController<Uint8List>();
      return ResponseBody(events.stream, 200);
    }
    if (options.path == ApiEndpoints.logout) {
      if (announceLogout) push('signed-out');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return ResponseBody.fromString('', 204);
    }
    return ResponseBody.fromString(
      '{"id":"1","username":"alice","email":"a@example.test"}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late AuthSessionCubit session;
  late SessionEvents events;

  setUp(() {
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = server;
    session = AuthSessionCubit(
      tokenStore: TokenStore(InMemoryKvStore()),
      dio: dio,
    );
    events = SessionEvents(dio: dio, session: session);
  });

  Future<void> signIn(WidgetTester tester) async {
    events.start();
    await session.onAuthenticated(accessToken: 'a', refreshToken: 'r');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(session.state.isAuthenticated, isTrue);
    expect(server.connections, 1);
  }

  Widget app() {
    final router = GoRouter(
      initialLocation: '/other',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const Text('HOME')),
        GoRoute(path: '/other', builder: (_, _) => const Text('OTHER')),
      ],
    );
    return BlocProvider.value(
      value: session,
      child: CupertinoApp.router(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (_, child) =>
            SessionEndedNotice(router: router, child: child!),
      ),
    );
  }

  testWidgets('bị đăng xuất từ xa thì thoát và báo ngay', (tester) async {
    await tester.pumpWidget(app());
    await tester.runAsync(() async {
      await signIn(tester);
      server.push('signed-out');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();

    expect(session.state.isAuthenticated, isFalse);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('Phiên đăng nhập đã kết thúc'), findsOneWidget);
  });

  testWidgets('tự bấm đăng xuất thì không báo nhầm', (tester) async {
    await tester.pumpWidget(app());
    await tester.runAsync(() async {
      await signIn(tester);
      server.announceLogout = true;
      expect(await session.logout(), isTrue);
    });
    await tester.pumpAndSettle();

    expect(session.state.isAuthenticated, isFalse);
    expect(find.text('Phiên đăng nhập đã kết thúc'), findsNothing);
  });

  testWidgets('khách chưa đăng nhập không bị báo hết phiên', (tester) async {
    await tester.runAsync(session.bootstrap);
    await session.forceLogout(endedByServer: true);
    expect(session.state.endedByServer, isFalse);
  });

  testWidgets('báo thiết bị thay đổi, đứt thì nối lại, ẩn app thì ngắt', (
    tester,
  ) async {
    await tester.runAsync(() async {
      var changes = 0;
      events.devicesChanged.listen((_) => changes++);
      await signIn(tester);
      server.push('devices-changed');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(changes, 1);

      await server.events.close();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(server.connections, 2);

      events.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(server.connections, 2);
      events.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(server.connections, 3);
      await session.forceLogout();
    });
  });
}
