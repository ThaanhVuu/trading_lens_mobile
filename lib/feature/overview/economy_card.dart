import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Kết quả của một kỳ công bố đặt cạnh kỳ trước đó. Chưa tới ngày công bố thì cột
/// kỳ này để trống, người xem vẫn biết đang so với số nào.
class EconomyCard extends StatefulWidget {
  const EconomyCard({
    super.key,
    required this.indicators,
    required this.releaseDate,
  });

  final List<EconomicIndicator> indicators;
  final DateTime releaseDate;

  @override
  State<EconomyCard> createState() => _EconomyCardState();
}

class _EconomyCardState extends State<EconomyCard> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final caption = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );
    // Báo cáo đầu tháng này nói về tháng trước.
    final period = DateTime(
      widget.releaseDate.year,
      widget.releaseDate.month - 1,
    );
    // GDP chỉ có ở báo cáo quý.
    final shown = widget.indicators
        .where((i) => i.code != 'GDP' || period.month % 3 == 0)
        .toList();

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.economyTitle,
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row(
            Text(l10n.economyUnit, style: caption),
            Text(l10n.economyThis, style: caption, textAlign: TextAlign.end),
            Text(
              l10n.economyPrevious,
              style: caption,
              textAlign: TextAlign.end,
            ),
          ),
          for (final indicator in shown) _indicator(context, indicator, period),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.economyNote, style: caption),
        ],
      ),
    );
  }

  Widget _indicator(
    BuildContext context,
    EconomicIndicator indicator,
    DateTime period,
  ) {
    final palette = context.palette;
    final l10n = context.l10n;
    final current = indicator.points
        .where((p) => p.period == period)
        .firstOrNull;
    final previous = indicator.points
        .where((p) => p.period.isBefore(period))
        .firstOrNull;
    final number = AppTextStyles.bodyNumber.copyWith(
      color: palette.textPrimary,
    );
    final quote = (current ?? previous)?.quote ?? '';
    final open = _open == indicator.code;

    return Semantics(
      button: true,
      expanded: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _open = open ? null : indicator.code),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.outline)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _row(
                Text(
                  l10n.economyName(indicator.code),
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  current == null
                      ? l10n.economyPending
                      : economyValue(l10n, indicator.code, current.value),
                  textAlign: TextAlign.end,
                  style: current == null
                      ? AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        )
                      : number.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  previous == null
                      ? '—'
                      : economyValue(l10n, indicator.code, previous.value),
                  textAlign: TextAlign.end,
                  style: number.copyWith(color: palette.textSecondary),
                ),
              ),
              if (open && quote.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.economyQuote(quote),
                  style: AppTextStyles.label.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(Widget name, Widget current, Widget previous) => Row(
    children: [
      Expanded(flex: 5, child: name),
      const SizedBox(width: AppSpacing.sm),
      Expanded(flex: 4, child: current),
      const SizedBox(width: AppSpacing.sm),
      Expanded(flex: 4, child: previous),
    ],
  );
}

/// Phần trăm so với cùng kỳ; riêng cán cân thương mại nói thẳng thừa hay thiếu.
String economyValue(AppLocalizations l10n, String code, double value) {
  final number = MarketFormat.decimal(value.abs());
  if (code == 'TRADE_BALANCE') {
    return value < 0
        ? l10n.economyDeficit(number)
        : l10n.economySurplus(number);
  }
  return '${value < 0 ? '-' : '+'}$number%';
}
