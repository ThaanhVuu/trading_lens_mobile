import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/stock_detail/live_candle.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum StockTab { chart, valuation, statements, events, sessions }

class StockDetailState extends Equatable {
  const StockDetailState({
    this.status = RequestStatus.idle,
    this.errorKey,
    this.detail,
    this.livePrice,
    this.liveChangePct,
    this.liveVolume,
    this.liveValue,
    this.liveDate,
    this.liveReference,
    this.liveCeiling,
    this.liveFloor,
    this.failedIndicator,
    this.chartLoading = false,
    this.tabLoading = false,
    this.timeframe = '1D',
    this.bars = const [],
    this.activeIndicators = const {},
    this.indicatorData = const {},
    this.tab = StockTab.chart,
    this.statementPeriod = 'QUARTER',
    this.statements = const [],
    this.events = const [],
    this.shares = const [],
    this.sessions = const [],
    this.replayActive = false,
    this.replayData,
    this.replayIndex = 0,
    this.replayPlaying = false,
    this.chartTo,
  });

  final RequestStatus status;
  final String? errorKey;
  final StockDetailData? detail;
  final double? livePrice;
  final double? liveChangePct;
  final int? liveVolume;
  final double? liveValue;

  /// Phiên (`yyyy-MM-dd`) và giá tham chiếu của giá trực tiếp.
  final String? liveDate;
  final double? liveReference;
  final double? liveCeiling;
  final double? liveFloor;

  /// Chỉ báo vừa bật nhưng không tải được.
  final String? failedIndicator;
  final bool chartLoading;
  final bool tabLoading;
  final String timeframe;
  final List<ChartBar> bars;
  final Set<String> activeIndicators;
  final Map<String, IndicatorSeries> indicatorData;
  final StockTab tab;
  final String statementPeriod;
  final List<StatementRow> statements;
  final List<Disclosure> events;
  final List<ShareCount> shares;
  final List<StockSession> sessions;
  final bool replayActive;
  final ReplayData? replayData;
  final int replayIndex;
  final bool replayPlaying;

  /// Xem biểu đồ tới ngày này; null là tới hiện tại.
  final DateTime? chartTo;

  StockDetailState copyWith({
    RequestStatus? status,
    String? errorKey,
    StockDetailData? detail,
    double? livePrice,
    double? liveChangePct,
    int? liveVolume,
    double? liveValue,
    String? liveDate,
    double? liveReference,
    double? liveCeiling,
    double? liveFloor,
    String? failedIndicator,
    bool clearFailedIndicator = false,
    bool? chartLoading,
    bool? tabLoading,
    String? timeframe,
    List<ChartBar>? bars,
    Set<String>? activeIndicators,
    Map<String, IndicatorSeries>? indicatorData,
    StockTab? tab,
    String? statementPeriod,
    List<StatementRow>? statements,
    List<Disclosure>? events,
    List<ShareCount>? shares,
    List<StockSession>? sessions,
    bool? replayActive,
    ReplayData? replayData,
    int? replayIndex,
    bool? replayPlaying,
    bool clearError = false,
    DateTime? chartTo,
    bool clearChartTo = false,
  }) => StockDetailState(
    chartTo: clearChartTo ? null : (chartTo ?? this.chartTo),
    status: status ?? this.status,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    detail: detail ?? this.detail,
    livePrice: livePrice ?? this.livePrice,
    liveChangePct: liveChangePct ?? this.liveChangePct,
    liveVolume: liveVolume ?? this.liveVolume,
    liveValue: liveValue ?? this.liveValue,
    liveDate: liveDate ?? this.liveDate,
    liveReference: liveReference ?? this.liveReference,
    liveCeiling: liveCeiling ?? this.liveCeiling,
    liveFloor: liveFloor ?? this.liveFloor,
    failedIndicator: clearFailedIndicator
        ? null
        : (failedIndicator ?? this.failedIndicator),
    chartLoading: chartLoading ?? this.chartLoading,
    tabLoading: tabLoading ?? this.tabLoading,
    timeframe: timeframe ?? this.timeframe,
    bars: bars ?? this.bars,
    activeIndicators: activeIndicators ?? this.activeIndicators,
    indicatorData: indicatorData ?? this.indicatorData,
    tab: tab ?? this.tab,
    statementPeriod: statementPeriod ?? this.statementPeriod,
    statements: statements ?? this.statements,
    events: events ?? this.events,
    shares: shares ?? this.shares,
    sessions: sessions ?? this.sessions,
    replayActive: replayActive ?? this.replayActive,
    replayData: replayData ?? this.replayData,
    replayIndex: replayIndex ?? this.replayIndex,
    replayPlaying: replayPlaying ?? this.replayPlaying,
  );

