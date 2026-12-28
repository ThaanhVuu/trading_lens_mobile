import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Nhận xét danh mục: chỉ gọi máy chủ khi người dùng bấm, vì mỗi lần tốn một lượt AI.
class ReviewCard extends StatefulWidget {
  const ReviewCard({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  PortfolioReview? _review;
  bool _loading = false;
  String? _errorKey;

  Future<void> _ask() async {
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    try {
      final review = await widget.repository.review();
      if (mounted) setState(() => _review = review);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final review = _review;
    final secondary = AppTextStyles.body.copyWith(color: palette.textSecondary);
    return NeuSectionCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(l10n.reviewTitle),
          if (review == null) ...[
            Text(l10n.reviewIntro, style: secondary),
            const SizedBox(height: AppSpacing.md),
            if (_errorKey case final key?) ...[
              Text(
                l10n.apiError(key),
                style: AppTextStyles.body.copyWith(color: palette.danger),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            NeuPressable(
              fill: palette.accent,
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              onPressed: _loading ? null : _ask,
              child: _loading
                  ? CupertinoActivityIndicator(color: palette.onAccent)
                  : Text(
                      l10n.reviewAsk,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.onAccent,
                        fontSize: 15,
                      ),
                    ),
            ),
          ] else ...[
            for (final finding in review.findings) _FindingRow(finding),
            const SizedBox(height: AppSpacing.sm),
            Text(
              review.comment ?? l10n.reviewNoComment,
              style: review.comment == null
                  ? secondary
                  : AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.reviewNote,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  const _FindingRow(this.finding);

  final PortfolioFinding finding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final subject = finding.subject;
    final pct = MarketFormat.decimal(finding.value?.abs() ?? 0, 1);
    final amount = '${MarketFormat.price(finding.amount?.abs() ?? 0)} đ';
    final text = switch (finding.kind) {
      'SINGLE_STOCK' => l10n.reviewSingleStock(subject, pct),
      'INDUSTRY' => l10n.reviewIndustry(subject, pct),
      'FEW_STOCKS' => l10n.reviewFewStocks(finding.value?.round() ?? 0),
      'SPREAD_OUT' => l10n.reviewSpreadOut(finding.value?.round() ?? 0),
      'BIGGEST_LOSS' => l10n.reviewBiggestLoss(subject, pct, amount),
      'BIGGEST_GAIN' => l10n.reviewBiggestGain(subject, pct, amount),
      'VS_INDEX' =>
        (finding.amount ?? 0) > 0
            ? l10n.reviewBeatsIndex(amount)
            : l10n.reviewTrailsIndex(amount),
      'THIN_TRADING' => l10n.reviewThinTrading(subject),
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    final (icon, color) = switch (finding.level) {
      'WARN' => (CupertinoIcons.exclamationmark_triangle, palette.danger),
      'GOOD' => (CupertinoIcons.checkmark_circle, context.market.up),
      _ => (CupertinoIcons.info_circle, palette.accent),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
