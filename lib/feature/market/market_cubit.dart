import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum MarketTab { board, indexesGroups, screener, crypto }

class MarketState extends Equatable {
  const MarketState({
    this.tab = MarketTab.board,
    this.status = RequestStatus.idle,
    this.errorKey,
    this.searchQuery = '',
    this.exchange,
    this.sort = 'value',
    this.order = 'desc',
    this.boardRows = const [],
    this.boardPage = 0,
    this.boardHasMore = false,
    this.loadingMore = false,
    this.wsConnected = false,
    this.marketOpen = false,
    this.indexes = const [],
    this.groups = const [],
    this.screenerRows = const [],
    this.screenerPreset = 'all',
    this.criteria = const ScreenerCriteria(),
    this.screenerHasMore = false,
    this.date,
  });

  final MarketTab tab;
  final RequestStatus status;
  final String? errorKey;
  final String searchQuery;
  final String? exchange;
  final String sort;
  final String order;
  final List<BoardRow> boardRows;
  final int boardPage;
  final bool boardHasMore;
  final bool loadingMore;
  final bool wsConnected;
  final bool marketOpen;

  /// Giá chỉ đang chạy khi vừa nối được máy chủ vừa trong phiên.
  bool get isLive => wsConnected && marketOpen;
  final List<IndexSummary> indexes;
  final List<GroupSummary> groups;
  final List<ScreenerRow> screenerRows;
  final String screenerPreset;
  final ScreenerCriteria criteria;
  final bool screenerHasMore;

  /// Ngày xem lại của bảng giá; null là mới nhất.
  final DateTime? date;

  MarketState copyWith({
    MarketTab? tab,
    RequestStatus? status,
    String? errorKey,
    String? searchQuery,
    String? exchange,
    bool clearExchange = false,
    String? sort,
    String? order,
    List<BoardRow>? boardRows,
    int? boardPage,
    bool? boardHasMore,
    bool? loadingMore,
    bool? wsConnected,
    bool? marketOpen,
    List<IndexSummary>? indexes,
    List<GroupSummary>? groups,
    List<ScreenerRow>? screenerRows,
    String? screenerPreset,
    ScreenerCriteria? criteria,
    bool? screenerHasMore,
    bool clearError = false,
    DateTime? date,
    bool clearDate = false,
  }) => MarketState(
    date: clearDate ? null : (date ?? this.date),
    tab: tab ?? this.tab,
    status: status ?? this.status,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    searchQuery: searchQuery ?? this.searchQuery,
    exchange: clearExchange ? null : (exchange ?? this.exchange),
    sort: sort ?? this.sort,
    order: order ?? this.order,
    boardRows: boardRows ?? this.boardRows,
    boardPage: boardPage ?? this.boardPage,
    boardHasMore: boardHasMore ?? this.boardHasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    wsConnected: wsConnected ?? this.wsConnected,
    marketOpen: marketOpen ?? this.marketOpen,
    indexes: indexes ?? this.indexes,
    groups: groups ?? this.groups,
    screenerRows: screenerRows ?? this.screenerRows,
    screenerPreset: screenerPreset ?? this.screenerPreset,
    criteria: criteria ?? this.criteria,
    screenerHasMore: screenerHasMore ?? this.screenerHasMore,
  );

  @override
  List<Object?> get props => [
    tab,
    status,
    errorKey,
    searchQuery,
    exchange,
    sort,
    order,
    boardRows,
    boardPage,
    boardHasMore,
    loadingMore,
    wsConnected,
    marketOpen,
    indexes,
    groups,
    screenerRows,
    screenerPreset,
    criteria,
    screenerHasMore,
    date,
  ];
}

class MarketCubit extends Cubit<MarketState> {
  MarketCubit(this._repo, this._wsHub) : super(const MarketState()) {
    _tickSub = _wsHub.tickStream.listen(_onTick);
    _sessionSub = _wsHub.sessionStream.listen((open) {
      if (!isClosed) emit(state.copyWith(marketOpen: open));
    });
    _connSub = _wsHub.connectionStream.listen((connected) {
      if (!isClosed) emit(state.copyWith(wsConnected: connected));
    });
  }

  final MarketRepository _repo;
  final MarketWsHub _wsHub;

  StreamSubscription<PriceTick>? _tickSub;
  StreamSubscription<bool>? _connSub;
  StreamSubscription<bool>? _sessionSub;
  Timer? _searchDebounce;

  /// Bumped on every reset so a late response cannot overwrite a newer filter.
  int _boardGeneration = 0;
  final Set<String> _subscribedSymbols = {};

  Future<void> loadInitial() async {
    emit(
      state.copyWith(
        wsConnected: _wsHub.isConnected,
        marketOpen: _wsHub.isMarketOpen,
      ),
    );
    await loadBoard(reset: true);
  }

