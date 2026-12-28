import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/stock_detail/indicator_guide.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Toàn bộ thuật ngữ của app, đọc từ trên xuống như một bài nhập môn.
class HandbookScreen extends StatelessWidget {
  const HandbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.handbookTitle),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(
              l10n.handbookIntro,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            for (final group in TermGroup.values) ...[
              const SizedBox(height: AppSpacing.lg),
              NeuSectionCard(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(switch (group) {
                      TermGroup.basics => l10n.handbookBasics,
                      TermGroup.prices => l10n.handbookPrices,
                      TermGroup.value => l10n.handbookValue,
                      TermGroup.tools => l10n.handbookTools,
                    }),
                    for (final term in MarketTerm.values)
                      if (term.group == group) TermText(term),
                    if (group == TermGroup.prices)
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => showIndicatorGuide(context),
                        child: Text(
                          l10n.guideTitle,
                          style: AppTextStyles.body.copyWith(
                            color: palette.accent,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
