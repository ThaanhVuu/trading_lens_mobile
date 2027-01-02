import 'package:byte_trading_mobile/core/widget/app_divider.dart';
import 'package:byte_trading_mobile/feature/admin/status_text.dart';
import 'package:byte_trading_mobile/feature/admin/iam/permission_text.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminIamScreen extends StatelessWidget {
  const AdminIamScreen({super.key, this.repository});

  /// Bỏ trống thì gọi máy chủ thật; test truyền bản giả.
  final IamRepository? repository;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthSessionCubit>().state.user;
    return BlocProvider<IamCubit>(
      create: (_) =>
          IamCubit(repository ?? IamRepository(getIt<Dio>()))..loadInitial(
            loadGroupsTab: user?.canAccessIamGroups ?? true,
            loadUsersTab: user?.canAccessIamUsers ?? true,
          ),
      child: const _AdminIamView(),
    );
  }
}

class _AdminIamView extends StatefulWidget {
  const _AdminIamView();

  @override
  State<_AdminIamView> createState() => _AdminIamViewState();
}

class _AdminIamViewState extends State<_AdminIamView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final user = context.select((AuthSessionCubit c) => c.state.user);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 96;

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<IamCubit, IamState>(
          listenWhen: (prev, curr) => prev.actionError != curr.actionError,
          listener: (context, state) {
            if (state.actionError != null) {
              _showErrorDialog(
                context,
                message: _formatError(l10n, state.actionError!),
              );
              context.read<IamCubit>().clearActionFeedback();
            }
          },
          builder: (context, state) {
            final cubit = context.read<IamCubit>();
            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () => state.tabIndex == 0
                      ? cubit.loadGroups(silent: true)
                      : cubit.loadUsers(reset: true, silent: true),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    bottomPad,
                  ),
                  sliver: SliverList.list(
                    children: [
                      _IamHeader(
                        title: 'Phân quyền & người dùng',
                        onBack: () => context.go('/home'),
                        onRefresh: () => state.tabIndex == 0
                            ? cubit.loadGroups()
                            : cubit.loadUsers(reset: true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      NeuSegmentedGroove<int>(
                        items: const [0, 1],
                        selected: state.tabIndex,
                        onChanged: cubit.setTab,
                        labelBuilder: (i) =>
                            i == 0 ? 'Cây nhóm quyền' : 'Người dùng',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (state.actionMessage != null) ...[
                        _IamBanner(
                          message: state.actionMessage!,
                          onDismiss: cubit.clearActionFeedback,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (state.tabIndex == 0)
                        _GroupsTreeTab(
                          state: state,
                          user: user,
                          l10n: l10n,
                          cubit: cubit,
                          onCreateChild: (parent) =>
                              _openCreateGroupSheet(context, cubit, parent),
                          onEditGroup: (group) =>
                              _openEditGroupSheet(context, cubit, group),
                          onToggleStatus: cubit.toggleGroupStatus,
                          onDeleteGroup: (group) =>
                              _confirmDeleteGroup(context, cubit, group),
                        )
                      else
                        _UsersTab(
                          state: state,
                          user: user,
                          l10n: l10n,
                          searchController: _searchController,
                          cubit: cubit,
                          onOpenUser: (summary) => _openUserDetailSheet(
                            context,
                            cubit,
                            summary,
                            state.groups,
                            user,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatError(AppLocalizations l10n, ApiException error) {
    final localized = l10n.apiError(error.l10nKey);
    if (error.code == ApiException.network ||
        error.code == ApiException.unknown) {
      return localized;
    }
    return localized.isNotEmpty ? localized : error.code;
  }

  void _showErrorDialog(BuildContext context, {required String message}) {
    final l10n = AppLocalizations.of(context);
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => NeuAlertDialog(
        title: 'Thao tác thất bại',
        message: message,
        buttonText: l10n.commonOk,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  Future<void> _confirmDeleteGroup(
    BuildContext context,
    IamCubit cubit,
    PermissionGroupItem group,
  ) async {
    final hasChildren = cubit.state.groups.any((g) => g.parentId == group.id);
    if (hasChildren) {
      _showErrorDialog(
        context,
        message:
            'Nhóm "${group.name}" còn nhóm con. Hãy xóa các nhóm con trước.',
      );
      return;
    }
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Xóa nhóm "${group.name}"?'),
        content: const Text(
          'Mọi người trong nhóm sẽ mất quyền của nhóm này, bị đăng xuất và '
          'nhận email thông báo. Ai không còn nhóm nào khác sẽ chuyển về nhóm '
          'mặc định. Không thể hoàn tác.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa nhóm'),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.deleteGroup(group);
  }

  void _openCreateGroupSheet(
    BuildContext context,
    IamCubit cubit,
    PermissionGroupItem parent,
  ) {
    showNeuBottomSheet<void>(
      context: context,
      title: 'Tạo nhóm con của "${parent.name}"',
      builder: (sheetContext) => _GroupFormSheet(
        parent: parent,
        loadPermissionsSource: () => cubit.getGroupById(parent.id),
        onSubmit:
            ({
              required String name,
              required List<String> permissions,
              required String status,
            }) async {
              final ok = await cubit.createGroup(
                name: name,
                parentId: parent.id,
                permissions: permissions,
                status: status,
              );
              if (ok && sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            },
      ),
    );
  }

  void _openEditGroupSheet(
    BuildContext context,
    IamCubit cubit,
    PermissionGroupItem group,
  ) {
    showNeuBottomSheet<void>(
      context: context,
      title: 'Sửa nhóm "${group.name}"',
      builder: (sheetContext) => _GroupFormSheet(
        editingGroup: group,
        canLock:
            context.read<AuthSessionCubit>().state.user?.canLockIamGroups ??
            false,
        loadPermissionsSource: () => group.parentId != null
            ? cubit.getGroupById(group.parentId!)
            : cubit.getGroupById(group.id),
        loadCurrentGroup: () => cubit.getGroupById(group.id),
        onSubmit:
            ({
              required String name,
              required List<String> permissions,
              required String status,
            }) async {
              final ok = await cubit.updateGroup(
                id: group.id,
                name: name,
                permissions: permissions,
                // Form không sửa thời hạn, phải gửi lại để không bị xoá mất.
                startsAt: group.startsAt,
                expiresAt: group.expiresAt,
                status: status,
                version: group.version,
              );
              if (ok && sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            },
      ),
    );
  }

  void _openUserDetailSheet(
    BuildContext context,
    IamCubit cubit,
    ManagedUserSummary summary,
    List<PermissionGroupItem> allGroups,
    UserProfile? actor,
  ) {
    final actorGroupIds = actor?.permissionGroupIds ?? const <String>{};
    final descendantGroups = allGroups
        .where(
          (g) => g.parentId != null && g.ancestors.any(actorGroupIds.contains),
        )
        .toList();

    showNeuBottomSheet<void>(
      context: context,
      title: summary.username,
      builder: (sheetContext) => _UserDetailSheet(
        userId: summary.id,
        canUpdate: actor?.canUpdateIamUsers ?? false,
        canAssign: actor?.canAssignIamUsers ?? false,
        canLock: actor?.canLockIamUsers ?? false,
        assignableGroups: descendantGroups,
        cubit: cubit,
      ),
    );
  }
}

class _IamHeader extends StatelessWidget {
  const _IamHeader({
    required this.title,
    required this.onBack,
    required this.onRefresh,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        NeuPressable(
          width: AppSizes.minTouch,
          height: AppSizes.minTouch,
          radius: AppRadius.pill,
          depth: 3,
          semanticLabel: 'Quay lại',
          onPressed: onBack,
          child: Icon(
            CupertinoIcons.chevron_left,
            size: 20,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.title.copyWith(
              fontSize: 18,
              color: palette.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        NeuPressable(
          width: AppSizes.minTouch,
          height: AppSizes.minTouch,
          radius: AppRadius.pill,
          depth: 3,
          semanticLabel: 'Tải lại',
          onPressed: onRefresh,
          child: Icon(CupertinoIcons.refresh, size: 18, color: palette.accent),
        ),
      ],
    );
  }
}

class _IamBanner extends StatelessWidget {
  const _IamBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return NeuInset(
      depth: 2,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.check_mark_circled,
            size: 18,
            color: palette.statusSuccess,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: palette.textPrimary),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(AppSpacing.xs),
            minimumSize: const Size(28, 28),
            onPressed: onDismiss,
            child: Icon(
              CupertinoIcons.xmark,
              size: 14,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeNodeRow {
  const _TreeNodeRow({required this.group, required this.depth});

  final PermissionGroupItem group;
  final int depth;
}

List<_TreeNodeRow> _buildFlatTree(List<PermissionGroupItem> groups) {
  final byId = {for (final g in groups) g.id: g};
  final childrenByParent = <String?, List<PermissionGroupItem>>{};
  for (final g in groups) {
    final parentKey = (g.parentId != null && byId.containsKey(g.parentId))
        ? g.parentId
        : null;
    childrenByParent.putIfAbsent(parentKey, () => []).add(g);
  }
  for (final list in childrenByParent.values) {
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  final out = <_TreeNodeRow>[];
  final visited = <String>{};

  void visit(PermissionGroupItem node, int depth) {
    if (!visited.add(node.id)) return;
    out.add(_TreeNodeRow(group: node, depth: depth));
    final children = childrenByParent[node.id] ?? const [];
    for (final child in children) {
      visit(child, depth + 1);
    }
  }

  final roots = childrenByParent[null] ?? const [];
  for (final root in roots) {
    visit(root, 0);
  }
  // Safety net for any cycle/orphan nodes.
  for (final g in groups) {
    if (!visited.contains(g.id)) {
      visit(g, 0);
    }
  }
  return out;
}

class _GroupsTreeTab extends StatelessWidget {
  const _GroupsTreeTab({
    required this.state,
    required this.user,
    required this.l10n,
    required this.cubit,
    required this.onCreateChild,
    required this.onEditGroup,
    required this.onToggleStatus,
    required this.onDeleteGroup,
  });

  final IamState state;
  final UserProfile? user;
  final AppLocalizations l10n;
  final IamCubit cubit;
  final ValueChanged<PermissionGroupItem> onCreateChild;
  final ValueChanged<PermissionGroupItem> onEditGroup;
  final ValueChanged<PermissionGroupItem> onToggleStatus;
  final ValueChanged<PermissionGroupItem> onDeleteGroup;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (state.loadingGroups && state.groups.isEmpty) {
      return const Column(
        children: [
          NeuSkeleton(height: 64),
          SizedBox(height: AppSpacing.md),
          NeuSkeleton(height: 220),
        ],
      );
    }
    if (state.groupsError != null && state.groups.isEmpty) {
      return NeuErrorView(
        message: l10n.apiError(state.groupsError!.l10nKey),
        onRetry: cubit.loadGroups,
      );
    }
    if (state.groups.isEmpty) {
      return const NeuEmptyView(
        icon: CupertinoIcons.shield,
        message: 'Chưa có nhóm quyền nào trong nhánh.',
      );
    }

    final actorGroupIds = user?.permissionGroupIds ?? const <String>{};
    final canCreate = user?.canCreateIamGroups ?? false;
    final canUpdate = user?.canUpdateIamGroups ?? false;
    final canLock = user?.canLockIamGroups ?? false;
    final canDelete = user?.canDeleteIamGroups ?? false;
    final rows = _buildFlatTree(state.groups);

    return NeuSectionCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              'Phân cấp nhóm quyền (${rows.length})',
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const AppDivider(),
            _FlatTreeRow(
              row: rows[i],
              isOwnGroup: actorGroupIds.contains(rows[i].group.id),
              canAddChild:
                  canCreate &&
                  (actorGroupIds.contains(rows[i].group.id) ||
                      rows[i].group.ancestors.any(actorGroupIds.contains)),
              canManage:
                  canUpdate &&
                  rows[i].group.parentId != null &&
                  rows[i].group.ancestors.any(actorGroupIds.contains),
              canLock:
                  canLock &&
                  rows[i].group.parentId != null &&
                  rows[i].group.ancestors.any(actorGroupIds.contains),
              canDelete:
                  canDelete &&
                  rows[i].group.parentId != null &&
                  rows[i].group.ancestors.any(actorGroupIds.contains),
              busy: state.submitting,
              onAddChild: () => onCreateChild(rows[i].group),
              onEdit: () => onEditGroup(rows[i].group),
              onToggleStatus: () => onToggleStatus(rows[i].group),
              onDelete: () => onDeleteGroup(rows[i].group),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlatTreeRow extends StatelessWidget {
  const _FlatTreeRow({
    required this.row,
    required this.isOwnGroup,
    required this.canAddChild,
    required this.canManage,
    required this.canLock,
    required this.canDelete,
    required this.busy,
    required this.onAddChild,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  final _TreeNodeRow row;
  final bool isOwnGroup;
  final bool canAddChild;
  final bool canManage;
  final bool canLock;
  final bool canDelete;
  final bool busy;
  final VoidCallback onAddChild;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final group = row.group;
    final indent = row.depth * 16.0;
    final statusStr = (group.status ?? 'ACTIVE').toUpperCase();
    final tone = statusStr == 'ACTIVE'
        ? StatusTone.success
        : (statusStr == 'LOCK' ? StatusTone.danger : StatusTone.neutral);

    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (row.depth > 0)
              SizedBox(
                width: indent,
                child: Row(
                  children: [
                    for (var d = 0; d < row.depth; d++)
                      Padding(
                        padding: EdgeInsets.only(left: d == 0 ? 6 : 14.5),
                        child: Container(width: 1.5, color: palette.outline),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        group.name,
                        style: AppTextStyles.body.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      StatusBadge(
                        label: accountStatusText(statusStr),
                        tone: tone,
                      ),
                      if (isOwnGroup)
                        NeuInset(
                          depth: 2,
                          radius: AppRadius.pill,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          child: Text(
                            'Nhóm của bạn',
                            style: AppTextStyles.caption.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (group.version != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'v${group.version}',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                  if (canAddChild || canManage || canLock || canDelete) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (canAddChild)
                          _InlineActionLink(
                            label: '+ Nhóm con',
                            color: palette.accent,
                            onTap: busy ? null : onAddChild,
                          ),
                        if (canManage)
                          _InlineActionLink(
                            label: 'Sửa',
                            color: palette.statusInfo,
                            onTap: busy ? null : onEdit,
                          ),
                        if (canLock)
                          _InlineActionLink(
                            label: group.isLocked ? 'Mở khóa' : 'Khóa',
                            color: group.isLocked
                                ? palette.statusSuccess
                                : palette.danger,
                            onTap: busy ? null : onToggleStatus,
                          ),
                        if (canDelete)
                          _InlineActionLink(
                            label: 'Xóa',
                            color: palette.danger,
                            onTap: busy ? null : onDelete,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineActionLink extends StatelessWidget {
  const _InlineActionLink({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
          horizontal: AppSpacing.xs,
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: onTap == null ? color.withValues(alpha: 0.4) : color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({
    required this.state,
    required this.user,
    required this.l10n,
    required this.searchController,
    required this.cubit,
    required this.onOpenUser,
  });

  final IamState state;
  final UserProfile? user;
  final AppLocalizations l10n;
  final TextEditingController searchController;
  final IamCubit cubit;
  final ValueChanged<ManagedUserSummary> onOpenUser;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuInset(
          height: AppSizes.inputHeight,
          radius: AppRadius.pill,
          depth: 3,
          child: CupertinoTextField(
            controller: searchController,
            placeholder: 'Tìm tên đăng nhập hoặc email...',
            decoration: null,
            cursorColor: palette.accent,
            textInputAction: TextInputAction.search,
            onSubmitted: cubit.setKeyword,
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            placeholderStyle: AppTextStyles.body.copyWith(
              color: palette.textSecondary,
            ),
            prefix: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Icon(
                CupertinoIcons.search,
                size: 18,
                color: palette.textSecondary,
              ),
            ),
            suffix: searchController.text.isEmpty
                ? null
                : CupertinoButton(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    onPressed: () {
                      searchController.clear();
                      cubit.setKeyword('');
                    },
                    child: Icon(
                      CupertinoIcons.clear_circled_solid,
                      size: 18,
                      color: palette.textSecondary,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            NeuChip(
              label: 'Tất cả',
              selected: state.statusFilter == 'ALL',
              onTap: () => cubit.setStatusFilter('ALL'),
            ),
            const SizedBox(width: AppSpacing.sm),
            NeuChip(
              label: 'Hoạt động',
              selected: state.statusFilter == 'ACTIVE',
              activeColor: palette.statusSuccess,
              onTap: () => cubit.setStatusFilter('ACTIVE'),
            ),
            const SizedBox(width: AppSpacing.sm),
            NeuChip(
              label: 'Đã khóa',
              selected: state.statusFilter == 'LOCK',
              activeColor: palette.danger,
              onTap: () => cubit.setStatusFilter('LOCK'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.loadingUsers && state.users.isEmpty)
          const Column(
            children: [
              NeuSkeleton(height: 60),
              SizedBox(height: AppSpacing.sm),
              NeuSkeleton(height: 60),
              SizedBox(height: AppSpacing.sm),
              NeuSkeleton(height: 60),
            ],
          )
        else if (state.usersError != null && state.users.isEmpty)
          NeuErrorView(
            message: l10n.apiError(state.usersError!.l10nKey),
            onRetry: () => cubit.loadUsers(reset: true),
          )
        else if (state.users.isEmpty)
          const NeuEmptyView(
            icon: CupertinoIcons.person_2,
            message: 'Không tìm thấy người dùng nào.',
          )
        else ...[
          NeuSectionCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                for (var i = 0; i < state.users.length; i++) ...[
                  if (i > 0) const AppDivider(),
                  _UserRow(
                    summary: state.users[i],
                    onTap: () => onOpenUser(state.users[i]),
                  ),
                ],
              ],
            ),
          ),
          if (state.hasMoreUsers) ...[
            const SizedBox(height: AppSpacing.md),
            NeuPressable(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              depth: 3,
              onPressed: state.loadingMoreUsers
                  ? null
                  : () => cubit.loadUsers(reset: false),
              child: state.loadingMoreUsers
                  ? const CupertinoActivityIndicator(radius: 9)
                  : Text(
                      'Tải thêm (${state.users.length}/${state.usersTotalElements})',
                      style: AppTextStyles.label.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ],
      ],
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.summary, required this.onTap});

  final ManagedUserSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tone = summary.isActive ? StatusTone.success : StatusTone.danger;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.symbolRowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.username,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.email,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.permissionGroupIds.length} nhóm quyền',
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(label: accountStatusText(summary.status), tone: tone),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupFormSheet extends StatefulWidget {
  const _GroupFormSheet({
    this.canLock = true,
    this.parent,
    this.editingGroup,
    required this.loadPermissionsSource,
    this.loadCurrentGroup,
    required this.onSubmit,
  });

  final PermissionGroupItem? parent;
  final PermissionGroupItem? editingGroup;
  final Future<PermissionGroupItem> Function() loadPermissionsSource;
  final Future<PermissionGroupItem> Function()? loadCurrentGroup;
  final Future<void> Function({
    required String name,
    required List<String> permissions,
    required String status,
  })
  onSubmit;

  /// Sửa trạng thái cần quyền khoá riêng.
  final bool canLock;

  @override
  State<_GroupFormSheet> createState() => _GroupFormSheetState();
}

class _GroupFormSheetState extends State<_GroupFormSheet> {
  late final TextEditingController _nameController;
  final Set<String> _selectedPerms = {};
  List<PermissionItem> _availablePerms = const [];
  String _status = 'ACTIVE';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.editingGroup?.name ?? '',
    );
    _status = widget.editingGroup?.status?.toUpperCase() ?? 'ACTIVE';
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final source = await widget.loadPermissionsSource();
      PermissionGroupItem? current;
      if (widget.loadCurrentGroup != null) {
        current = await widget.loadCurrentGroup!();
      }
      if (!mounted) return;
      setState(() {
        _availablePerms = source.permissions;
        if (current != null) {
          _selectedPerms.addAll(current.permissionCodes);
          _status = current.status?.toUpperCase() ?? _status;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Không tải được danh sách quyền của nhóm cha.';
      });
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Vui lòng nhập tên nhóm.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onSubmit(
      name: name,
      permissions: _selectedPerms.toList(),
      status: _status,
    );
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tên nhóm quyền',
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        NeuInset(
          height: AppSizes.inputHeight,
          radius: AppRadius.md,
          depth: 3,
          child: CupertinoTextField(
            controller: _nameController,
            placeholder: 'Nhập tên nhóm...',
            decoration: null,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            cursorColor: palette.accent,
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
        ),
        if (widget.canLock) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Trạng thái',
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              NeuChip(
                label: 'Hoạt động',
                selected: _status == 'ACTIVE',
                activeColor: palette.statusSuccess,
                onTap: () => setState(() => _status = 'ACTIVE'),
              ),
              const SizedBox(width: AppSpacing.sm),
              NeuChip(
                label: 'Khoá',
                selected: _status == 'LOCK',
                activeColor: palette.danger,
                onTap: () => setState(() => _status = 'LOCK'),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          'Quyền khả dụng (tập con của nhóm cha: ${_availablePerms.length})',
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (_availablePerms.isEmpty)
          Text(
            'Nhóm cha chưa có quyền nào để gán.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          )
        else
          for (final MapEntry(key: section, value: codes) in groupPermissions(
            _availablePerms.map((p) => p.code),
          ).entries) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              section,
              style: AppTextStyles.label.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final code in codes)
                  NeuChip(
                    label: permissionLabel(code),
                    selected: _selectedPerms.contains(code),
                    onTap: () => setState(() {
                      togglePermission(
                        _selectedPerms,
                        code,
                        _availablePerms.map((p) => p.code),
                      );
                    }),
                  ),
              ],
            ),
          ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Quyền ở đây dành cho người quản trị. Khách được dùng gì thì đặt ở Gói dịch vụ.',
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTextStyles.caption.copyWith(color: palette.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        NeuPressable(
          fill: palette.accent,
          width: double.infinity,
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: _saving ? null : _submit,
          child: _saving
              ? CupertinoActivityIndicator(radius: 9, color: palette.onAccent)
              : Text(
                  widget.editingGroup == null ? 'Tạo nhóm' : 'Lưu thay đổi',
                  style: AppTextStyles.headline.copyWith(
                    fontSize: 15,
                    color: palette.onAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      ],
    );
  }
}

class _UserDetailSheet extends StatefulWidget {
  const _UserDetailSheet({
    required this.userId,
    required this.canUpdate,
    required this.canAssign,
    required this.canLock,
    required this.assignableGroups,
    required this.cubit,
  });

  final String userId;
  final bool canUpdate;
  final bool canAssign;
  final bool canLock;
  final List<PermissionGroupItem> assignableGroups;
  final IamCubit cubit;

  @override
  State<_UserDetailSheet> createState() => _UserDetailSheetState();
}

class _UserDetailSheetState extends State<_UserDetailSheet> {
  final _emailController = TextEditingController();
  final Set<String> _selectedGroupIds = {};
  ManagedUserDetail? _detail;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final detail = await widget.cubit.getUserById(widget.userId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _emailController.text = detail.email;
        _selectedGroupIds
          ..clear()
          ..addAll(detail.permissionGroupIds);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Không tải được chi tiết người dùng.';
      });
    }
  }

  Future<void> _toggleStatus() async {
    final detail = _detail;
    if (detail == null) return;
    final nextStatus = detail.isActive ? 'LOCK' : 'ACTIVE';
    setState(() => _saving = true);
    final ok = await widget.cubit.updateUserStatus(
      id: detail.id,
      status: nextStatus,
      version: detail.version,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) await _load();
  }

  Future<void> _saveChanges() async {
    final detail = _detail;
    if (detail == null) return;
    setState(() => _saving = true);
    final groups = _selectedGroupIds.toList();
    final ok = widget.canUpdate
        ? await widget.cubit.updateUser(
            id: detail.id,
            newEmail: _emailController.text.trim(),
            newPermissionGroupIds: groups,
            newStatus: detail.status,
            version: detail.version,
          )
        : await widget.cubit.updateUserPermissionGroups(
            id: detail.id,
            permissionGroupIds: groups,
            version: detail.version,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }
    if (_error != null || _detail == null) {
      return NeuErrorView(
        message: _error ?? 'Không có dữ liệu.',
        onRetry: _load,
      );
    }

    final detail = _detail!;
    final tone = detail.isActive ? StatusTone.success : StatusTone.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                detail.email,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
            StatusBadge(label: accountStatusText(detail.status), tone: tone),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Nhóm quyền đã gán (${detail.permissionGroups.length})',
          style: AppTextStyles.label.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (detail.permissionGroups.isEmpty)
          Text(
            'Chưa gán nhóm quyền.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final g in detail.permissionGroups)
                StatusBadge(label: g.name, tone: StatusTone.info),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Quyền hiệu lực (${detail.permissions.length})',
          style: AppTextStyles.label.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (detail.permissions.isEmpty)
          Text(
            'Không có quyền hiệu lực.',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          )
        else
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final code in groupPermissions(
                detail.permissions,
              ).values.expand((codes) => codes))
                StatusBadge(
                  label: permissionLabel(code),
                  tone: StatusTone.neutral,
                ),
            ],
          ),
        if (widget.canUpdate || widget.canAssign || widget.canLock) ...[
          const SizedBox(height: AppSpacing.lg),
          const AppDivider(),
        ],
        if (widget.canUpdate) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Cập nhật Email',
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          NeuInset(
            height: AppSizes.inputHeight,
            radius: AppRadius.md,
            depth: 3,
            child: CupertinoTextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: null,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              cursorColor: palette.accent,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
        if (widget.canAssign && widget.assignableGroups.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Gán nhóm nhánh dưới',
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final g in widget.assignableGroups)
                NeuChip(
                  label: g.name,
                  selected: _selectedGroupIds.contains(g.id),
                  onTap: () => setState(() {
                    if (!_selectedGroupIds.remove(g.id)) {
                      _selectedGroupIds.add(g.id);
                    }
                  }),
                ),
            ],
          ),
        ],
        if (widget.canUpdate || widget.canAssign || widget.canLock) ...[
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              if (widget.canLock)
                Expanded(
                  child: NeuPressable(
                    height: AppSizes.buttonHeight,
                    radius: AppRadius.pill,
                    depth: 3,
                    onPressed: _saving ? null : _toggleStatus,
                    child: Text(
                      detail.isActive ? 'Khóa tài khoản' : 'Mở khóa',
                      style: AppTextStyles.label.copyWith(
                        color: detail.isActive
                            ? palette.danger
                            : palette.statusSuccess,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (widget.canLock && (widget.canUpdate || widget.canAssign))
                const SizedBox(width: AppSpacing.sm),
              if (widget.canUpdate || widget.canAssign)
                Expanded(
                  child: NeuPressable(
                    fill: palette.accent,
                    height: AppSizes.buttonHeight,
                    radius: AppRadius.pill,
                    depth: 4,
                    onPressed: _saving ? null : _saveChanges,
                    child: _saving
                        ? CupertinoActivityIndicator(
                            radius: 9,
                            color: palette.onAccent,
                          )
                        : Text(
                            'Lưu cập nhật',
                            style: AppTextStyles.label.copyWith(
                              color: palette.onAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