  void setTab(MarketTab tab) {
    emit(state.copyWith(tab: tab));
    if (tab == MarketTab.indexesGroups && state.indexes.isEmpty) {
      loadIndexesAndGroups();
    } else if (tab == MarketTab.screener && state.screenerRows.isEmpty) {
      loadScreener(state.criteria, preset: state.screenerPreset);
    }
  }

  /// The search box filters the board itself, on top of exchange and sort.
  void onSearchChanged(String query) {
    final trimmed = query.trim();
    if (trimmed == state.searchQuery) return;
    _searchDebounce?.cancel();
    // Hiện đang tải ngay từ lúc gõ, không đợi hết thời gian chờ.
    emit(
      state.copyWith(
        searchQuery: trimmed,
        tab: MarketTab.board,
        status: RequestStatus.loading,
        loadingMore: false,
      ),
    );
    if (trimmed.isEmpty) {
      loadBoard(reset: true);
      return;
    }
    // Drop anything still loading for the previous keyword.
    _boardGeneration++;
    _searchDebounce = Timer(SymbolSearchField.debounce, () {
      loadBoard(reset: true);
    });
  }

  void setExchange(String? exchange) {
    emit(state.copyWith(exchange: exchange, clearExchange: exchange == null));
    loadBoard(reset: true);
  }

  void setSort(String sort) {
    final nextOrder = state.sort == sort && state.order == 'desc'
        ? 'asc'
        : 'desc';
    emit(state.copyWith(sort: sort, order: nextOrder));
    loadBoard(reset: true);
  }

  void setDate(DateTime? date) {
    emit(
      state.copyWith(
        date: date,
        clearDate: date == null,
        boardRows: const [],
        boardHasMore: false,
      ),
    );
    _syncWsSubscriptions();
    loadBoard(reset: true);
  }

