import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/group_members_cubit.dart';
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
  _Repo({this.missing = false});

  final bool missing;

  @override
  Future<GroupMembers> fetchGroupSymbols(String slug) async => missing
      ? throw const ApiException('market.group_not_found')
      : const GroupMembers(
          code: 'ban-le',
          label: 'Bán lẻ',
          symbols: ['MWG', 'BST'],
        );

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
  }) async {
    expect(group, 'ban-le');
    return BoardPage.fromJson({
      'page': {
        'items': [
          {'code': 'MWG', 'close': 100, 'reference': 100},
        ],
        'totalElements': 1,
        'totalPages': 1,
        'page': 0,
        'limit': 200,
      },
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('lists group rows and applies live ticks', () async {
    final hub = _Hub();
    final cubit = GroupMembersCubit(_Repo(), hub, 'ban-le');
    await cubit.load();

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.group?.label, 'Bán lẻ');
    expect(hub.watching, {'MWG'});

    hub.ticks.add(const PriceTick(code: 'MWG', close: 103, changePct: 3));
    expect(cubit.state.rows.single.close, 103);

    await cubit.close();
    expect(hub.watching, isEmpty);
  });

  test('reports the API error code', () async {
    final cubit = GroupMembersCubit(_Repo(missing: true), _Hub(), 'ban-le');
    await cubit.load();

    expect(cubit.state.status, RequestStatus.failure);
    expect(cubit.state.errorKey, 'market_group_not_found');
    await cubit.close();
  });
}
