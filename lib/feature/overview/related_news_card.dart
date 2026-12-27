import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/overview/news_tiles.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Tin nhắc tới một mã. Phần phụ của trang chi tiết: không có tin hoặc lỗi thì ẩn.
class RelatedNewsCard extends StatefulWidget {
  const RelatedNewsCard({
    super.key,
    required this.code,
    required this.repository,
  });

  final String code;
  final OverviewRepository repository;

  @override
  State<RelatedNewsCard> createState() => _RelatedNewsCardState();
}

class _RelatedNewsCardState extends State<RelatedNewsCard> {
  List<NewsItem> _news = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final news = await widget.repository.fetchNewsOf(widget.code);
      if (mounted) setState(() => _news = news);
    } on ApiException {
      // Ẩn thẻ.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_news.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: NeuSectionCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                context.l10n.newsRelated,
                style: AppTextStyles.headline.copyWith(
                  color: context.palette.textPrimary,
                ),
              ),
            ),
            for (final item in _news) NewsTile(item: item),
          ],
        ),
      ),
    );
  }
}
