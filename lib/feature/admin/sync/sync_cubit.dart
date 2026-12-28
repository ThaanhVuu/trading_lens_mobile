import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SyncState extends Equatable {
  const SyncState({
    this.loading = false,
    this.submitting = false,
    this.stopping = false,
    this.status,
    this.runs = const [],
    this.jwks,
    this.error,
    this.actionMessage,
    this.actionError,
  });

  final bool loading;
  final bool submitting;
  final bool stopping;
  final SyncStatus? status;
  final List<SyncRun> runs;
  final JwksInfo? jwks;
  final ApiException? error;
  final String? actionMessage;
  final ApiException? actionError;

  bool get isRunning => status?.running == true;

  SyncState copyWith({
    bool? loading,
    bool? submitting,
    bool? stopping,
    SyncStatus? status,
    List<SyncRun>? runs,
    JwksInfo? jwks,
    ApiException? error,
    bool clearError = false,
    String? actionMessage,
    bool clearActionMessage = false,
    ApiException? actionError,
    bool clearActionError = false,
  }) {
    return SyncState(
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      stopping: stopping ?? this.stopping,
      status: status ?? this.status,
      runs: runs ?? this.runs,
      jwks: jwks ?? this.jwks,
      error: clearError ? null : (error ?? this.error),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
    loading,
    submitting,
    stopping,
    status,
    runs,
    jwks,
    error,
    actionMessage,
    actionError,
  ];
}

class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._repository) : super(const SyncState());

  final SyncRepository _repository;
  Timer? _pollTimer;

  Future<void> loadAll({bool silent = false}) async {
    if (!silent) {
      emit(state.copyWith(loading: true, clearError: true));
    }
    try {
      final results = await Future.wait<Object?>([
        _repository.getStatus(),
        _repository.listRuns(limit: 50),
        _safeGetJwks(),
      ]);
      final status = results[0] as SyncStatus;
      final runs = results[1] as List<SyncRun>;
      final jwks = results[2] as JwksInfo?;

      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          status: status,
          runs: runs,
          jwks: jwks,
          clearError: true,
        ),
      );
      _syncPolling(status.running);
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, error: e));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: const ApiException(ApiException.unknown),
        ),
      );
    }
  }

  Future<JwksInfo?> _safeGetJwks() async {
    try {
      return await _repository.getJwks();
    } catch (_) {
      return state.jwks;
    }
  }

  Future<void> refreshStatus() async {
    final wasRunning = state.isRunning;
    try {
      final status = await _repository.getStatus();
      if (isClosed) return;
      emit(state.copyWith(status: status, clearError: true));
      _syncPolling(status.running);

      if (wasRunning && !status.running) {
        final runs = await _repository.listRuns(limit: 50);
        if (!isClosed) {
          emit(state.copyWith(runs: runs));
        }
      }
    } catch (_) {
      // Keep current snapshot on transient poll failures.
    }
  }

  void _syncPolling(bool running) {
    if (running) {
      _pollTimer ??= Timer.periodic(
        const Duration(seconds: 4),
        (_) => refreshStatus(),
      );
    } else {
      _cancelPolling();
    }
  }

  void _cancelPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> runClusterEod() =>
      _trigger(jobs: SyncJobType.clusterEod, label: 'giá cuối ngày');

  Future<void> runClusterMinutes() =>
      _trigger(jobs: SyncJobType.clusterMinutes, label: 'giá theo phút');

  Future<void> runClusterReference() =>
      _trigger(jobs: SyncJobType.clusterReference, label: 'dữ liệu gốc');

  Future<void> runClusterNews() =>
      _trigger(jobs: SyncJobType.clusterNews, label: 'tin tức');

  Future<void> runSingleJob(String jobCode) =>
      _trigger(jobs: [jobCode], label: jobCode);

  Future<void> runCustom({
    required List<String> jobs,
    String? from,
    String? to,
    List<String>? symbols,
    List<String>? indexes,
    bool async = true,
  }) => _trigger(
    jobs: jobs,
    from: from,
    to: to,
    symbols: symbols,
    indexes: indexes,
    async: async,
    label: jobs.isEmpty ? 'toàn bộ dữ liệu' : '${jobs.length} loại dữ liệu',
  );

  Future<void> _trigger({
    required List<String> jobs,
    required String label,
    String? from,
    String? to,
    List<String>? symbols,
    List<String>? indexes,
    bool async = true,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        clearActionError: true,
        clearActionMessage: true,
      ),
    );
    try {
      await _repository.run(
        jobs: jobs,
        from: from,
        to: to,
        symbols: symbols,
        indexes: indexes,
        async: async,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          submitting: false,
          actionMessage: 'Đã gửi lệnh chạy $label.',
        ),
      );
      await loadAll(silent: true);
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(submitting: false, actionError: e));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          submitting: false,
          actionError: const ApiException(ApiException.unknown),
        ),
      );
    }
  }

  Future<void> stop() async {
    emit(
      state.copyWith(
        stopping: true,
        clearActionError: true,
        clearActionMessage: true,
      ),
    );
    try {
      final status = await _repository.stop();
      if (isClosed) return;
      emit(
        state.copyWith(
          stopping: false,
          status: status,
          actionMessage: 'Đã gửi yêu cầu dừng khẩn.',
        ),
      );
      _syncPolling(status.running);
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(stopping: false, actionError: e));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          stopping: false,
          actionError: const ApiException(ApiException.unknown),
        ),
      );
    }
  }

  void clearActionFeedback() {
    emit(state.copyWith(clearActionMessage: true, clearActionError: true));
  }

  @override
  Future<void> close() {
    _cancelPolling();
    return super.close();
  }
}