  Future<void> loadBoard({bool reset = false}) async {
    if (reset) {
      _boardGeneration++;
      emit(
        state.copyWith(
          status: RequestStatus.loading,
          loadingMore: false,
          boardPage: 0,
          clearError: true,
        ),
      );
    } else {
      if (state.loadingMore || !state.boardHasMore) return;
      emit(state.copyWith(loadingMore: true));
    }

    final generation = _boardGeneration;
    final pageToLoad = reset ? 0 : state.boardPage + 1;
    try {
      final res = await _repo.fetchBoard(
        exchange: state.exchange,
        sort: state.sort,
        order: state.order,
        q: state.searchQuery,
        page: pageToLoad,
        size: 50,
        date: apiDate(state.date),
      );
      if (isClosed || generation != _boardGeneration) return;
      final fetched = state.date != null
          ? res.page.items
          : _withLatest(
              res.page.items,
              (r) => r.code,
              (r, tick) => r.copyWithTick(tick),
            );
      // Thứ hạng đổi giữa hai lần tải nên trang sau có thể lặp lại mã đã có.
      final known = {if (!reset) ...state.boardRows.map((r) => r.code)};
      final merged = [
        if (!reset) ...state.boardRows,
        ...fetched.where((r) => !known.contains(r.code)),
      ];
      emit(
        state.copyWith(
          status: RequestStatus.success,
          boardRows: merged,
          boardPage: res.page.page,
          boardHasMore: res.page.hasMore,
          loadingMore: false,
        ),
      );
      _syncWsSubscriptions();
    } on ApiException catch (e) {
      if (isClosed || generation != _boardGeneration) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorKey: e.l10nKey,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed || generation != _boardGeneration) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorKey: ApiException.unknown,
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadIndexesAndGroups() async {
    emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _repo.fetchIndexes(),
        _repo.fetchGroups(),
      ]);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          indexes: _withLatest(
            results[0] as List<IndexSummary>,
            (i) => i.symbol,
            (i, tick) => i.copyWithTick(tick),
          ),
          groups: results[1] as List<GroupSummary>,
        ),
      );
      _syncWsSubscriptions();
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: RequestStatus.failure, errorKey: e.l10nKey));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorKey: ApiException.unknown,
        ),
      );
    }
  }

  Future<void> applyScreenerPreset(String preset) {
    final criteria = switch (preset) {
      'oversold' => const ScreenerCriteria(
        maxRsi: 30,
        sort: 'rsi14',
        order: 'asc',
      ),
      'overbought' => const ScreenerCriteria(
        minRsi: 70,
        sort: 'rsi14',
        order: 'desc',
      ),
      'breakout' => const ScreenerCriteria(
        minChangePct: 3,
        sort: 'changePct',
        order: 'desc',
      ),
      'liquidity' => const ScreenerCriteria(
        minVolume: 1000000,
        sort: 'volume',
        order: 'desc',
      ),
      _ => const ScreenerCriteria(),
    };
    return loadScreener(criteria, preset: preset);
  }

  Future<void> loadScreener(
    ScreenerCriteria criteria, {
    String preset = 'custom',
  }) async {
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        criteria: criteria,
        screenerPreset: preset,
        clearError: true,
      ),
    );
    try {
      final res = await _repo.fetchScreener(criteria);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          screenerRows: res.page.items,
          screenerHasMore: res.page.hasMore,
        ),
      );
      _syncWsSubscriptions();
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: RequestStatus.failure, errorKey: e.l10nKey));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorKey: ApiException.unknown,
        ),
      );
    }
  }

  /// Tick đã nhận qua WS mới hơn dữ liệu REST; mã đã được màn khác đăng ký
  /// thì máy chủ cũng không gửi lại giá.
  List<T> _withLatest<T>(
    List<T> rows,
    String Function(T) codeOf,
    T Function(T, PriceTick) apply,
  ) {
    if (!_wsHub.isMarketOpen) return rows;
    final latest = _wsHub.latestTicks;
    return [
      for (final row in rows)
        latest[codeOf(row)] == null ? row : apply(row, latest[codeOf(row)]!),
    ];
  }

  static const _maxRefreshRows = 200;

  /// Xếp hạng và bộ lọc phụ thuộc giá của mọi mã nên phải hỏi lại máy chủ.
  /// Tải ngầm: không hiện vòng xoay, lỗi thì giữ danh sách đang có.
  Future<void> refreshLive() async {
    if (!state.isLive ||
        state.status != RequestStatus.success ||
        state.loadingMore) {
      return;
    }
    try {
      if (state.tab == MarketTab.board &&
          state.date == null &&
          state.sort != 'code' &&
          state.boardRows.isNotEmpty &&
          state.boardRows.length <= _maxRefreshRows) {
        final generation = _boardGeneration;
        final pageAtStart = state.boardPage;
        final res = await _repo.fetchBoard(
          exchange: state.exchange,
          sort: state.sort,
          order: state.order,
          q: state.searchQuery,
          size: (pageAtStart + 1) * 50,
        );
        if (isClosed ||
            generation != _boardGeneration ||
            state.loadingMore ||
            state.boardPage != pageAtStart) {
          return;
        }
        emit(
          state.copyWith(
            boardRows: res.page.items,
            boardHasMore: res.page.hasMore,
          ),
        );
        _syncWsSubscriptions();
      } else if (state.tab == MarketTab.screener) {
        final criteria = state.criteria;
        final res = await _repo.fetchScreener(criteria);
        if (isClosed ||
            !identical(criteria, state.criteria) ||
            state.status != RequestStatus.success) {
          return;
        }
        emit(
          state.copyWith(
            screenerRows: res.page.items,
            screenerHasMore: res.page.hasMore,
          ),
        );
        _syncWsSubscriptions();
      }
    } catch (_) {}
  }

  void _syncWsSubscriptions() {
    final next = {
      if (state.date == null)
        ...state.boardRows.map((r) => r.code.toUpperCase()),
      ...state.indexes.map((i) => i.symbol.toUpperCase()),
      ...state.screenerRows.map((r) => r.code.toUpperCase()),
    };
    final toRemove = _subscribedSymbols.difference(next);
    final toAdd = next.difference(_subscribedSymbols);
    if (toRemove.isNotEmpty) {
      _wsHub.unsubscribe(toRemove);
      _subscribedSymbols.removeAll(toRemove);
    }
    if (toAdd.isNotEmpty) {
      _wsHub.subscribe(toAdd);
      _subscribedSymbols.addAll(toAdd);
    }
  }

  void _onTick(PriceTick tick) {
    if (isClosed || !_subscribedSymbols.contains(tick.code)) return;
    emit(
      state.copyWith(
        boardRows: state.date != null
            ? null
            : _replace(
                state.boardRows,
                (r) => r.code == tick.code,
                (r) => r.copyWithTick(tick),
              ),
        indexes: _replace(
          state.indexes,
          (i) => i.symbol == tick.code,
          (i) => i.copyWithTick(tick),
        ),
        screenerRows: _replace(
          state.screenerRows,
          (r) => r.code == tick.code,
          (r) => r.copyWithTick(tick),
        ),
      ),
    );
  }

  static List<T> _replace<T>(
    List<T> rows,
    bool Function(T) matches,
    T Function(T) update,
  ) {
    final i = rows.indexWhere(matches);
    if (i < 0) return rows;
    return List<T>.of(rows)..[i] = update(rows[i]);
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    _tickSub?.cancel();
    _connSub?.cancel();
    _sessionSub?.cancel();
    if (_subscribedSymbols.isNotEmpty) {
      _wsHub.unsubscribe(_subscribedSymbols);
      _subscribedSymbols.clear();
    }
    return super.close();
  }
}
