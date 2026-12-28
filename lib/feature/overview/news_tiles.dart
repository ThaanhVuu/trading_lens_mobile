import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/overview/article_screen.dart';
import 'package:byte_trading_mobile/feature/overview/calendar_detail_screen.dart';
import 'package:byte_trading_mobile/feature/overview/calendar_topic.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

StatusTone sentimentTone(String? sentiment) => switch (sentiment) {
  'POSITIVE' => StatusTone.success,
  'NEGATIVE' => StatusTone.danger,
  _ => StatusTone.neutral,
};

/// Một bài báo; bấm để đọc ngay trong app.
class NewsTile extends StatelessWidget {
  const NewsTile({super.key, required this.item, this.showDivider = true});

  final NewsItem item;
  final bool showDivider;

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
        showDivider: showDivider,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.published != null)
                  Text(
                    MarketFormat.dateTime(item.published),
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                for (final s in item.symbols)
                  StatusBadge(
                    label: s.symbol,
                    tone: sentimentTone(s.sentiment),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CalendarTile extends StatelessWidget {
  const CalendarTile({super.key, required this.event, this.showDivider = true});

  final CalendarEvent event;
  final bool showDivider;

  void _open(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute<void>(
        builder: (_) => CalendarDetailScreen(event: event),
      ),
    );
  }

  String? _countdown(BuildContext context) {
    final date = DateTime.tryParse(event.releaseDate ?? '');
    if (date == null) return null;
    final now = DateTime.now();
    final days = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    if (days > 0) return context.l10n.calendarDaysLeft(days);
    return days == 0
        ? context.l10n.calendarToday
        : context.l10n.calendarReleased;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context),
      child: _Row(
        showDivider: showDivider,
        child: Row(
          children: [
            SizedBox(
              width: 92,
              child: Text(
                MarketFormat.isoDate(event.releaseDate),
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.accent,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.shortTitle(context.l10n),
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_countdown(context) case final text?)
                    Text(
                      text,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.child, required this.showDivider});

  final Widget child;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      border: showDivider
          ? Border(top: BorderSide(color: context.palette.outline))
          : null,
    ),
    child: child,
  );
}
