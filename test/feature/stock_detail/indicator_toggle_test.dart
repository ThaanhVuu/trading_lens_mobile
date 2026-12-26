import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hub extends MarketWsHub {
  _Hub() : super(wsUrl: 'ws://unused');

  @override
  void subscribe(Iterable<String> codes) {}

  @override
  void unsubscribe(Iterable<String> codes) {}
}

void main() {
  test(
    'gửi đúng tên máy chủ nhận, khung phụ một cái, lỗi thì tắt nút',
    () async {
      final sent = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final name = options.queryParameters['name'] as String;
              sent.add(name);
              if (name == 'VWAP') {
                handler.reject(DioException(requestOptions: options));
              } else {
                handler.resolve(
                  Response(requestOptions: options, data: <String, dynamic>{}),
                );
              }
            },
          ),
        );
      final cubit = StockDetailCubit(StockDetailRepository(dio), _Hub(), 'HNP');
      addTearDown(cubit.close);

      for (final name in ['BOLLINGER', 'STOCHASTIC', 'MOMENTUM', 'VWAP']) {
        await cubit.toggleIndicator(name);
      }

      expect(sent, ['BB', 'STOCH', 'MOM', 'VWAP']);
      expect(cubit.state.activeIndicators, {'BOLLINGER', 'MOMENTUM'});
      expect(cubit.state.failedIndicator, 'VWAP');
    },
  );

  test(
    'chọn ngày thì nến và chỉ báo lấy tới ngày đó, rồi về mới nhất',
    () async {
      final sent = <(String, String?)>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              sent.add((
                options.path.split('/').last,
                options.queryParameters['to'] as String?,
              ));
              handler.resolve(
                Response(requestOptions: options, data: <String, dynamic>{}),
              );
            },
          ),
        );
      final cubit = StockDetailCubit(StockDetailRepository(dio), _Hub(), 'FPT');
      addTearDown(cubit.close);
      await cubit.toggleIndicator('SMA');
      sent.clear();

      await cubit.setChartDate(DateTime(2017, 1, 8));
      await cubit.selectTimeframe('1W');
      await cubit.setChartDate(null);

      expect(sent, [
        ('chart', '2017-01-08'),
        ('indicators', '2017-01-08'),
        ('chart', '2017-01-08'),
        ('indicators', '2017-01-08'),
        ('chart', null),
        ('indicators', null),
      ]);
      expect(cubit.state.chartTo, isNull);
      expect(cubit.state.timeframe, '1W');
    },
  );
}
