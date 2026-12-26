import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_cubit.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements WatchlistAlertRepository {
  @override
  Future<Watchlist> createWatchlist(String name) async =>
      Watchlist(id: '1', name: name, symbolCount: 0, items: const []);

  @override
  Future<Watchlist> renameWatchlist(String id, String name) async =>
      Watchlist(id: id, name: name, symbolCount: 0, items: const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('renaming replaces the list and keeps it selected', () async {
    final cubit = WatchlistAlertCubit(_Repo(), MarketWsHub(wsUrl: 'ws://x'));
    await cubit.createWatchlist('Cũ');
    await cubit.renameWatchlist('1', 'Mới');

    expect(cubit.state.watchlists.single.name, 'Mới');
    expect(cubit.state.activeWatchlist?.id, '1');
    await cubit.close();
  });
}
