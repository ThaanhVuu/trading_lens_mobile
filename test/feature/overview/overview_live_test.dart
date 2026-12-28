import 'dart:async';

import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/overview/overview_cubit.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hub extends MarketWsHub {
  _Hub() : super(wsUrl: 'ws://unused');

  final topics = StreamController<TopicUpdate>.broadcast(sync: true);
  Set<String> followed = {};

  @override
  Stream<TopicUpdate> get topicStream => topics.stream;

  @override
  void followTopics(Set<String> topics) => followed = topics;

  @override
  void subscribe(Iterable<String> codes) {}

  @override
  void unsubscribe(Iterable<String> codes) {}
}

class _Repo implements OverviewRepository {
  @override
  Future<MarketOverview> fetchMarketOverview({
    String? date,
    int topLimit = 5,
    int minVolume = 1000,
  }) async => MarketOverview.fromJson(const {});

  @override
  Future<HeatmapData> fetchHeatmap({
    String? date,
    String kind = 'INDUSTRY',
    String metric = 'tradedValue',
    int maxStocksPerGroup = 1,
  }) async => HeatmapData(kind: kind, metric: metric, groups: const []);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #fetchNews
      ? Future.value(<NewsItem>[])
      : Future.value(<CalendarEvent>[]);
}

void main() {
  test('pushed topics update the selected heatmap', () async {
    final hub = _Hub();
    final cubit = OverviewCubit(_Repo(), hub);
    await cubit.loadAll();
    expect(hub.followed, {'overview', 'heatmap:INDUSTRY:tradedValue'});

    Map<String, dynamic> group(double pct) => {
      'slug': 'thep',
      'changePct': pct,
    };
    hub.topics.add((
      topic: 'heatmap:INDUSTRY:tradedValue',
      data: {
        'groups': [group(-2)],
      },
    ));
    expect(cubit.state.heatmap!.groups.single.changePct, -2);

    await cubit.setHeatmapKind('THEME');
    expect(hub.followed, contains('heatmap:THEME:tradedValue'));
    // Tin đến muộn của loại cũ không được đè lên loại đang xem.
    hub.topics.add((
      topic: 'heatmap:INDUSTRY:tradedValue',
      data: {
        'groups': [group(9)],
      },
    ));
    expect(cubit.state.heatmap!.groups, isEmpty);

    await cubit.close();
    expect(hub.followed, isEmpty);
  });

  test('groups sort by value, gain and loss without thinly traded ones', () {
    HeatmapGroup group(String slug, double value, double? pct) =>
        HeatmapGroup.fromJson({
          'slug': slug,
          'totalWeight': value,
          'changePct': pct,
        });
    final data = HeatmapData(
      kind: 'INDUSTRY',
      metric: 'tradedValue',
      groups: [
        group('rac', 0.1, -29.8),
        group('thep', 500, 1.1),
        group('ngan-hang', 3000, -0.1),
        group('van-tai', 90, 8.7),
        group('dung-gia', 50, 0),
        group('moi', 40, null),
      ],
    );
    List<String> slugs(GroupSort sort) =>
        data.top(sort).map((g) => g.slug).toList();

    expect(slugs(GroupSort.value).take(2), ['ngan-hang', 'thep']);
    expect(slugs(GroupSort.gain), ['van-tai', 'thep']);
    expect(slugs(GroupSort.loss), ['ngan-hang']);
    expect(data.top(GroupSort.value, limit: 1), hasLength(1));
  });
}
