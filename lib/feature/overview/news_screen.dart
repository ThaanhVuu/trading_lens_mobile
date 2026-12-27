import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/overview/news_tiles.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

enum NewsTab { news, calendar }

/// Toàn bộ tin tức và lịch công bố số liệu kinh tế.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  static const _pageSize = 20;

  /// The next page is requested this far (logical px) before the end.
  static const _prefetchExtent = 400.0;

  final _repo = getIt<OverviewRepository>();
  NewsTab _tab = NewsTab.news;
  List<NewsItem>? _news;
  List<CalendarEvent>? _calendar;
  String? _errorKey;
  int _newsPage = 0;
  bool _hasMoreNews = false;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;

  /// Bumped on every reload so a late "load more" response is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _errorKey = null;
      _loadingMore = false;
      _loadMoreFailed = false;
    });
    try {
      final (news, calendar) = await (
        _repo.fetchNews(limit: _pageSize),
        _repo.fetchCalendar(),
      ).wait;
      if (!mounted || generation != _generation) return;
      setState(() {
        _newsPage = 0;
        _hasMoreNews = news.length == _pageSize;
        _news = news;
        _calendar = calendar;
      });
    } on ParallelWaitError catch (_) {
      if (mounted) {
        setState(
          () => _errorKey = const ApiException(ApiException.network).l10nKey,
        );
      }
    }
  }

  Future<void> _loadMore() async {
    final current = _news;
    if (current == null || !_hasMoreNews || _loadingMore) return;
    final generation = _generation;
    setState(() {
      _loadingMore = true;
      _loadMoreFailed = false;
    });
    try {
      final next = await _repo.fetchNews(limit: _pageSize, page: _newsPage + 1);
      if (!mounted || generation != _generation) return;
      // New headlines shift the pages, so skip the ones already shown.
      final seen = current.map((e) => e.link).toSet();
      final fresh = next.where((e) => !seen.contains(e.link)).toList();
      setState(() {
        _newsPage++;
        _news = [...current, ...fresh];
        _hasMoreNews = next.length == _pageSize && fresh.isNotEmpty;
        _loadingMore = false;
      });
    } on ApiException catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loadingMore = false;
        _loadMoreFailed = true;
      });
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (_tab == NewsTab.news &&
        !_loadMoreFailed &&
        notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < _prefetchExtent) {
      _loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final List<Widget>? tiles = _tab == NewsTab.news
        ? _news?.indexed
              .map((e) => NewsTile(item: e.$2, showDivider: e.$1 > 0))
              .toList()
        : _calendar?.indexed
              .map((e) => CalendarTile(event: e.$2, showDivider: e.$1 > 0))
              .toList();

    return AppScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Outside the scroll view, so the tabs stay reachable.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tab == NewsTab.news
                        ? l10n.overviewNews
                        : l10n.overviewCalendar,
                    style: AppTextStyles.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  NeuSegmentedGroove<NewsTab>(
                    items: NewsTab.values,
                    selected: _tab,
                    onChanged: (t) => setState(() => _tab = t),
                    labelBuilder: (t) => t == NewsTab.news
                        ? l10n.overviewNews
                        : l10n.overviewCalendar,
                  ),
                ],
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: CustomScrollView(
                  // One key per tab keeps each tab's scroll position.
                  key: PageStorageKey(_tab),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    CupertinoSliverRefreshControl(onRefresh: _load),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenH,
                        AppSpacing.md,
                        AppSpacing.screenH,
                        110,
                      ),
                      sliver: SliverList.list(
                        children: [
                          if (_errorKey != null && tiles == null)
                            NeuErrorView(
                              message: l10n.apiError(_errorKey!),
                              onRetry: _load,
                            )
                          else if (tiles == null)
                            const NeuSkeleton(height: 220)
                          else if (tiles.isEmpty)
                            Text(
                              l10n.newsEmpty,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                color: palette.textSecondary,
                              ),
                            )
                          else
                            NeuSectionCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: tiles,
                              ),
                            ),
                          if (_tab == NewsTab.news && _loadingMore)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.md),
                              child: CupertinoActivityIndicator(),
                            )
                          else if (_tab == NewsTab.news && _loadMoreFailed)
                            CupertinoButton(
                              onPressed: _loadMore,
                              child: Text(l10n.newsLoadMoreRetry),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
