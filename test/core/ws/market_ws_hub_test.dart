import 'dart:async';
import 'dart:convert';

import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class _FakeWebSocketSink implements WebSocketSink {
  _FakeWebSocketSink(this.sent);
  final List<Map<String, dynamic>> sent;

  @override
  void add(dynamic data) =>
      sent.add(Map<String, dynamic>.from(jsonDecode(data as String) as Map));

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) async {}

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {}

  @override
  Future<void> get done async {}
}

class _FakeWebSocketChannel implements WebSocketChannel {
  _FakeWebSocketChannel(this.incoming, this.sent);

  final StreamController<dynamic> incoming;
  final List<Map<String, dynamic>> sent;

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  WebSocketSink get sink => _FakeWebSocketSink(sent);

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'MarketWsHub ref-counts subscribe/unsubscribe and fans out ticks',
    () async {
      final incoming = StreamController<dynamic>.broadcast();
      final sent = <Map<String, dynamic>>[];

      final hub = MarketWsHub(
        wsUrl: 'ws://localhost:8000/market/ws/market',
        channelFactory: (_) => _FakeWebSocketChannel(incoming, sent),
      );

      final ticks = <PriceTick>[];
      final sub = hub.tickStream.listen(ticks.add);

      hub.subscribe(['FPT', 'VNM']);
      hub.subscribe(['FPT']); // second subscriber
      expect(sent.where((m) => m['action'] == 'subscribe').length, 1);

      incoming.add(
        jsonEncode({
          'type': 'tick',
          'item': {
            'code': 'FPT',
            'close': 138500,
            'changePct': 2.44,
            'volume': 500000,
          },
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(ticks.length, 1);
      expect(ticks.first.code, 'FPT');
      expect(ticks.first.close, 138500);

      hub.unsubscribe(['FPT']); // refCount 2 -> 1, should NOT unsubscribe yet
      expect(sent.where((m) => m['action'] == 'unsubscribe').length, 0);

      hub.unsubscribe(['FPT']); // refCount 1 -> 0, sends unsubscribe
      final unsubs = sent.where((m) => m['action'] == 'unsubscribe').toList();
      expect(unsubs.length, 1);
      expect(unsubs.first['symbols'], ['FPT']);

      await sub.cancel();
      hub.dispose();
      await incoming.close();
    },
  );

  test('session state follows the server and drops with the socket', () async {
    final incoming = StreamController<dynamic>();
    final hub = MarketWsHub(
      wsUrl: 'ws://test',
      channelFactory: (_) => _FakeWebSocketChannel(incoming, []),
    );
    hub.subscribe(['FPT']);
    expect(hub.isMarketOpen, isFalse);

    incoming.add(jsonEncode({'type': 'session', 'open': true}));
    await pumpEventQueue();
    expect(hub.isMarketOpen, isTrue);

    await incoming.close();
    await pumpEventQueue();
    expect(hub.isMarketOpen, isFalse);
    hub.dispose();
  });

  test('a second subscriber gets the current price right away', () async {
    final incoming = StreamController<dynamic>.broadcast();
    final hub = MarketWsHub(
      wsUrl: 'ws://localhost:8000/market/ws/market',
      channelFactory: (_) => _FakeWebSocketChannel(incoming, []),
    );
    hub.subscribe(['VGR']);
    incoming.add(
      jsonEncode({
        'type': 'snapshot',
        'items': [
          {'code': 'VGR', 'close': 157000},
        ],
      }),
    );
    await pumpEventQueue();

    // Như màn chi tiết: đăng ký trước, nghe sau.
    hub.subscribe(['VGR']);
    final ticks = <PriceTick>[];
    hub.tickStream.listen(ticks.add);
    await pumpEventQueue();
    expect(ticks.single.close, 157000);
    hub.dispose();
  });
}
