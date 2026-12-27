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
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/group_members_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
          navigationBar: CupertinoNavigationBar(
            backgroundColor: palette.background,
            border: null,
            middle: Text(state.label ?? ''),
          ),
          child: SafeArea(
            child: switch (state.status) {
              RequestStatus.failure => NeuErrorView(
                message: AppLocalizations.of(context)
                    .apiError(state.errorKey ?? 'unknown'),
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
                        state.label ?? '',
                        state.rows.length,
                      ),
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    if (state.observedOn != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.l10n.updatedOn(
                          MarketFormat.isoDate(state.observedOn),
                        ),
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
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
