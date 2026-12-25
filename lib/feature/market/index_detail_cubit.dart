import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class IndexDetailState extends Equatable {
  const IndexDetailState({
    this.status = RequestStatus.loading,
    this.errorKey,
    this.candles = const [],
    this.memberCount = 0,
    this.rows = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.tick,
  });

  final RequestStatus status;
  final String? errorKey;
  final List<CandlePoint> candles;
  final int memberCount;
  final List<BoardRow> rows;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Giá mới nhất của chính chỉ số, nếu đã nhận được.
  final PriceTick? tick;

  double? get value =>
      tick?.close ?? (candles.isEmpty ? null : candles.last.close);

  double? get changePct {
    if (tick?.changePct != null) return tick!.changePct;
    if (candles.length < 2) return null;
    final last = candles.last.close;
    final prev = candles[candles.length - 2].close;
    if (last == null || prev == null || prev == 0) return null;
    return (last - prev) / prev * 100;
  }

  IndexDetailState copyWith({
    RequestStatus? status,
    String? errorKey,
    List<CandlePoint>? candles,
    int? memberCount,
    List<BoardRow>? rows,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    PriceTick? tick,
  }) => IndexDetailState(
    status: status ?? this.status,
    errorKey: errorKey ?? this.errorKey,
    candles: candles ?? this.candles,
    memberCount: memberCount ?? this.memberCount,
    rows: rows ?? this.rows,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    tick: tick ?? this.tick,
  );

  @override
  List<Object?> get props => [
    status,
    errorKey,
    candles,
    memberCount,
    rows,
    page,
    hasMore,
    loadingMore,
    tick,
  ];
}

class IndexDetailCubit extends Cubit<IndexDetailState> {
  IndexDetailCubit(this._repo, this._wsHub, String code)
    : code = code.toUpperCase(),
      super(const IndexDetailState()) {
    _tickSub = _wsHub.tickStream.listen(_onTick);
  }

  static const pageSize = 50;

  final String code;
  final MarketRepository _repo;
  final MarketWsHub _wsHub;
  late final StreamSubscription<PriceTick> _tickSub;
  final Set<String> _subscribed = {};

  Future<void> load() async {
    emit(const IndexDetailState());
    try {
      final results = await Future.wait([
        _repo.fetchCandles(code),
        _repo.fetchIndexMembers(code),
        _fetchPage(0),
      ]);
      if (isClosed) return;
      final members = results[1] as List<IndexMembers>;
      final page = results[2] as BoardPage;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          candles: results[0] as List<CandlePoint>,
          memberCount: members.isEmpty ? 0 : members.first.symbols.length,
          rows: page.page.items,
          page: page.page.page,
          hasMore: page.page.hasMore,
        ),
      );
      _watch([code, ...page.page.items.map((r) => r.code)]);
    } on ApiException catch (e) {
      _fail(e.l10nKey);
    } catch (_) {
      _fail(ApiException.unknown);
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final next = await _fetchPage(state.page + 1);
      if (isClosed) return;
      final known = state.rows.map((r) => r.code).toSet();
      final added = next.page.items
          .where((r) => !known.contains(r.code))
          .toList();
      emit(
        state.copyWith(
          rows: [...state.rows, ...added],
          page: next.page.page,
          hasMore: next.page.hasMore,
          loadingMore: false,
        ),
      );
      _watch(added.map((r) => r.code));
    } catch (_) {
      // Giữ danh sách đang có; nút "Tải thêm" vẫn còn để thử lại.
      if (!isClosed) emit(state.copyWith(loadingMore: false));
    }
  }

  Future<BoardPage> _fetchPage(int page) =>
      _repo.fetchBoard(index: code, page: page, size: pageSize);

  void _fail(String key) {
    if (isClosed) return;
    emit(state.copyWith(status: RequestStatus.failure, errorKey: key));
  }

  void _watch(Iterable<String> codes) {
    final added = codes
        .map((c) => c.toUpperCase())
        .where(_subscribed.add)
        .toList();
    if (added.isEmpty) return;
    _wsHub.subscribe(added);
    unawaited(_applySnapshot(added));
  }

  /// Mã đã được màn khác đăng ký thì máy chủ không gửi lại snapshot, còn
  /// bảng giá REST không chứa giá trong phiên, nên phải hỏi riêng.
  Future<void> _applySnapshot(List<String> codes) async {
    // Mỗi lần hỏi tối đa 50 mã.
    for (var i = 0; i < codes.length; i += pageSize) {
      try {
        final ticks = await _repo.fetchSnapshot(
          codes.skip(i).take(pageSize).toList(),
        );
        ticks.forEach(_onTick);
      } catch (_) {
        // Không có snapshot thì vẫn còn giá từ bảng và các tick sau.
      }
    }
  }

  List<CandlePoint> _withTick(PriceTick tick) {
    final day = DateTime.tryParse(tick.tradingDate ?? '');
    final candles = state.candles;
    if (day == null || candles.isEmpty || day.isBefore(candles.last.date)) {
      return candles;
    }
    return [
      ...candles.where((c) => c.date.isBefore(day)),
      CandlePoint(date: day, close: tick.close, volume: tick.volume),
    ];
  }

  void _onTick(PriceTick tick) {
    if (isClosed) return;
    if (tick.code == code) {
      emit(state.copyWith(tick: tick, candles: _withTick(tick)));
      return;
    }
    final i = state.rows.indexWhere((r) => r.code == tick.code);
    if (i < 0) return;
    final rows = List<BoardRow>.of(state.rows);
    rows[i] = rows[i].copyWithTick(tick);
    emit(state.copyWith(rows: rows));
  }

  @override
  Future<void> close() {
    _tickSub.cancel();
    if (_subscribed.isNotEmpty) {
      _wsHub.unsubscribe(_subscribed);
      _subscribed.clear();
    }
    return super.close();
  }
}
