import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';

import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OverviewState extends Equatable {
  const OverviewState({
    this.status = RequestStatus.idle,
    this.overview,
    this.industries,
    this.heatmap,
    this.news = const [],
    this.calendar = const [],
    this.topTab = 0,
    this.heatmapKind = 'INDUSTRY',
    this.heatmapMetric = 'tradedValue',
    this.heatmapLoading = false,
    this.errorKey,
    this.date,
    this.digest,
  });

  final RequestStatus status;
  final MarketOverview? overview;
  final IndustryOverview? industries;
  final HeatmapData? heatmap;
  final List<NewsItem> news;
  final List<CalendarEvent> calendar;
  final int topTab;
  final String heatmapKind;
  final String heatmapMetric;
  final bool heatmapLoading;
  final String? errorKey;

  /// Ngày đang xem lại; null là mới nhất.
  final DateTime? date;

  /// Bản tin mới nhất; null khi chưa có, thẻ bản tin được ẩn đi.
  final Digest? digest;

  OverviewState copyWith({
    RequestStatus? status,
    MarketOverview? overview,
    IndustryOverview? industries,
    HeatmapData? heatmap,
    List<NewsItem>? news,
    List<CalendarEvent>? calendar,
    int? topTab,
    String? heatmapKind,
    String? heatmapMetric,
    bool? heatmapLoading,
    String? errorKey,
    Digest? digest,
    bool clearError = false,
  }) => OverviewState(
    date: date,
    digest: digest ?? this.digest,
    status: status ?? this.status,
    overview: overview ?? this.overview,
    industries: industries ?? this.industries,
    heatmap: heatmap ?? this.heatmap,
    news: news ?? this.news,
    calendar: calendar ?? this.calendar,
    topTab: topTab ?? this.topTab,
    heatmapKind: heatmapKind ?? this.heatmapKind,
    heatmapMetric: heatmapMetric ?? this.heatmapMetric,
    heatmapLoading: heatmapLoading ?? this.heatmapLoading,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    status,
    overview,
    industries,
    heatmap,
    news,
    calendar,
    topTab,
    heatmapKind,
    heatmapMetric,
    heatmapLoading,
    errorKey,
    date,
    digest,
  ];
}

class OverviewCubit extends Cubit<OverviewState> {
  OverviewCubit(this._repo, this._wsHub, [this._digests])
    : super(const OverviewState()) {
    _tickSub = _wsHub.tickStream.listen(_onTick);
    _topicSub = _wsHub.topicStream.listen(_onTopic);
  }

  final OverviewRepository _repo;
  final MarketWsHub _wsHub;
  final DigestRepository? _digests;
  StreamSubscription<PriceTick>? _tickSub;
  StreamSubscription<TopicUpdate>? _topicSub;
  Set<String> _subscribed = {};

  void _onTick(PriceTick tick) {
    final overview = state.overview;
    if (isClosed ||
        state.date != null ||
        overview == null ||
        !_subscribed.contains(tick.code)) {
      return;
    }
    emit(state.copyWith(overview: overview.applyTick(tick)));
  }

  void _subscribe(Set<String> codes) {
    _wsHub.subscribe(codes.difference(_subscribed));
    _wsHub.unsubscribe(_subscribed.difference(codes));
    _subscribed = codes;
  }

  @override
  Future<void> close() {
    _tickSub?.cancel();
    _topicSub?.cancel();
    _wsHub.followTopics(const {});
    _wsHub.unsubscribe(_subscribed);
    return super.close();
  }

  Future<void> setDate(DateTime? date) {
    _subscribe(const {});
    _wsHub.followTopics(const {});
    // Bỏ số liệu cũ để không hiện số của ngày này dưới nhãn ngày khác.
    emit(
      OverviewState(
        date: date,
        topTab: state.topTab,
        heatmapKind: state.heatmapKind,
        heatmapMetric: state.heatmapMetric,
      ),
    );
    return loadAll();
  }