  @override
  List<Object?> get props => [
    status,
    errorKey,
    detail,
    livePrice,
    liveChangePct,
    liveVolume,
    liveValue,
    liveDate,
    liveReference,
    liveCeiling,
    liveFloor,
    failedIndicator,
    chartLoading,
    tabLoading,
    timeframe,
    bars,
    activeIndicators,
    indicatorData,
    tab,
    statementPeriod,
    statements,
    events,
    shares,
    sessions,
    replayActive,
    replayData,
    replayIndex,
    replayPlaying,
    chartTo,
  ];
}

class StockDetailCubit extends Cubit<StockDetailState> {
  StockDetailCubit(this._repo, this._wsHub, this.code)
    : super(const StockDetailState()) {
    final upper = code.toUpperCase();
    _wsHub.subscribe([upper]);
    _tickSub = _wsHub.tickStream.listen((tick) {
      if (!isClosed && tick.code == upper) {
        final previous = _lastVolume;
        _lastVolume = tick.volume;
        final added = previous == null ? 0 : tick.volume - previous;
        emit(
          state.copyWith(
            // Đang xem quá khứ thì giá hôm nay không thuộc biểu đồ này.
            bars: state.chartTo != null
                ? null
                : applyTickToBars(
                    state.bars,
                    tick,
                    // Đang đổi khung thì nến trên màn hình vẫn là của khung cũ.
                    _barsTimeframe,
                    addedVolume: added > 0 ? added : 0,
                  ),
            livePrice: tick.close,
            liveChangePct: tick.changePct,
            liveVolume: tick.volume,
            liveValue: tick.tradedValue,
            liveDate: tick.tradingDate,
            liveReference: tick.reference,
            liveCeiling: tick.ceiling,
            liveFloor: tick.floor,
          ),
        );
        _reloadLive();
      }
    });
  }

  final StockDetailRepository _repo;
  final MarketWsHub _wsHub;
  final String code;

  StreamSubscription<PriceTick>? _tickSub;
  Timer? _replayTimer;

  /// Khối lượng cộng dồn trong ngày ở giá trước, để biết lệnh mới thêm bao nhiêu.
  int? _lastVolume;
  String _barsTimeframe = '1D';

  /// Máy chủ tính chỉ báo từ nến, nên phải hỏi lại chứ không tự cập nhật được.
  /// Nến cũng được đối chiếu, vì app chỉ thấy giá từ lúc mở trang.
  static const liveReload = Duration(seconds: 30);
  static const _soon = Duration(seconds: 10);
  DateTime _reloadAt = DateTime.now().add(_soon);

  Future<void> _reloadLive() async {
    if (state.chartLoading ||
        state.chartTo != null ||
        state.replayActive ||
        state.bars.isEmpty ||
        DateTime.now().isBefore(_reloadAt)) {
      return;
    }
    _reloadAt = DateTime.now().add(liveReload);
    final tf = state.timeframe;
    bool current() =>
        !isClosed &&
        !state.chartLoading &&
        state.chartTo == null &&
        state.timeframe == tf;
    try {
      final bars = await _repo.fetchChart(code, timeframe: tf);
      if (!current()) return;
      emit(state.copyWith(bars: reconcileBars(state.bars, bars)));
      for (final name in state.activeIndicators) {
        final series = await _repo.fetchIndicator(
          code,
          name: name,
          timeframe: tf,
        );
        if (!current()) return;
        final shown = state.indicatorData[name];
        final older =
            shown != null &&
            shown.points.isNotEmpty &&
            (series.points.isEmpty ||
                series.points.last.time.isBefore(shown.points.last.time));
        if (older || !state.activeIndicators.contains(name)) continue;
        emit(
          state.copyWith(indicatorData: {...state.indicatorData, name: series}),
        );
      }
    } catch (_) {
      // Giữ cái đang có, lần sau thử lại.
    }
  }

