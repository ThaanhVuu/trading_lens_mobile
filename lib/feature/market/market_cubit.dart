import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum MarketTab { board, indexesGroups, screener }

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
  }) => MarketState(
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
      );
      if (isClosed || generation != _boardGeneration) return;
      // Trong phiên, bảng REST là giá đã lưu nên chậm hơn giá đã nhận qua WS.
      final latest = _wsHub.isMarketOpen
          ? _wsHub.latestTicks
          : const <String, PriceTick>{};
      final fetched = [
        for (final row in res.page.items)
          latest[row.code] == null ? row : row.copyWithTick(latest[row.code]!),
      ];
      final merged = reset ? fetched : [...state.boardRows, ...fetched];
      _syncWsSubscriptions(merged.map((e) => e.code));
      emit(
        state.copyWith(
          status: RequestStatus.success,
          boardRows: merged,
          boardPage: res.page.page,
          boardHasMore: res.page.hasMore,
          loadingMore: false,
        ),
      );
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
          indexes: results[0] as List<IndexSummary>,
          groups: results[1] as List<GroupSummary>,
        ),
      );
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

  void _syncWsSubscriptions(Iterable<String> codes) {
    final next = codes.map((e) => e.toUpperCase()).take(50).toSet();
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
    if (isClosed || state.boardRows.isEmpty) return;
    final idx = state.boardRows.indexWhere((r) => r.code == tick.code);
    if (idx < 0) return;
    final updated = List<BoardRow>.of(state.boardRows);
    updated[idx] = updated[idx].copyWithTick(tick);
    emit(state.copyWith(boardRows: updated));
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
