import 'dart:async';

import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/index_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hub extends MarketWsHub {
  _Hub() : super(wsUrl: 'ws://unused');

  final ticks = StreamController<PriceTick>.broadcast(sync: true);
  final Set<String> watching = {};

  @override
  Stream<PriceTick> get tickStream => ticks.stream;

  @override
  void subscribe(Iterable<String> codes) => watching.addAll(codes);

  @override
  void unsubscribe(Iterable<String> codes) => watching.removeAll(codes);
}

class _Repo implements MarketRepository {
  @override
  Future<BoardPage> fetchBoard({
    String? date,
    String? exchange,
    String? index,
    String? group,
    String q = '',
    String sort = 'value',
    String order = 'desc',
    int page = 0,
    int size = 50,
  }) async => BoardPage.fromJson({
    'page': {
      'items': [
        {'code': page == 0 ? 'FPT' : 'HPG', 'close': 100, 'reference': 100},
      ],
      'totalElements': 2,
      'totalPages': 2,
      'page': page,
      'limit': 1,
    },
  });

  @override
  Future<List<CandlePoint>> fetchCandles(String code, {String? to}) async => [
    CandlePoint(date: DateTime(2026, 1, 1), close: 1000),
    CandlePoint(date: DateTime(2026, 1, 2), close: 1100),
  ];

  @override
  Future<List<IndexMembers>> fetchIndexMembers(String code) async => const [
    IndexMembers(code: 'VN30', label: 'VN30', symbols: ['FPT', 'HPG']),
  ];

  @override
  Future<List<PriceTick>> fetchSnapshot(List<String> symbols) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('ticks update member rows and the index value', () async {
    final hub = _Hub();
    final cubit = IndexDetailCubit(_Repo(), hub, 'vn30');
    await cubit.load();

    expect(cubit.state.value, 1100);
    expect(cubit.state.changePct, closeTo(10, 0.001));
    expect(hub.watching, {'VN30', 'FPT'});

    hub.ticks.add(const PriceTick(code: 'FPT', close: 105, changePct: 5));
    hub.ticks.add(const PriceTick(code: 'VN30', close: 1111));
    expect(cubit.state.rows.single.close, 105);
    expect(cubit.state.rows.single.changePct, 5);
    expect(cubit.state.value, 1111);

    await cubit.loadMore();
    expect(cubit.state.rows.map((r) => r.code), ['FPT', 'HPG']);
    expect(hub.watching, {'VN30', 'FPT', 'HPG'});

    await cubit.close();
    expect(hub.watching, isEmpty);
  });
}
