import 'package:byte_trading_mobile/core/util/market_format.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class WatchlistAlertState extends Equatable {
  const WatchlistAlertState({
    this.tab = 0,
    this.status = RequestStatus.idle,
    this.watchlists = const [],
    this.selectedWatchlistId,
    this.alerts = const [],
    this.events = const [],
    this.errorKey,
    this.message,
  });

  final int tab;
  final RequestStatus status;
  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final List<PriceAlert> alerts;
  final List<AlertEvent> events;
  final String? errorKey;
  final String? message;

  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    if (selectedWatchlistId == null) return watchlists.first;
    return watchlists.firstWhere(
      (w) => w.id == selectedWatchlistId,
      orElse: () => watchlists.first,
    );
  }

  WatchlistAlertState copyWith({
    int? tab,
    RequestStatus? status,
    List<Watchlist>? watchlists,
    String? selectedWatchlistId,
    List<PriceAlert>? alerts,
    List<AlertEvent>? events,
    String? errorKey,
    String? message,
    bool clearError = false,
    bool clearMessage = false,
  }) => WatchlistAlertState(
    tab: tab ?? this.tab,
    status: status ?? this.status,
    watchlists: watchlists ?? this.watchlists,
    selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
    alerts: alerts ?? this.alerts,
    events: events ?? this.events,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    message: clearMessage ? null : (message ?? this.message),
  );

  @override
  List<Object?> get props => [
    tab,
    status,
    watchlists,
    selectedWatchlistId,
    alerts,
    events,
    errorKey,
    message,
  ];
}

class WatchlistAlertCubit extends Cubit<WatchlistAlertState> {
  WatchlistAlertCubit(this._repo, this._wsHub)
    : super(const WatchlistAlertState()) {
    _tickSub = _wsHub.tickStream.listen(_onTick);
  }

  final WatchlistAlertRepository _repo;
  final MarketWsHub _wsHub;
  StreamSubscription<PriceTick>? _tickSub;
  final Set<String> _subscribed = {};

  void setTab(int tab) => emit(state.copyWith(tab: tab));

  void selectWatchlist(String id) {
    emit(state.copyWith(selectedWatchlistId: id));
    _syncSubs();
  }

  /// Xoá dữ liệu của người dùng cũ khi đăng xuất.
  void reset() {
    if (_subscribed.isNotEmpty) {
      _wsHub.unsubscribe(_subscribed);
      _subscribed.clear();
    }
    emit(const WatchlistAlertState());
  }

