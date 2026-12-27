import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Mở giải thích của [terms]. Tiêu đề sheet là thuật ngữ khi chỉ có một.
Future<void> showTermHint(BuildContext context, List<MarketTerm> terms) async {
  final openAll = await showNeuBottomSheet<bool>(
    context: context,
    title: terms.length == 1
        ? terms.single.title(context.l10n)
        : context.l10n.hintOpen,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final term in terms) TermText(term, showTitle: terms.length > 1),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(sheet).pop(true),
          child: Text(
            sheet.l10n.hintMore,
            style: AppTextStyles.body.copyWith(color: sheet.palette.accent),
          ),
        ),
      ],
    ),
  );
  if (openAll == true && context.mounted) context.push(AppRouter.handbook);
}

class TermText extends StatelessWidget {
  const TermText(this.term, {super.key, this.showTitle = true});

  final MarketTerm term;
  final bool showTitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Text(
            term.title(context.l10n),
            style: AppTextStyles.body.copyWith(
              color: context.palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          term.body(context.l10n),
          style: AppTextStyles.body.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class HintIcon extends StatelessWidget {
  const HintIcon({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    CupertinoIcons.question_circle,
    size: size,
    color: context.palette.accent,
  );
}

/// Bọc một nhãn để bấm vào là xem giải thích.
class HintTap extends StatelessWidget {
  const HintTap({super.key, required this.terms, required this.child});

  final List<MarketTerm> terms;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: context.l10n.hintOpen,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showTermHint(context, terms),
      child: child,
    ),
  );
}

/// Tiêu đề của một thẻ. Có [terms] thì cả dòng bấm được để xem giải thích.
///
/// Cao sẵn 44 nên thẻ chứa nó để padding trên bằng 0.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.text, {
    super.key,
    this.terms = const [],
    this.trailing,
  });

  final String text;
  final List<MarketTerm> terms;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      child: Row(
        children: [
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.headline.copyWith(
                color: context.palette.textPrimary,
              ),
            ),
          ),
          if (terms.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.xs),
            const HintIcon(),
          ],
        ],
      ),
    );
    return Row(
      children: [
        Expanded(
          child: terms.isEmpty ? title : HintTap(terms: terms, child: title),
        ),
        if (trailing case final widget?) ...[
          const SizedBox(width: AppSpacing.sm),
          widget,
        ],
      ],
    );
  }
}
