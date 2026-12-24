import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RankingTab { picks, journal, watchlist }

class RankingState {
  const RankingState({
    this.status = RequestStatus.idle,
    this.models = const [],
    this.selectedId,
    this.tab = RankingTab.picks,
    this.picks,
    this.curve = const [],
    this.journal,
    this.watchlist = const [],
    this.subscriptions = const {},
    this.signedIn = false,
    this.errorKey,
  });

  final RequestStatus status;
  final List<RankingModel> models;
  final String? selectedId;
  final RankingTab tab;
  final RankingPicks? picks;
  final List<CurvePoint> curve;
  final RankingJournal? journal;
  final List<RankingPick> watchlist;
  final Set<String> subscriptions;
  final bool signedIn;
  final String? errorKey;

  RankingModel? get selected {
    for (final model in models) {
      if (model.id == selectedId) return model;
    }
    return null;
  }

  RankingState copyWith({
    RequestStatus? status,
    List<RankingModel>? models,
    String? selectedId,
    RankingTab? tab,
    RankingPicks? picks,
    List<CurvePoint>? curve,
    RankingJournal? journal,
    List<RankingPick>? watchlist,
    Set<String>? subscriptions,
    bool? signedIn,
    String? errorKey,
  }) => RankingState(
    status: status ?? this.status,
    models: models ?? this.models,
    selectedId: selectedId ?? this.selectedId,
    tab: tab ?? this.tab,
    picks: picks ?? this.picks,
    curve: curve ?? this.curve,
    journal: journal ?? this.journal,
    watchlist: watchlist ?? this.watchlist,
    subscriptions: subscriptions ?? this.subscriptions,
    signedIn: signedIn ?? this.signedIn,
    errorKey: errorKey,
  );
}

class RankingCubit extends Cubit<RankingState> {
  RankingCubit(this._repo, this._prefs) : super(const RankingState());

  static const _modelKey = 'ranking_model';

  final RankingRepository _repo;
  final SharedPreferences _prefs;

  /// Đổi model giữa chừng thì bỏ kết quả của lần tải cũ.
  int _request = 0;

  Future<void> load({required bool signedIn}) async {
    emit(state.copyWith(status: RequestStatus.loading, signedIn: signedIn));
    try {
      final models = await _repo.models();
      final subscriptions = signedIn
          ? await _repo.subscriptions()
          : <String>{};
      if (isClosed) return;
      if (models.isEmpty) {
        emit(state.copyWith(status: RequestStatus.success, models: models));
        return;
      }
      final saved = _prefs.getString(_modelKey);
      final id = models.any((m) => m.id == saved)
          ? saved!
          : models.firstWhere((m) => m.primary, orElse: () => models.first).id;
      emit(state.copyWith(models: models, subscriptions: subscriptions));
      await select(id);
    } on ApiException catch (e) {
      _fail(e);
    }
  }

  Future<void> select(String modelId) async {
    final request = ++_request;
    await _prefs.setString(_modelKey, modelId);
    if (isClosed) return;
    emit(
      RankingState(
        status: RequestStatus.loading,
        models: state.models,
        selectedId: modelId,
        tab: state.tab,
        subscriptions: state.subscriptions,
        signedIn: state.signedIn,
      ),
    );
    try {
      final picks = await _repo.picks(modelId);
      final curve = await _repo.performance(modelId);
      final journal = await _repo.journal(modelId);
      final watchlist = state.signedIn
          ? await _repo.watchlistScores(modelId)
          : <RankingPick>[];
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          picks: picks,
          curve: curve,
          journal: journal,
          watchlist: watchlist,
        ),
      );
    } on ApiException catch (e) {
      if (request == _request) _fail(e);
    }
  }

  void setTab(RankingTab tab) => emit(state.copyWith(tab: tab));

  Future<void> toggleSubscription() async {
    final id = state.selectedId;
    if (id == null || !state.signedIn) return;
    final subscribe = !state.subscriptions.contains(id);
    try {
      await _repo.setSubscribed(id, subscribe);
      if (isClosed) return;
      final next = {...state.subscriptions};
      subscribe ? next.add(id) : next.remove(id);
      emit(state.copyWith(subscriptions: next));
    } on ApiException catch (e) {
      _fail(e);
    }
  }

  void _fail(ApiException e) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: RequestStatus.failure,
        errorKey: e.code.replaceAll('.', '_'),
      ),
    );
  }
}
