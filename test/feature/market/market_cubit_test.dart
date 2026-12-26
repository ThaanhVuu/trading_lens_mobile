import 'dart:async';

import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/market_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hub extends MarketWsHub {
  _Hub() : super(wsUrl: 'ws://unused');

  @override
  void subscribe(Iterable<String> codes) {}

  @override
  void unsubscribe(Iterable<String> codes) {}
}

class _LiveHub extends _Hub {
  @override
  bool get isConnected => true;

  @override
  bool get isMarketOpen => true;
}

class _Repo implements MarketRepository {
  final queries = <String>[];
  final dates = <String?>[];

  /// Completed by the test, so responses can arrive out of order.
  final pending = <Completer<BoardPage>>[];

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
  }) {
    queries.add(q);
    dates.add(date);
    pending.add(Completer<BoardPage>());
    return pending.last.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

BoardPage _page(List<String> codes) => BoardPage.fromJson({
  'page': {
    'items': [
      for (final c in codes) {'code': c},
    ],
    'totalElements': codes.length,
    'totalPages': 1,
    'page': 0,
    'limit': 50,
  },
});

void main() {
  testWidgets('search text filters the board and late responses are ignored', (
    tester,
  ) async {
    final repo = _Repo();
    final cubit = MarketCubit(repo, _Hub());
    addTearDown(cubit.close);
    Iterable<String> codes() => cubit.state.boardRows.map((e) => e.code);

    unawaited(cubit.loadBoard(reset: true));
    cubit.setTab(MarketTab.board);
    cubit.onSearchChanged('abc');
    // Vòng xoay hiện ngay, không đợi hết thời gian chờ gõ.
    expect(cubit.state.status, RequestStatus.loading);

    // The unfiltered list answers after the user started typing.
    repo.pending[0].complete(_page(['SSI', 'VIX']));
    await tester.pump();
    expect(codes(), isEmpty);

    await tester.pump(const Duration(seconds: 1));
    expect(repo.queries, ['', 'abc']);
    repo.pending[1].complete(_page(['ABC']));
    await tester.pump();
    expect(codes(), ['ABC']);

    cubit.onSearchChanged('');
    expect(repo.queries.last, '');
    repo.pending[2].complete(_page(['SSI', 'VIX']));
    await tester.pump();
    expect(codes(), ['SSI', 'VIX']);
  });

  test('đang trong phiên thì hạng được tải lại ngầm', () async {
    final repo = _Repo();
    final hub = _LiveHub();
    final cubit = MarketCubit(repo, hub);
    addTearDown(cubit.close);
    Iterable<String> codes() => cubit.state.boardRows.map((e) => e.code);

    final initial = cubit.loadInitial();
    repo.pending[0].complete(_page(['SSI', 'VIX']));
    await initial;

    final refresh = cubit.refreshLive();
    // Không hiện vòng xoay, danh sách cũ vẫn còn.
    expect(cubit.state.status, RequestStatus.success);
    expect(codes(), ['SSI', 'VIX']);
    repo.pending[1].complete(_page(['HPG', 'SSI']));
    await refresh;
    expect(codes(), ['HPG', 'SSI']);

    // Đổi điều kiện trong lúc tải ngầm: kết quả cũ bị bỏ.
    final stale = cubit.refreshLive();
    cubit.setSort('volume');
    repo.pending[2].complete(_page(['OLD']));
    await stale;
    expect(codes(), isNot(contains('OLD')));
  });

  test('xem ngày cũ thì gửi ngày lên máy chủ và không tải lại ngầm', () async {
    final repo = _Repo();
    final cubit = MarketCubit(repo, _LiveHub());
    addTearDown(cubit.close);

    final initial = cubit.loadInitial();
    repo.pending[0].complete(_page(['SSI']));
    await initial;

    cubit.setDate(DateTime(2017, 1, 8));
    // Số của hôm nay không được đứng dưới nhãn ngày cũ.
    expect(cubit.state.boardRows, isEmpty);
    expect(repo.dates.last, '2017-01-08');
    repo.pending[1].complete(_page(['HPG']));
    await Future<void>.delayed(Duration.zero);

    await cubit.refreshLive();
    expect(repo.pending, hasLength(2));

    cubit.setDate(null);
    expect(repo.dates.last, isNull);
    repo.pending[2].complete(_page(['SSI']));
  });
}
