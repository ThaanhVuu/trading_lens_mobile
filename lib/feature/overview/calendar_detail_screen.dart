import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/overview/calendar_topic.dart';
import 'package:byte_trading_mobile/feature/overview/economic_item_screen.dart';
import 'package:byte_trading_mobile/feature/overview/economy_card.dart';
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
  List<EconomicIndicator> _economy = const [];
  String? _errorKey;
  final _open = <CalendarTopic>{};

  @override
  void initState() {
    super.initState();
    _load();
    _loadEconomy();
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

  /// Phần bổ sung: không tải được thì chỉ ẩn bảng, danh sách vẫn xem bình thường.
  Future<void> _loadEconomy() async {
    try {
      final economy = await getIt<OverviewRepository>().fetchEconomy();
      if (mounted) setState(() => _economy = economy);
    } on ApiException {
      return;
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
              widget.event.shortTitle(l10n),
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
            if (_economy.isNotEmpty && date != null) ...[
              EconomyCard(indicators: _economy, releaseDate: date),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (_errorKey != null)
              NeuErrorView(message: l10n.apiError(_errorKey!), onRetry: _load)
            else if (detail == null)
              const NeuSkeleton(height: 320)
            else if (detail.items.isEmpty)
              Text(l10n.calendarNoItems, style: caption)
            else ...[
              Text(l10n.calendarItemCount(detail.items.length), style: caption),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.calendarIntro, style: caption),
              const SizedBox(height: AppSpacing.md),
              NeuSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, group) in CalendarTopic.group(
                      detail.items,
                    ).entries.indexed)
                      _TopicSection(
                        topic: group.key,
                        items: group.value,
                        open: _open.contains(group.key),
                        showDivider: i > 0,
                        onTap: () => setState(() {
                          if (!_open.remove(group.key)) _open.add(group.key);
                        }),
                        onItem: (item) => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => EconomicItemScreen(
                              title: item,
                              releaseDate: widget.event.releaseDate ?? '',
                            ),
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

class _TopicSection extends StatelessWidget {
  const _TopicSection({
    required this.topic,
    required this.items,
    required this.open,
    required this.showDivider,
    required this.onTap,
    required this.onItem,
  });

  final CalendarTopic topic;
  final List<String> items;
  final bool open;
  final bool showDivider;
  final VoidCallback onTap;
  final ValueChanged<String> onItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(top: BorderSide(color: palette.outline))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(topic.icon, size: 22, color: palette.accent),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${topic.title(l10n)} (${items.length})',
                            style: AppTextStyles.body.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            topic.meaning(l10n),
                            style: AppTextStyles.label.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(
                      open
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 16,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            for (final item in items)
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onItem(item),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.minTouch,
                    ),
                    margin: const EdgeInsets.only(left: 22 + AppSpacing.md),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: palette.outline)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item,
                            style: AppTextStyles.label.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 14,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