  Future<void> loadAll() async {
    emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _repo.listWatchlists(),
        _repo.listAlerts(),
        _repo.listAlertEvents(limit: 50),
      ]);
      if (isClosed) return;
      final lists = results[0] as List<Watchlist>;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          watchlists: lists,
          selectedWatchlistId:
              state.selectedWatchlistId ??
              (lists.isNotEmpty ? lists.first.id : null),
          alerts: results[1] as List<PriceAlert>,
          events: results[2] as List<AlertEvent>,
        ),
      );
      _syncSubs();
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

  Future<void> createWatchlist(String name) async {
    if (name.trim().isEmpty) return;
    try {
      final created = await _repo.createWatchlist(name);
      if (isClosed) return;
      emit(
        state.copyWith(
          watchlists: [...state.watchlists, created],
          selectedWatchlistId: created.id,
        ),
      );
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> renameWatchlist(String id, String name) async {
    if (name.trim().isEmpty) return;
    try {
      final updated = await _repo.renameWatchlist(id, name);
      if (!isClosed) _replaceWatchlist(updated);
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> deleteWatchlist(String id) async {
    try {
      await _repo.deleteWatchlist(id);
      if (isClosed) return;
      final remaining = state.watchlists.where((w) => w.id != id).toList();
      emit(
        state.copyWith(
          watchlists: remaining,
          selectedWatchlistId: remaining.isNotEmpty ? remaining.first.id : null,
        ),
      );
      _syncSubs();
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> addSymbol(String code) async {
    final active = state.activeWatchlist;
    if (active == null || code.trim().isEmpty) return;
    try {
      final updated = await _repo.addSymbol(active.id, code);
      if (isClosed) return;
      _replaceWatchlist(updated);
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> removeSymbol(String code) async {
    final active = state.activeWatchlist;
    if (active == null) return;
    try {
      final updated = await _repo.removeSymbol(active.id, code);
      if (isClosed) return;
      _replaceWatchlist(updated);
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> createAlert({
    required String symbol,
    required String metric,
    required String operator,
    required double threshold,
    String? note,
    List<AlertCondition> extra = const [],
    int? repeatHours,
  }) async {
    try {
      final created = await _repo.createAlert(
        symbol: symbol,
        metric: metric,
        operator: operator,
        threshold: threshold,
        note: note,
        extra: extra,
        repeatHours: repeatHours,
      );
      if (isClosed) return;
      emit(state.copyWith(alerts: [created, ...state.alerts]));
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> toggleAlertStatus(PriceAlert alert) async {
    final next = alert.status == 'ACTIVE' ? 'PAUSED' : 'ACTIVE';
    try {
      final updated = await _repo.updateAlertStatus(alert.id, next);
      if (isClosed) return;
      emit(
        state.copyWith(
          alerts: state.alerts
              .map((a) => a.id == alert.id ? updated : a)
              .toList(),
        ),
      );
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> deleteAlert(String id) async {
    try {
      await _repo.deleteAlert(id);
      if (isClosed) return;
      emit(
        state.copyWith(alerts: state.alerts.where((a) => a.id != id).toList()),
      );
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> evaluateNow() async {
    try {
      final triggered = await _repo.evaluateAlerts();
      final events = await _repo.listAlertEvents(limit: 50);
      if (isClosed) return;
      emit(
        state.copyWith(
          events: events,
          message: MarketFormat.english
              ? 'Checked: $triggered alerts triggered'
              : 'Đã kiểm tra: $triggered cảnh báo kích hoạt',
        ),
      );
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  Future<void> linkTelegram() async {
    try {
      final url = await _repo.createTelegramLink();
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } on ApiException catch (e) {
      if (!isClosed) emit(state.copyWith(errorKey: e.l10nKey));
    }
  }

  void clearNotice() =>
      emit(state.copyWith(clearError: true, clearMessage: true));

  void _replaceWatchlist(Watchlist updated) {
    final lists = state.watchlists
        .map((w) => w.id == updated.id ? updated : w)
        .toList();
    emit(state.copyWith(watchlists: lists));
    _syncSubs();
  }

  void _syncSubs() {
    final active = state.activeWatchlist;
    final next = active == null
        ? <String>{}
        : active.items.map((e) => e.code.toUpperCase()).toSet();
    final rem = _subscribed.difference(next);
    final add = next.difference(_subscribed);
    if (rem.isNotEmpty) {
      _wsHub.unsubscribe(rem);
      _subscribed.removeAll(rem);
    }
    if (add.isNotEmpty) {
      _wsHub.subscribe(add);
      _subscribed.addAll(add);
    }
  }

  void _onTick(PriceTick tick) {
    if (isClosed || state.watchlists.isEmpty) return;
    final updatedLists = state.watchlists.map((w) {
      final idx = w.items.indexWhere((i) => i.code == tick.code);
      if (idx < 0) return w;
      final items = List<WatchlistItem>.of(w.items);
      items[idx] = items[idx].copyWithTick(tick);
      return Watchlist(
        id: w.id,
        name: w.name,
        symbolCount: w.symbolCount,
        items: items,
      );
    }).toList();
    emit(state.copyWith(watchlists: updatedLists));
  }

  @override
  Future<void> close() {
    _tickSub?.cancel();
    if (_subscribed.isNotEmpty) {
      _wsHub.unsubscribe(_subscribed);
      _subscribed.clear();
    }
    return super.close();
  }
}
