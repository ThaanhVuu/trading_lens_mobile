import 'dart:async';

import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminDashboardState extends Equatable {
  const AdminDashboardState({
    this.status = RequestStatus.idle,
    this.errorKey,
    this.actionMessage,
    this.actionBusy = false,
    this.jwks,
    this.marketOverview,
    this.wsConnected = false,
    this.syncStatus,
    this.recentRuns = const [],
    this.totalManagedUsers = 0,
    this.activeUsersCount = 0,
    this.lockedUsersCount = 0,
    this.recentUsers = const [],
    this.totalGroups = 0,
    this.activeGroupsCount = 0,
    this.lockedGroupsCount = 0,
    this.totalPermissionsCatalog = 0,
  });

  final RequestStatus status;
  final String? errorKey;
  final String? actionMessage;
  final bool actionBusy;
  final JwksInfo? jwks;
  final MarketOverview? marketOverview;
  final bool wsConnected;
  final SyncStatus? syncStatus;
  final List<SyncRun> recentRuns;
  final int totalManagedUsers;
  final int activeUsersCount;
  final int lockedUsersCount;
  final List<ManagedUserSummary> recentUsers;
  final int totalGroups;
  final int activeGroupsCount;
  final int lockedGroupsCount;
  final int totalPermissionsCatalog;

  List<SyncRun> get failedRuns {
    final byJob = <String, SyncRun>{};
    final statusLatest = syncStatus?.latestRuns ?? const {};
    for (final entry in statusLatest.entries) {
      final st = entry.value.status.toUpperCase();
      if (st == 'FAILED' || st == 'ERROR') {
        byJob[entry.key] = entry.value;
      }
    }
    for (final run in recentRuns) {
      final st = run.status.toUpperCase();
      if ((st == 'FAILED' || st == 'ERROR') && !byJob.containsKey(run.job)) {
        byJob[run.job] = run;
      }
    }
    return byJob.values.toList();
  }

  AdminDashboardState copyWith({
    RequestStatus? status,
    String? errorKey,
    String? actionMessage,
    bool? actionBusy,
    JwksInfo? jwks,
    MarketOverview? marketOverview,
    bool? wsConnected,
    SyncStatus? syncStatus,
    List<SyncRun>? recentRuns,
    int? totalManagedUsers,
    int? activeUsersCount,
    int? lockedUsersCount,
    List<ManagedUserSummary>? recentUsers,
    int? totalGroups,
    int? activeGroupsCount,
    int? lockedGroupsCount,
    int? totalPermissionsCatalog,
    bool clearError = false,
    bool clearActionMessage = false,
  }) => AdminDashboardState(
    status: status ?? this.status,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    actionMessage: clearActionMessage
        ? null
        : (actionMessage ?? this.actionMessage),
    actionBusy: actionBusy ?? this.actionBusy,
    jwks: jwks ?? this.jwks,
    marketOverview: marketOverview ?? this.marketOverview,
    wsConnected: wsConnected ?? this.wsConnected,
    syncStatus: syncStatus ?? this.syncStatus,
    recentRuns: recentRuns ?? this.recentRuns,
    totalManagedUsers: totalManagedUsers ?? this.totalManagedUsers,
    activeUsersCount: activeUsersCount ?? this.activeUsersCount,
    lockedUsersCount: lockedUsersCount ?? this.lockedUsersCount,
    recentUsers: recentUsers ?? this.recentUsers,
    totalGroups: totalGroups ?? this.totalGroups,
    activeGroupsCount: activeGroupsCount ?? this.activeGroupsCount,
    lockedGroupsCount: lockedGroupsCount ?? this.lockedGroupsCount,
    totalPermissionsCatalog:
        totalPermissionsCatalog ?? this.totalPermissionsCatalog,
  );

  @override
  List<Object?> get props => [
    status,
    errorKey,
    actionMessage,
    actionBusy,
    jwks,
    marketOverview,
    wsConnected,
    syncStatus,
    recentRuns,
    totalManagedUsers,
    activeUsersCount,
    lockedUsersCount,
    recentUsers,
    totalGroups,
    activeGroupsCount,
    lockedGroupsCount,
    totalPermissionsCatalog,
  ];
}

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  AdminDashboardCubit({
    required this._syncRepo,
    required this._iamRepo,
    required this._overviewRepo,
    required this._wsHub,
  }) : super(AdminDashboardState(wsConnected: _wsHub.isConnected)) {
    _connSub = _wsHub.connectionStream.listen((connected) {
      if (!isClosed) emit(state.copyWith(wsConnected: connected));
    });
  }

  final SyncRepository _syncRepo;
  final IamRepository _iamRepo;
  final OverviewRepository _overviewRepo;
  final MarketWsHub _wsHub;

  StreamSubscription<bool>? _connSub;
  Timer? _pollTimer;

  Future<void> loadDashboard(UserProfile? user) async {
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        clearError: true,
        wsConnected: _wsHub.isConnected,
      ),
    );

    JwksInfo? jwks = state.jwks;
    MarketOverview? overview = state.marketOverview;
    SyncStatus? syncStatus = state.syncStatus;
    List<SyncRun> recentRuns = state.recentRuns;
    var totalUsers = state.totalManagedUsers;
    var activeUsers = state.activeUsersCount;
    var lockedUsers = state.lockedUsersCount;
    List<ManagedUserSummary> recentUsers = state.recentUsers;
    var totalGroups = state.totalGroups;
    var activeGroups = state.activeGroupsCount;
    var lockedGroups = state.lockedGroupsCount;
    var totalPerms = state.totalPermissionsCatalog;

    final tasks = <Future<void>>[
      _safe(() async => jwks = await _syncRepo.getJwks()),
      _safe(
        () async =>
            overview = await _overviewRepo.fetchMarketOverview(topLimit: 3),
      ),
    ];

    if (user?.canAccessSync ?? false) {
      tasks.add(_safe(() async => syncStatus = await _syncRepo.getStatus()));
      tasks.add(
        _safe(() async => recentRuns = await _syncRepo.listRuns(limit: 8)),
      );
    }

    if (user?.canAccessIamUsers ?? false) {
      tasks.add(
        _safe(() async {
          final page = await _iamRepo.listUsers(page: 0, size: 10);
          totalUsers = page.totalElements;
          recentUsers = page.items.take(5).toList();
        }),
      );
      tasks.add(
        _safe(() async {
          final page = await _iamRepo.listUsers(
            status: 'ACTIVE',
            page: 0,
            size: 1,
          );
          activeUsers = page.totalElements;
        }),
      );
      tasks.add(
        _safe(() async {
          final page = await _iamRepo.listUsers(
            status: 'LOCK',
            page: 0,
            size: 1,
          );
          lockedUsers = page.totalElements;
        }),
      );
    }

    if (user?.canAccessIamGroups ?? false) {
      tasks.add(
        _safe(() async {
          final page = await _iamRepo.listPermissionGroups(page: 0, size: 100);
          totalGroups = page.totalElements > 0
              ? page.totalElements
              : page.items.length;
          activeGroups = page.items.where((g) => g.isActive).length;
          lockedGroups = page.items
              .where((g) => (g.status ?? '').toUpperCase() == 'LOCK')
              .length;
        }),
      );
      tasks.add(
        _safe(() async {
          final catalog = await _iamRepo.getPermissionsCatalog();
          totalPerms = catalog.length;
        }),
      );
    }

    await Future.wait(tasks);
    if (isClosed) return;

    emit(
      state.copyWith(
        status: RequestStatus.success,
        jwks: jwks,
        marketOverview: overview,
        syncStatus: syncStatus,
        recentRuns: recentRuns,
        totalManagedUsers: totalUsers,
        activeUsersCount: activeUsers,
        lockedUsersCount: lockedUsers,
        recentUsers: recentUsers,
        totalGroups: totalGroups,
        activeGroupsCount: activeGroups,
        lockedGroupsCount: lockedGroups,
        totalPermissionsCatalog: totalPerms,
      ),
    );

    _updatePolling(syncStatus?.running ?? false);
  }

  Future<void> triggerQuickEod(UserProfile? user) => _runJobs(
    jobs: SyncJobType.clusterEod,
    label: 'giá cuối ngày',
    user: user,
  );

  Future<void> triggerQuickNews(UserProfile? user) =>
      _runJobs(jobs: SyncJobType.clusterNews, label: 'Tin tức', user: user);

  Future<void> retryJob(String jobCode, UserProfile? user) =>
      _runJobs(jobs: [jobCode], label: jobCode, user: user);

  Future<void> _runJobs({
    required List<String> jobs,
    required String label,
    required UserProfile? user,
  }) async {
    emit(
      state.copyWith(
        actionBusy: true,
        clearError: true,
        clearActionMessage: true,
      ),
    );
    try {
      await _syncRepo.run(jobs: jobs);
      if (isClosed) return;
      emit(
        state.copyWith(
          actionBusy: false,
          actionMessage: 'Đã kích hoạt đồng bộ $label.',
        ),
      );
      await loadDashboard(user);
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionBusy: false, errorKey: e.l10nKey));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(actionBusy: false, errorKey: ApiException.unknown));
      }
    }
  }

  Future<void> emergencyStop() async {
    emit(
      state.copyWith(
        actionBusy: true,
        clearError: true,
        clearActionMessage: true,
      ),
    );
    try {
      final status = await _syncRepo.stop();
      if (isClosed) return;
      emit(
        state.copyWith(
          actionBusy: false,
          syncStatus: status,
          actionMessage: 'Đã gửi yêu cầu dừng khẩn cấp.',
        ),
      );
      _updatePolling(status.running);
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(state.copyWith(actionBusy: false, errorKey: e.l10nKey));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(actionBusy: false, errorKey: ApiException.unknown));
      }
    }
  }

  void clearNotice() =>
      emit(state.copyWith(clearError: true, clearActionMessage: true));

  void _updatePolling(bool shouldPoll) {
    if (!shouldPoll) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }
    _pollTimer ??= Timer.periodic(const Duration(seconds: 4), (_) async {
      try {
        final status = await _syncRepo.getStatus();
        final runs = await _syncRepo.listRuns(limit: 8);
        if (isClosed) return;
        emit(state.copyWith(syncStatus: status, recentRuns: runs));
        if (!status.running) {
          _pollTimer?.cancel();
          _pollTimer = null;
        }
      } catch (_) {}
    });
  }

  Future<void> _safe(Future<void> Function() task) async {
    try {
      await task();
    } catch (_) {
      // Partial-permission safety: individual section failures do not block dashboard.
    }
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _connSub?.cancel();
    return super.close();
  }
}