  /// Mã ngừng giao dịch lâu không còn nến: vẫn mở trang, chỉ để trống biểu đồ.
  Future<List<ChartBar>> _fetchBarsOrEmpty(String timeframe) async {
    try {
      return await _repo.fetchChart(
        code,
        timeframe: timeframe,
        to: apiDate(state.chartTo),
      );
    } on ApiException catch (e) {
      if (e.code == 'market.symbol_data_not_found') return const [];
      rethrow;
    }
  }

  Future<void> loadInitial([DateTime? to]) async {
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        chartTo: to,
        clearError: true,
      ),
    );
    try {
      final results = await Future.wait([
        _repo.fetchDetail(code),
        _fetchBarsOrEmpty(state.timeframe),
      ]);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          detail: results[0] as StockDetailData,
          bars: results[1] as List<ChartBar>,
        ),
      );
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(status: RequestStatus.failure, errorKey: e.l10nKey),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            errorKey: ApiException.unknown,
          ),
        );
      }
    }
  }

  Future<void> selectTimeframe(String tf) async {
    if (state.timeframe == tf) return;
    await _reloadChart(timeframe: tf);
  }

  Future<void> setChartDate(DateTime? to) async {
    if (state.chartTo == to) return;
    await _reloadChart(timeframe: state.timeframe, to: to, setDate: true);
  }

  /// Bấm khung hay ngày khác trong lúc tải thì bỏ kết quả cũ.
  int _chartGeneration = 0;

  Future<void> _reloadChart({
    required String timeframe,
    DateTime? to,
    bool setDate = false,
  }) async {
    final generation = ++_chartGeneration;
    _stopReplayTimer();
    emit(
      state.copyWith(
        timeframe: timeframe,
        chartTo: setDate ? to : null,
        clearChartTo: setDate && to == null,
        replayActive: false,
        replayPlaying: false,
        chartLoading: true,
      ),
    );
    bool current() => !isClosed && generation == _chartGeneration;
    try {
      final bars = await _fetchBarsOrEmpty(timeframe);
      if (!current()) return;
      _reloadAt = DateTime.now().add(_soon);
      final refreshed = <String, IndicatorSeries>{};
      for (final name in state.activeIndicators) {
        try {
          refreshed[name] = await _repo.fetchIndicator(
            code,
            name: name,
            timeframe: timeframe,
            to: apiDate(state.chartTo),
          );
        } catch (_) {}
      }
      if (current()) {
        _barsTimeframe = timeframe;
        emit(
          state.copyWith(
            bars: bars,
            indicatorData: refreshed,
            activeIndicators: refreshed.keys.toSet(),
            chartLoading: false,
          ),
        );
      }
    } catch (_) {
      // Không giữ nến của ngày khác dưới nhãn ngày mới.
      if (current()) {
        emit(
          state.copyWith(bars: setDate ? const [] : null, chartLoading: false),
        );
      }
    }
  }

  /// Các chỉ báo vẽ ở khung phụ; khung này mỗi lúc chỉ hiện một cái.
  static const oscillators = ['RSI', 'MACD', 'STOCHASTIC', 'ATR', 'MOMENTUM'];

  Future<void> toggleIndicator(String name) async {
    final next = Set<String>.of(state.activeIndicators);
    final nextData = Map<String, IndicatorSeries>.of(state.indicatorData);
    if (next.contains(name)) {
      next.remove(name);
      nextData.remove(name);
      emit(
        state.copyWith(
          activeIndicators: next,
          indicatorData: nextData,
          clearFailedIndicator: true,
        ),
      );
      return;
    }
    if (oscillators.contains(name)) {
      next.removeWhere(oscillators.contains);
      nextData.removeWhere((key, _) => oscillators.contains(key));
    }
    next.add(name);
    emit(
      state.copyWith(
        activeIndicators: next,
        indicatorData: nextData,
        clearFailedIndicator: true,
      ),
    );
    try {
      final series = await _repo.fetchIndicator(
        code,
        name: name,
        timeframe: state.timeframe,
        to: apiDate(state.chartTo),
      );
      if (!isClosed && state.activeIndicators.contains(name)) {
        emit(
          state.copyWith(indicatorData: {...state.indicatorData, name: series}),
        );
      }
    } catch (_) {
      if (!isClosed && state.activeIndicators.contains(name)) {
        emit(
          state.copyWith(
            activeIndicators: {...state.activeIndicators}..remove(name),
            failedIndicator: name,
          ),
        );
      }
    }
  }

  Future<void> setTab(StockTab tab) async {
    emit(state.copyWith(tab: tab, tabLoading: true));
    try {
      if (tab == StockTab.statements && state.statements.isEmpty) {
        final rows = await _repo.fetchStatements(
          code,
          period: state.statementPeriod,
        );
        if (!isClosed) emit(state.copyWith(statements: rows));
      } else if (tab == StockTab.events && state.events.isEmpty) {
        final res = await Future.wait([
          _repo.fetchEvents(code),
          _repo.fetchShares(code),
        ]);
        if (!isClosed) {
          emit(
            state.copyWith(
              events: res[0] as List<Disclosure>,
              shares: res[1] as List<ShareCount>,
            ),
          );
        }
      } else if (tab == StockTab.sessions && state.sessions.isEmpty) {
        final rows = await _repo.fetchSessions(code);
        if (!isClosed) emit(state.copyWith(sessions: rows));
      }
    } catch (_) {}
    if (!isClosed && state.tab == tab) {
      emit(state.copyWith(tabLoading: false));
    }
  }

  Future<void> setStatementPeriod(String period) async {
    if (state.statementPeriod == period) return;
    emit(state.copyWith(statementPeriod: period, tabLoading: true));
    try {
      final rows = await _repo.fetchStatements(code, period: period);
      if (!isClosed) emit(state.copyWith(statements: rows));
    } catch (_) {}
    if (!isClosed && state.statementPeriod == period) {
      emit(state.copyWith(tabLoading: false));
    }
  }

  Future<void> toggleReplay() async {
    if (state.replayActive) {
      _stopReplayTimer();
      emit(state.copyWith(replayActive: false, replayPlaying: false));
      return;
    }
    try {
      final data = await _repo.fetchReplay(code, timeframe: state.timeframe);
      if (isClosed || data.frames.isEmpty) return;
      emit(
        state.copyWith(
          replayActive: true,
          replayData: data,
          replayIndex: data.frames.length > 20 ? 19 : 0,
          replayPlaying: false,
        ),
      );
    } catch (_) {}
  }

  void replayStepForward() {
    final data = state.replayData;
    if (data == null || data.frames.isEmpty) return;
    if (state.replayIndex + 1 < data.frames.length) {
      emit(state.copyWith(replayIndex: state.replayIndex + 1));
    } else {
      _stopReplayTimer();
      emit(state.copyWith(replayPlaying: false));
    }
  }

  void replayReset() {
    _stopReplayTimer();
    emit(state.copyWith(replayIndex: 0, replayPlaying: false));
  }

  void replayPlayPause() {
    if (state.replayPlaying) {
      _stopReplayTimer();
      emit(state.copyWith(replayPlaying: false));
      return;
    }
    emit(state.copyWith(replayPlaying: true));
    _replayTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => replayStepForward(),
    );
  }

  void _stopReplayTimer() {
    _replayTimer?.cancel();
    _replayTimer = null;
  }

  @override
  Future<void> close() {
    _stopReplayTimer();
    _tickSub?.cancel();
    _wsHub.unsubscribe([code.toUpperCase()]);
    return super.close();
  }
}
