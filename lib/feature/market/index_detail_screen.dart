import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/market/index_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class IndexDetailScreen extends StatelessWidget {
  const IndexDetailScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocProvider(
      create: (_) => IndexDetailCubit(
        getIt<MarketRepository>(),
        getIt<MarketWsHub>(),
        code,
      )..load(),
      child: CupertinoPageScaffold(
        backgroundColor: palette.background,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: palette.background,
          border: null,
          middle: Text(code),
        ),
        child: SafeArea(
          child: BlocBuilder<IndexDetailCubit, IndexDetailState>(
            builder: (context, state) => switch (state.status) {
              RequestStatus.failure => NeuErrorView(
                message: AppLocalizations.of(context)
                    .apiError(state.errorKey ?? 'unknown'),
                onRetry: () => context.read<IndexDetailCubit>().load(),
              ),
              RequestStatus.success => _IndexDetailBody(state: state),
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

class _IndexDetailBody extends StatelessWidget {
  const _IndexDetailBody({required this.state});

  final IndexDetailState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final changePct = state.changePct;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      children: [
        NeuSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    MarketFormat.indexValue(state.value),
                    style: AppTextStyles.displayPrice.copyWith(
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChangeChip(
                    changePct: changePct,
                    direction: MarketFormat.resolveDirection(
                      changePct: changePct,
                    ),
                    height: 20,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 160,
                child: EquityCurveChart(
                  points: state.candles
                      .where((c) => c.close != null)
                      .map((c) => c.close!)
                      .toList(),
                  color: palette.accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  context.l10n.constituents(state.memberCount),
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                    fontSize: 15,
                  ),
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
        if (state.hasMore) ...[
          const SizedBox(height: AppSpacing.md),
          NeuPressable(
            height: AppSizes.buttonHeight,
            radius: AppRadius.pill,
            onPressed: state.loadingMore
                ? null
                : () => context.read<IndexDetailCubit>().loadMore(),
            child: state.loadingMore
                ? CupertinoActivityIndicator(color: palette.accent)
                : Text(
                    context.l10n.loadMore,
                    style: AppTextStyles.label.copyWith(
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
