import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

List<(String, String)> _onPrice(AppLocalizations l10n) => [
  (l10n.guideSmaTitle, l10n.guideSmaBody),
  (l10n.guideEmaTitle, l10n.guideEmaBody),
  (l10n.guideBollingerTitle, l10n.guideBollingerBody),
  (l10n.guideVwapTitle, l10n.guideVwapBody),
];

List<(String, String)> _below(AppLocalizations l10n) => [
  (l10n.guideRsiTitle, l10n.guideRsiBody),
  (l10n.guideMacdTitle, l10n.guideMacdBody),
  (l10n.guideStochasticTitle, l10n.guideStochasticBody),
  (l10n.guideAtrTitle, l10n.guideAtrBody),
  (l10n.guideMomentumTitle, l10n.guideMomentumBody),
];

/// Giải thích chỉ báo bằng lời thường, cho người không chuyên.
Future<void> showIndicatorGuide(BuildContext context) =>
    showNeuBottomSheet<void>(
      context: context,
      title: context.l10n.guideTitle,
      builder: (ctx) {
        final palette = ctx.palette;
        Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(
            text,
            style: AppTextStyles.label.copyWith(color: palette.accent),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(ctx.l10n.guideOnPrice),
            for (final e in _onPrice(ctx.l10n)) _GuideItem(e),
            heading(ctx.l10n.guideBelow),
            for (final e in _below(ctx.l10n)) _GuideItem(e),
            Text(
              ctx.l10n.guideFooter,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        );
      },
    );

/// Giải thích các tín hiệu ở màn đầu tư thử.
Future<void> showSignalGuide(BuildContext context) => showNeuBottomSheet<void>(
  context: context,
  title: context.l10n.simGuideTitle,
  builder: (ctx) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final entry in [
        ('SMA 10/30', ctx.l10n.simGuideSma),
        ('EMA 10/30', ctx.l10n.simGuideEma),
        ('MACD 12/26/9', ctx.l10n.simGuideMacd),
        ('RSI 14', ctx.l10n.simGuideRsi),
        (ctx.l10n.simGuideForecastTitle, ctx.l10n.simGuideForecast),
        (ctx.l10n.simGuideRankTitle, ctx.l10n.simGuideRank),
        (ctx.l10n.simGuideModelsTitle, ctx.l10n.simGuideModels),
        (ctx.l10n.simGuideReadTitle, ctx.l10n.simGuideRead),
      ])
        _GuideItem(entry),
    ],
  ),
);

class _GuideItem extends StatelessWidget {
  const _GuideItem(this.entry);

  final (String, String) entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.$1,
          style: AppTextStyles.body.copyWith(
            color: context.palette.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          entry.$2,
          style: AppTextStyles.label.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
      ],
    ),
  );
}