  Future<void> loadAll() async {
    final day = state.date;
    emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    if (day == null) unawaited(_loadDigest());
    try {
      final results = await Future.wait([
        _repo.fetchMarketOverview(date: apiDate(day)),
        _repo.fetchIndustryOverview(date: apiDate(day)),
        _repo.fetchHeatmap(
          date: apiDate(day),
          kind: state.heatmapKind,
          metric: state.heatmapMetric,
        ),
        _repo.fetchNews(limit: 12),
        _repo.fetchCalendar(),
      ]);
      if (isClosed || day != state.date) return;
      emit(
        state.copyWith(
          status: RequestStatus.success,
          overview: results[0] as MarketOverview,
          industries: results[1] as IndustryOverview,
          heatmap: results[2] as HeatmapData,
          news: results[3] as List<NewsItem>,
          calendar: results[4] as List<CalendarEvent>,
        ),
      );
      if (day == null) {
        _subscribe((results[0] as MarketOverview).liveCodes);
        _followTopics();
      }
    } on ApiException catch (e) {
      if (isClosed || day != state.date) return;
      emit(state.copyWith(status: RequestStatus.failure, errorKey: e.l10nKey));
    } catch (_) {
      if (isClosed || day != state.date) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorKey: ApiException.unknown,
        ),
      );
    }
  }

  Future<void> refresh() => loadAll();

  /// Tải riêng để bản tin lỗi thì phần còn lại của màn hình vẫn hiện.
  Future<void> _loadDigest() async {
    try {
      final digest = await _digests?.fetch();
      if (!isClosed && digest != null) emit(state.copyWith(digest: digest));
    } on ApiException {
      // Giữ bản tin đang có.
    }
  }

  /// Thứ hạng, hiệu suất ngành và bản đồ nhiệt phụ thuộc giá của mọi mã nên
  /// máy chủ tính rồi tự đẩy trong phiên.
  void _onTopic(TopicUpdate update) {
    if (isClosed ||
        state.date != null ||
        state.status != RequestStatus.success) {
      return;
    }
    if (update.topic == 'overview') {
      final overview = MarketOverview.fromJson(update.data);
      emit(state.copyWith(overview: overview));
      _subscribe(overview.liveCodes);
    } else if (update.topic == 'industries') {
      emit(state.copyWith(industries: IndustryOverview.fromJson(update.data)));
    } else if (update.topic == _heatmapTopic) {
      emit(state.copyWith(heatmap: HeatmapData.fromJson(update.data)));
    }
  }

  String get _heatmapTopic =>
      'heatmap:${state.heatmapKind}:${state.heatmapMetric}';

  void _followTopics() {
    if (state.date != null) return;
    _wsHub.followTopics({'overview', 'industries', _heatmapTopic});
  }

  void setTopTab(int index) => emit(state.copyWith(topTab: index));

  Future<void> setHeatmapKind(String kind) async {
    if (state.heatmapKind == kind) return;
    emit(state.copyWith(heatmapKind: kind));
    await _reloadHeatmap();
  }

  Future<void> setHeatmapMetric(String metric) async {
    if (state.heatmapMetric == metric) return;
    emit(state.copyWith(heatmapMetric: metric));
    await _reloadHeatmap();
  }

  Future<void> _reloadHeatmap() async {
    final kind = state.heatmapKind;
    final metric = state.heatmapMetric;
    final day = state.date;
    bool current() =>
        !isClosed &&
        day == state.date &&
        kind == state.heatmapKind &&
        metric == state.heatmapMetric;
    emit(state.copyWith(heatmapLoading: true));
    try {
      final hm = await _repo.fetchHeatmap(
        date: apiDate(day),
        kind: kind,
        metric: metric,
      );
      if (current()) {
        emit(state.copyWith(heatmap: hm, heatmapLoading: false));
        _followTopics();
      }
    } catch (_) {
      // Keep previous heatmap data on soft filter reload error.
      if (current()) emit(state.copyWith(heatmapLoading: false));
    }
  }
}
