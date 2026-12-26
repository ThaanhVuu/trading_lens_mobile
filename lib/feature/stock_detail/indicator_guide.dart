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
Future<void> showIndicatorGuide(
  BuildContext context,
) => showNeuBottomSheet<void>(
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
    Widget item((String, String) entry) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.$1,
            style: AppTextStyles.body.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            entry.$2,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(ctx.l10n.guideOnPrice),
        for (final e in _onPrice(ctx.l10n)) item(e),
        heading(ctx.l10n.guideBelow),
        for (final e in _below(ctx.l10n)) item(e),
        Text(
          ctx.l10n.guideFooter,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  },
);
