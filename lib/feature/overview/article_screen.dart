import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/overview/news_tiles.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Đọc bài báo bằng giao diện của app, từ nội dung backend đã tách.
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.item});

  final NewsItem item;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  Article? _article;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final article = await getIt<OverviewRepository>().fetchArticle(
        widget.item.link,
      );
      if (mounted) setState(() => _article = article);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  Future<void> _openOriginal() async {
    final uri = Uri.tryParse(widget.item.link);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.inAppWebView);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final article = _article;
    final body = AppTextStyles.body.copyWith(
      color: palette.textPrimary,
      height: 1.6,
      fontSize: 17,
    );
    final caption = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(article?.source ?? l10n.overviewNews),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              widget.item.title,
              style: AppTextStyles.title.copyWith(color: palette.textPrimary),
            ),
            if (widget.item.published != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                MarketFormat.dateTime(widget.item.published),
                style: caption,
              ),
            ],
            if (widget.item.summary case final summary?) ...[
              const SizedBox(height: AppSpacing.md),
              NeuSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.newsSummary,
                          style: AppTextStyles.headline.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        StatusBadge(
                          label: switch (widget.item.sentiment) {
                            'POSITIVE' => l10n.newsPositive,
                            'NEGATIVE' => l10n.newsNegative,
                            _ => l10n.newsNeutral,
                          },
                          tone: sentimentTone(widget.item.sentiment),
                        ),
                        for (final s in widget.item.symbols)
                          StatusBadge(
                            label: s.symbol,
                            tone: sentimentTone(s.sentiment),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      summary,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.newsAiNote, style: caption),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (_errorKey != null)
              NeuErrorView(message: l10n.apiError(_errorKey!), onRetry: _load)
            else if (article == null)
              const NeuSkeleton(height: 320)
            else ...[
              if (article.description.isNotEmpty)
                Text(
                  article.description,
                  style: body.copyWith(fontWeight: FontWeight.w600),
                ),
              for (final block in article.blocks)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: switch (block.type) {
                    'image' => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSpacing.sm),
                          child: Image.network(
                            block.url ?? '',
                            fit: BoxFit.fitWidth,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        if (block.text.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(block.text, style: caption),
                          ),
                      ],
                    ),
                    'heading' => Text(
                      block.text,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    _ => Text(block.text, style: body),
                  },
                ),
            ],
            // Bài video hoặc dạng lạ không tách được thì còn đường xem bản gốc.
            if (article != null || _errorKey != null) ...[
              const SizedBox(height: AppSpacing.lg),
              CupertinoButton(
                onPressed: _openOriginal,
                child: Text(
                  l10n.newsOpenOriginal,
                  style: AppTextStyles.label.copyWith(color: palette.accent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
