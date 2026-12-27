import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Xem một ngày công bố ngay trong app: những số liệu nào ra hôm đó.
class CalendarDetailScreen extends StatefulWidget {
  const CalendarDetailScreen({super.key, required this.event});

  final CalendarEvent event;

  @override
  State<CalendarDetailScreen> createState() => _CalendarDetailScreenState();
}

class _CalendarDetailScreenState extends State<CalendarDetailScreen> {
  CalendarDetail? _detail;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final detail = await getIt<OverviewRepository>().fetchCalendarDetail(
        widget.event.releaseDate ?? '',
      );
      if (mounted) setState(() => _detail = detail);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  Future<void> _openOriginal() async {
    final uri = Uri.tryParse(widget.event.source);
    if (uri == null || !uri.hasScheme) return;
    // Nguồn là PDF, webview trong app trên Android không hiển thị được.
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final detail = _detail;
    final date = DateTime.tryParse(widget.event.releaseDate ?? '');
    final now = DateTime.now();
    // Tính trên mốc UTC để giờ mùa hè không làm lệch số ngày.
    final days = date == null
        ? null
        : DateTime.utc(
            date.year,
            date.month,
            date.day,
          ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    final caption = AppTextStyles.label.copyWith(color: palette.textSecondary);

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.overviewCalendar),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              widget.event.title,
              style: AppTextStyles.title.copyWith(color: palette.textPrimary),
            ),
            if (date != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                [
                  DateFormat('dd/MM/yyyy').format(date),
                  if (days != null && days > 0) l10n.calendarDaysLeft(days),
                  if (days == 0) l10n.calendarToday,
                  if (days != null && days < 0) l10n.calendarReleased,
                ].join(' · '),
                style: AppTextStyles.labelNumber.copyWith(
                  color: palette.accent,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (_errorKey != null)
              NeuErrorView(message: l10n.apiError(_errorKey!), onRetry: _load)
            else if (detail == null)
              const NeuSkeleton(height: 320)
            else if (detail.items.isEmpty)
              Text(l10n.calendarNoItems, style: caption)
            else ...[
              Text(l10n.calendarItemCount(detail.items.length), style: caption),
              const SizedBox(height: AppSpacing.sm),
              NeuSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < detail.items.length; i++)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          border: i == 0
                              ? null
                              : Border(top: BorderSide(color: palette.outline)),
                        ),
                        child: Text(
                          detail.items[i],
                          style: AppTextStyles.body.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            CupertinoButton(
              onPressed: _openOriginal,
              child: Text(
                l10n.calendarOpenSource,
                style: AppTextStyles.label.copyWith(color: palette.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
