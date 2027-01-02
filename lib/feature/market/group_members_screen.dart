import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/admin/themes/theme_editor_screen.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/group_members_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class GroupMembersScreen extends StatelessWidget {
  const GroupMembersScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocProvider(
      create: (_) => GroupMembersCubit(
        getIt<MarketRepository>(),
        getIt<MarketWsHub>(),
        slug,
      )..load(),
      child: BlocBuilder<GroupMembersCubit, GroupMembersState>(
        builder: (context, state) => AppScaffold(
          backgroundColor: palette.background,
          navigationBar: AppNavigationBar(
            backgroundColor: palette.background,
            border: null,
            middle: Text(state.group?.label ?? ''),
            trailing: _editButton(context, state.group),
          ),
          child: SafeArea(
            child: switch (state.status) {
              RequestStatus.failure => ApiErrorView(
                errorKey: state.errorKey ?? 'unknown',
                onRetry: () => context.read<GroupMembersCubit>().load(),
              ),
              RequestStatus.success => _MemberList(state: state),
              _ => const Padding(
                padding: EdgeInsets.all(AppSpacing.screenH),
                child: NeuSkeleton(height: 220),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// Chỉ hiện với quản trị viên và chỉ ở chủ đề; nhóm ngành theo nhà cung cấp.
Widget? _editButton(BuildContext context, GroupMembers? group) {
  final user = context.watch<AuthSessionCubit>().state.user;
  final canManage =
      user != null && (user.canUpdateThemes || user.canDeleteThemes);
  if (!canManage || group == null || !group.isTheme) return null;
  return CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: () async {
      final cubit = context.read<GroupMembersCubit>();
      final result = await openThemeEditor(context, group: group);
      if (!context.mounted) return;
      if (result == ThemeEditResult.saved) await cubit.load();
      if (result == ThemeEditResult.deleted && context.mounted) context.pop();
    },
    child: Text(context.l10n.commonEdit),
  );
}

class _MemberList extends StatelessWidget {
  const _MemberList({required this.state});

  final GroupMembersState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      children: [
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.groupTitle(
                        state.group?.label ?? '',
                        state.rows.length,
                      ),
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    if (state.group?.observedOn case final observedOn?) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.l10n.updatedOn(
                          MarketFormat.isoDate(observedOn),
                        ),
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    if (state.group case final group?
                        when group.sourceName != null)
                      _SourceLink(name: group.sourceName!, url: group.source),
                  ],
                ),
              ),
              for (final row in state.rows)
                SymbolTile(
                  key: ValueKey(row.code),
                  code: row.code,
                  subtitle: row.name,
                  exchange: row.exchange,
                  price: row.close,
                  reference: row.reference,
                  changePct: row.changePct,
                  volume: row.volume,
                  showDivider: true,
                  onTap: () => context.push('/stocks/${row.code}'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Danh sách mã trong chủ đề lấy từ báo cáo nào; bấm để mở bài gốc.
class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url ?? '');
    final canOpen = uri != null && uri.hasScheme;
    return Semantics(
      link: canOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canOpen
            ? () => launchUrl(uri, mode: LaunchMode.externalApplication)
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  context.l10n.themeSource(name),
                  style: AppTextStyles.label.copyWith(
                    color: canOpen
                        ? context.palette.accent
                        : context.palette.textSecondary,
                  ),
                ),
              ),
              if (canOpen) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  CupertinoIcons.arrow_up_right_square,
                  size: 16,
                  color: context.palette.accent,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
