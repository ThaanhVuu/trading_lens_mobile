import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/feature/overview/article_screen.dart';
import 'package:byte_trading_mobile/feature/overview/calendar_detail_screen.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Một bài báo; bấm để đọc ngay trong app.
class NewsTile extends StatelessWidget {
  const NewsTile({super.key, required this.item});

  final NewsItem item;

  void _open(BuildContext context) {
    // Navigator gốc để trang đọc phủ cả thanh tab.
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(CupertinoPageRoute<void>(builder: (_) => ArticleScreen(item: item)));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context),
      child: _Row(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.published != null)
              Text(
                MarketFormat.dateTime(item.published),
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CalendarTile extends StatelessWidget {
  const CalendarTile({super.key, required this.event});

  final CalendarEvent event;

  void _open(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(
        builder: (_) => CalendarDetailScreen(event: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context),
      child: _Row(
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: Text(
                event.releaseDate ?? '—',
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.accent,
                ),
              ),
            ),
            Expanded(
              child: Text(
                event.title,
                style: AppTextStyles.label.copyWith(color: palette.textPrimary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.palette.outline)),
    ),
    child: child,
  );
}
