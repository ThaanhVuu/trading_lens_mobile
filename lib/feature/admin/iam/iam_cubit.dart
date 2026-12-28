import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class IamState extends Equatable {
  const IamState({
    this.tabIndex = 0,
    this.loadingGroups = false,
    this.loadingUsers = false,
    this.loadingMoreUsers = false,
    this.submitting = false,
    this.groups = const [],
    this.catalog = const [],
    this.users = const [],
    this.usersPage = 0,
    this.usersTotalPages = 0,
    this.usersTotalElements = 0,
    this.keyword = '',
    this.statusFilter = 'ALL',
    this.groupsError,
    this.usersError,
    this.actionError,
    this.actionMessage,
  });

  final int tabIndex;
  final bool loadingGroups;
  final bool loadingUsers;
  final bool loadingMoreUsers;
  final bool submitting;
  final List<PermissionGroupItem> groups;
  final List<PermissionItem> catalog;
  final List<ManagedUserSummary> users;
  final int usersPage;
  final int usersTotalPages;
  final int usersTotalElements;
  final String keyword;
  final String statusFilter;
  final ApiException? groupsError;
  final ApiException? usersError;
  final ApiException? actionError;
  final String? actionMessage;

  bool get hasMoreUsers => usersPage + 1 < usersTotalPages;

  IamState copyWith({
    int? tabIndex,
    bool? loadingGroups,
    bool? loadingUsers,
    bool? loadingMoreUsers,
    bool? submitting,
    List<PermissionGroupItem>? groups,
    List<PermissionItem>? catalog,
    List<ManagedUserSummary>? users,
    int? usersPage,
    int? usersTotalPages,
    int? usersTotalElements,
    String? keyword,
    String? statusFilter,
    ApiException? groupsError,
    bool clearGroupsError = false,
    ApiException? usersError,
    bool clearUsersError = false,
    ApiException? actionError,
    bool clearActionError = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return IamState(
      tabIndex: tabIndex ?? this.tabIndex,
      loadingGroups: loadingGroups ?? this.loadingGroups,
      loadingUsers: loadingUsers ?? this.loadingUsers,
      loadingMoreUsers: loadingMoreUsers ?? this.loadingMoreUsers,
      submitting: submitting ?? this.submitting,
      groups: groups ?? this.groups,
      catalog: catalog ?? this.catalog,
      users: users ?? this.users,
      usersPage: usersPage ?? this.usersPage,
      usersTotalPages: usersTotalPages ?? this.usersTotalPages,
      usersTotalElements: usersTotalElements ?? this.usersTotalElements,
      keyword: keyword ?? this.keyword,
      statusFilter: statusFilter ?? this.statusFilter,
      groupsError: clearGroupsError ? null : (groupsError ?? this.groupsError),
      usersError: clearUsersError ? null : (usersError ?? this.usersError),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
    tabIndex,
    loadingGroups,
    loadingUsers,
    loadingMoreUsers,
    submitting,
    groups,
    catalog,
    users,
    usersPage,
    usersTotalPages,
    usersTotalElements,
    keyword,
    statusFilter,
    groupsError,
    usersError,
    actionError,
    actionMessage,
  ];
}

class IamCubit extends Cubit<IamState> {
  IamCubit(this._repository) : super(const IamState());

  final IamRepository _repository;

  Future<void> loadInitial({
    required bool loadGroupsTab,
    required bool loadUsersTab,
  }) async {
    final initialTab = loadGroupsTab ? 0 : 1;
    emit(state.copyWith(tabIndex: initialTab));
    await Future.wait([
      if (loadGroupsTab) loadGroups(),
      if (loadUsersTab) loadUsers(reset: true),
    ]);
  }

  void setTab(int index) {
    emit(state.copyWith(tabIndex: index));
  }

  Future<void> loadGroups({bool silent = false}) async {
    if (!silent) {
      emit(state.copyWith(loadingGroups: true, clearGroupsError: true));
    }
    try {
      final results = await Future.wait<Object?>([
        _repository.listPermissionGroups(page: 0, size: 100),
        _safeGetCatalog(),
      ]);
      final page = results[0] as dynamic;
      final catalog = results[1] as List<PermissionItem>;
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingGroups: false,
          groups: List<PermissionGroupItem>.from(page.items as List),
          catalog: catalog,
          clearGroupsError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(loadingGroups: false, groupsError: e));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingGroups: false,
          groupsError: const ApiException(ApiException.unknown),
        ),
      );
    }
  }

  Future<List<PermissionItem>> _safeGetCatalog() async {
    try {
      return await _repository.getPermissionsCatalog();
    } catch (_) {
      return state.catalog;
    }
  }

  Future<void> loadUsers({bool reset = true, bool silent = false}) async {
    final targetPage = reset ? 0 : state.usersPage + 1;
    if (!silent) {
      emit(
        state.copyWith(
          loadingUsers: reset,
          loadingMoreUsers: !reset,
          clearUsersError: true,
        ),
      );
    }
    try {
      final result = await _repository.listUsers(
        keyword: state.keyword,
        status: state.statusFilter,
        page: targetPage,
        size: 20,
      );
      if (isClosed) return;
      final nextUsers = reset
          ? result.items
          : [...state.users, ...result.items];
      emit(
        state.copyWith(
          loadingUsers: false,
          loadingMoreUsers: false,
          users: nextUsers,
          usersPage: result.page,
          usersTotalPages: result.totalPages,
          usersTotalElements: result.totalElements,
          clearUsersError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingUsers: false,
          loadingMoreUsers: false,
          usersError: e,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingUsers: false,
          loadingMoreUsers: false,
          usersError: const ApiException(ApiException.unknown),
        ),
      );
    }
  }

  Future<void> setKeyword(String keyword) async {
    emit(state.copyWith(keyword: keyword));
    await loadUsers(reset: true);
  }

  Future<void> setStatusFilter(String filter) async {
    if (state.statusFilter == filter) return;
    emit(state.copyWith(statusFilter: filter));
    await loadUsers(reset: true);
  }

  Future<PermissionGroupItem> getGroupById(String id) =>
      _repository.getGroupById(id);

  Future<ManagedUserDetail> getUserById(String id) =>
      _repository.getUserById(id);

  Future<bool> createGroup({
    required String name,
    required String parentId,
    required List<String> permissions,
    DateTime? startsAt,
    DateTime? expiresAt,
    String status = 'ACTIVE',
  }) => _runAction(
    () => _repository.createGroup(
      name: name,
      parentId: parentId,
      permissions: permissions,
      startsAt: startsAt,
      expiresAt: expiresAt,
      status: status,
    ),
    successMessage: 'Đã tạo nhóm quyền "$name".',
    reloadGroups: true,
  );

  Future<bool> updateGroup({
    required String id,
    required String name,
    required List<String> permissions,
    DateTime? startsAt,
    DateTime? expiresAt,
    required String status,
    int? version,
  }) => _runAction(
    () => _repository.updateGroup(
      id: id,
      name: name,
      permissions: permissions,
      startsAt: startsAt,
      expiresAt: expiresAt,
      status: status,
      version: version,
    ),
    successMessage: 'Đã cập nhật nhóm quyền "$name".',
    reloadGroups: true,
  );

  Future<bool> toggleGroupStatus(PermissionGroupItem group) {
    final nextStatus = group.isLocked ? 'ACTIVE' : 'LOCK';
    return _runAction(
      () => _repository.updateGroupStatus(
        id: group.id,
        status: nextStatus,
        version: group.version,
      ),
      successMessage: nextStatus == 'LOCK'
          ? 'Đã khóa nhóm "${group.name}" và các nhóm con.'
          : 'Đã mở khóa nhóm "${group.name}". Nhóm con đang khóa cần mở riêng.',
      reloadGroups: true,
    );
  }

  Future<bool> deleteGroup(PermissionGroupItem group) => _runAction(
    () => _repository.deleteGroup(id: group.id, version: group.version),
    successMessage: 'Đã xóa nhóm "${group.name}".',
    reloadGroups: true,
  );

  Future<bool> updateUser({
    required String id,
    String? newEmail,
    List<String>? newPermissionGroupIds,
    String? newStatus,
    int? version,
  }) => _runAction(
    () => _repository.updateUser(
      id: id,
      newEmail: newEmail,
      newPermissionGroupIds: newPermissionGroupIds,
      newStatus: newStatus,
      version: version,
    ),
    successMessage: 'Đã cập nhật thông tin người dùng.',
    reloadUsers: true,
  );

  Future<bool> updateUserStatus({
    required String id,
    required String status,
    int? version,
  }) => _runAction(
    () =>
        _repository.updateUserStatus(id: id, status: status, version: version),
    successMessage: status == 'LOCK'
        ? 'Đã khóa tài khoản.'
        : 'Đã mở khóa tài khoản.',
    reloadUsers: true,
  );

  Future<bool> updateUserPermissionGroups({
    required String id,
    required List<String> permissionGroupIds,
    int? version,
  }) => _runAction(
    () => _repository.updateUserPermissionGroups(
      id: id,
      permissionGroupIds: permissionGroupIds,
      version: version,
    ),
    successMessage: 'Đã cập nhật nhóm quyền của người dùng.',
    reloadUsers: true,
  );

  Future<bool> _runAction(
    Future<void> Function() action, {
    required String successMessage,
    bool reloadGroups = false,
    bool reloadUsers = false,
  }) async {
    emit(
      state.copyWith(
        submitting: true,
        clearActionError: true,
        clearActionMessage: true,
      ),
    );
    try {
      await action();
      if (isClosed) return false;
      emit(state.copyWith(submitting: false, actionMessage: successMessage));
      if (reloadGroups) await loadGroups(silent: true);
      if (reloadUsers) await loadUsers(reset: true, silent: true);
      return true;
    } on ApiException catch (e) {
      if (isClosed) return false;
      emit(state.copyWith(submitting: false, actionError: e));
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          submitting: false,
          actionError: const ApiException(ApiException.unknown),
        ),
      );
      return false;
    }
  }

  void clearActionFeedback() {
    emit(state.copyWith(clearActionError: true, clearActionMessage: true));
  }
}
