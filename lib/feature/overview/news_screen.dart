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
  final _repo = getIt<OverviewRepository>();
  NewsTab _tab = NewsTab.news;
  List<NewsItem>? _news;
  List<CalendarEvent>? _calendar;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final (news, calendar) = await (
        _repo.fetchNews(limit: 100),
        _repo.fetchCalendar(),
      ).wait;
      if (!mounted) return;
      setState(() {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final List<Widget>? tiles = _tab == NewsTab.news
        ? _news?.map((e) => NewsTile(item: e)).toList()
        : _calendar?.map((e) => CalendarTile(event: e)).toList();

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            CupertinoSliverRefreshControl(onRefresh: _load),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                110,
              ),
              sliver: SliverList.list(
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
                  const SizedBox(height: AppSpacing.md),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
