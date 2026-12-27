import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';
import 'package:byte_trading_mobile/core/widget/loading_overlay.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/price_flash_text.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/overview/news_tiles.dart';
import 'package:byte_trading_mobile/feature/overview/overview_cubit.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final user = context.select((AuthSessionCubit c) => c.state.user);

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<OverviewCubit, OverviewState>(
          builder: (context, state) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () => context.read<OverviewCubit>().refresh(),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    AppSpacing.sm,
                    AppSpacing.screenH,
                    110,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _HeaderRow(
                        title: l10n.overviewTitle,
                        tradingDate: state.overview?.tradingDate,
                        canAccessAdmin: user?.canAccessAdmin ?? false,
                        onAdminTap: () => context.go(AppRouter.adminDashboard),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AsOfDateChip(
                          date: state.date,
                          onChanged: context.read<OverviewCubit>().setDate,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (state.status == RequestStatus.loading &&
                          state.overview == null)
                        const _OverviewSkeleton()
                      else if (state.status == RequestStatus.failure &&
                          state.overview == null)
                        NeuErrorView(
                          message: l10n.apiError(state.errorKey ?? 'unknown'),
                          onRetry: () =>
                              context.read<OverviewCubit>().loadAll(),
                        )
                      else ...[
                        if (state.overview != null) ...[
                          _IndexStrip(
                            indices: state.overview!.indices,
                            date: state.date,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _BreadthCard(overview: state.overview!),
                          const SizedBox(height: AppSpacing.md),
                          _EntryCard(
                            title: l10n.assistantTitle,
                            subtitle: l10n.assistantEntrySubtitle,
                            route: AppRouter.assistant,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _EntryCard(
                            title: l10n.rankingTitle,
                            subtitle: l10n.rankingEntrySubtitle,
                            route: AppRouter.ranking,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _TopMoversCard(
                            overview: state.overview!,
                            selectedTab: state.topTab,
                            onTabChanged: (t) =>
                                context.read<OverviewCubit>().setTopTab(t),
                          ),
                        ],
                        if (state.heatmap != null &&
                            state.heatmap!.groups.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _HeatmapCard(
                            heatmap: state.heatmap!,
                            loading: state.heatmapLoading,
                            onKindChanged: (k) =>
                                context.read<OverviewCubit>().setHeatmapKind(k),
                            onMetricChanged: (m) => context
                                .read<OverviewCubit>()
                                .setHeatmapMetric(m),
                          ),
                        ],
                        if (state.industries != null &&
                            state.industries!.items.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _IndustryCard(items: state.industries!.items),
                        ],
                        if (state.date == null && state.news.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _NewsCard(items: state.news),
                        ],
                        if (state.date == null &&
                            state.calendar.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _CalendarCard(events: state.calendar),
                        ],
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _dated(String path, DateTime? date) => Uri(
  path: path,
  queryParameters: date == null ? null : {'date': apiDate(date)},
).toString();

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.title,
    this.tradingDate,
    required this.canAccessAdmin,
    required this.onAdminTap,
  });

  final String title;
  final String? tradingDate;
  final bool canAccessAdmin;
  final VoidCallback onAdminTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.title.copyWith(color: palette.textPrimary),
              ),
              if (tradingDate != null)
                Text(
                  context.l10n.sessionOn(MarketFormat.isoDate(tradingDate)),
                  style: AppTextStyles.labelNumber.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (canAccessAdmin)
          NeuPressable(
            height: 36,
            radius: AppRadius.pill,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            onPressed: onAdminTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.shield_lefthalf_fill,
                  size: 14,
                  color: palette.accent,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Admin',
                  style: AppTextStyles.label.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _OverviewSkeleton extends StatelessWidget {
  const _OverviewSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        NeuSkeleton(height: 88),
        SizedBox(height: AppSpacing.md),
        NeuSkeleton(height: 112),
        SizedBox(height: AppSpacing.md),
        NeuSkeleton(height: 220),
      ],
    );
  }
}

class _IndexStrip extends StatelessWidget {
  const _IndexStrip({required this.indices, this.date});

  final List<IndexQuote> indices;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = indices.take(6).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    // Thẻ cao và rộng theo cỡ chữ của máy, không thì chữ to bị tràn.
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return SizedBox(
      height: 96 * scale.clamp(1, 2),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final idx = items[i];
          final dir = MarketFormat.resolveDirection(changePct: idx.changePct);
          final color = MarketFormat.colorFor(context.market, dir);
          return GestureDetector(
            onTap: () => context.push(_dated('/indexes/${idx.code}', date)),
            child: SizedBox(
              width: 160 * scale.clamp(1, 2),
              child: NeuSectionCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          idx.code,
                          style: AppTextStyles.label.copyWith(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          MarketFormat.signedPct(
                            idx.changePct,
                            withArrow: true,
                          ),
                          style: AppTextStyles.caption.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    PriceFlashText(
                      key: ValueKey(idx.code),
                      price: idx.close,
                      volume: idx.volume,
                      direction: dir,
                      isIndex: true,
                      style: AppTextStyles.headline.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      context.l10n.volumeShort(
                        MarketFormat.compactVolume(idx.volume),
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BreadthCard extends StatelessWidget {
  const _BreadthCard({required this.overview});

  final MarketOverview overview;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final market = context.market;
    final l10n = AppLocalizations.of(context);
    final b = overview.marketBreadth.overall;
    final total = (b.advancing + b.unchanged + b.declining).clamp(1, 1000000);
    final upFlex = ((b.advancing / total) * 1000).round();
    final refFlex = ((b.unchanged / total) * 1000).round();
    final downFlex = ((b.declining / total) * 1000).round();

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.overviewBreadth,
                style: AppTextStyles.headline.copyWith(
                  color: palette.textPrimary,
                  fontSize: 15,
                ),
              ),
              Text(
                context.l10n.tradedSymbols(b.tradedSymbols),
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          NeuInset(
            height: 14,
            depth: 2,
            radius: AppRadius.pill,
            padding: const EdgeInsets.all(2),
            child: ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: Row(
                children: [
                  if (upFlex > 0)
                    Expanded(
                      flex: upFlex,
                      child: Container(color: market.up),
                    ),
                  if (refFlex > 0)
                    Expanded(
                      flex: refFlex,
                      child: Container(color: market.reference),
                    ),
                  if (downFlex > 0)
                    Expanded(
                      flex: downFlex,
                      child: Container(color: market.down),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '▲ ${b.advancing}${b.ceiling != null ? context.l10n.ceilingCount(b.ceiling!) : ''}',
                style: AppTextStyles.labelNumber.copyWith(color: market.up),
              ),
              Text(
                context.l10n.unchangedCount(b.unchanged),
                style: AppTextStyles.labelNumber.copyWith(
                  color: market.reference,
                ),
              ),
              Text(
                '▼ ${b.declining}${b.floor != null ? context.l10n.floorCount(b.floor!) : ''}',
                style: AppTextStyles.labelNumber.copyWith(color: market.down),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(height: 1, color: palette.outline),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.overviewLiquidity,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    Text(
                      '${MarketFormat.compactVnd(overview.liquidity.totalValue)} · ${MarketFormat.compactVolume(overview.liquidity.totalVolume)}',
                      style: AppTextStyles.labelNumber.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.overviewForeignFlow,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  Text(
                    context.l10n.netFlow(
                      MarketFormat.compactVolume(
                        overview.foreignFlow.netVolume,
                      ),
                    ),
                    style: AppTextStyles.labelNumber.copyWith(
                      color: (overview.foreignFlow.netVolume ?? 0) >= 0
                          ? market.up
                          : market.down,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopMoversCard extends StatelessWidget {
  const _TopMoversCard({
    required this.overview,
    required this.selectedTab,
    required this.onTabChanged,
  });

  final MarketOverview overview;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = switch (selectedTab) {
      1 => overview.topLosers,
      2 => overview.mostActiveByValue,
      _ => overview.topGainers,
    };

    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: NeuSegmentedGroove<int>(
              items: const [0, 1, 2],
              selected: selectedTab,
              onChanged: onTabChanged,
              labelBuilder: (i) => switch (i) {
                1 => l10n.overviewTopLosersShort,
                2 => l10n.overviewMostActiveShort,
                _ => l10n.overviewTopGainersShort,
              },
              activeLabelBuilder: (i) => switch (i) {
                1 => l10n.overviewTopLosers,
                2 => l10n.overviewMostActive,
                _ => l10n.overviewTopGainers,
              },
            ),
          ),
          for (var i = 0; i < list.length; i++)
            SymbolTile(
              code: list[i].code,
              subtitle: list[i].name,
              exchange: list[i].exchange,
              price: list[i].close,
              reference: list[i].reference,
              changePct: list[i].changePct,
              volume: list[i].volume,
              showDivider: true,
              onTap: () => context.push(
                _dated(
                  '/stocks/${list[i].code}',
                  context.read<OverviewCubit>().state.date,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({
    required this.heatmap,
    required this.loading,
    required this.onKindChanged,
    required this.onMetricChanged,
  });

  final HeatmapData heatmap;
  final bool loading;
  final ValueChanged<String> onKindChanged;
  final ValueChanged<String> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final groups = heatmap.groups.take(10).toList();

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.overviewHeatmap,
            style: AppTextStyles.headline.copyWith(
              color: palette.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          NeuSegmentedGroove<String>(
            items: const ['INDUSTRY', 'THEME'],
            selected: heatmap.kind,
            onChanged: onKindChanged,
            labelBuilder: (k) => k == 'INDUSTRY'
                ? context.l10n.kindIndustry
                : context.l10n.kindTheme,
          ),
          const SizedBox(height: AppSpacing.sm),
          LoadingOverlay(
            loading: loading,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 2.05,
              ),
              itemCount: groups.length,
              itemBuilder: (context, i) {
                final g = groups[i];
                final dir = MarketFormat.resolveDirection(
                  changePct: g.changePct,
                );
                final col = MarketFormat.colorFor(context.market, dir);
                return GestureDetector(
                  key: ValueKey(g.slug),
                  onTap: () => context.push('/groups/${g.slug}'),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: col.withValues(alpha: 0.16),
                      borderRadius: AppRadius.smAll,
                      border: Border.all(
                        color: col.withValues(alpha: 0.42),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          g.label,
                          style: AppTextStyles.label.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FlashBox(
                              value: g.changePct,
                              direction: dir,
                              child: Text(
                                MarketFormat.signedPct(
                                  g.changePct,
                                  withArrow: true,
                                ),
                                style: AppTextStyles.labelNumber.copyWith(
                                  color: col,
                                ),
                              ),
                            ),
                            Text(
                              '${g.advancing}↑ ${g.declining}↓',
                              style: AppTextStyles.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IndustryCard extends StatelessWidget {
  const _IndustryCard({required this.items});

  final List<IndustryPerformance> items;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final shown = items.take(8).toList();

    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.overviewIndustries,
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
          for (final item in shown)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push('/groups/${item.slug}'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: palette.outline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: AppTextStyles.body.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${item.advancing}↑ ${item.declining}↓ · ${MarketFormat.compactVnd(item.totalValue)}'
                            '${item.topGainer != null ? ' · Lead: ${item.topGainer!.code}' : ''}',
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FlashBox(
                      key: ValueKey(item.slug),
                      value: item.avgChangePct,
                      direction: MarketFormat.resolveDirection(
                        changePct: item.avgChangePct,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: ChangeChip(
                          changePct: item.avgChangePct,
                          height: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.items});

  final List<NewsItem> items;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final shown = items.take(6).toList();

    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.overviewNews,
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
          for (final item in shown) NewsTile(item: item),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final shown = events.take(6).toList();

    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.overviewCalendar,
              style: AppTextStyles.headline.copyWith(
                color: palette.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
          for (final ev in shown) CalendarTile(event: ev),
        ],
      ),
    );
  }
}

/// Lối vào màn hình xếp hạng cổ phiếu bằng mô hình.
class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(route),
      child: NeuSectionCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.headline.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}
