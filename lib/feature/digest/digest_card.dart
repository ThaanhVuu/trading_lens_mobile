import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Thẻ ở Tổng quan: chỉ hiện câu tóm tắt, bấm vào để đọc cả bản tin.
class DigestCard extends StatelessWidget {
  const DigestCard({super.key, required this.digest});

  final Digest digest;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final caption = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );
    return NeuPressable(
      card: true,
      depth: 4,
      padding: const EdgeInsets.all(AppSpacing.lg),
      onPressed: () => context.push(AppRouter.digest),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.l10n.digestTitle} · '
                  '${MarketFormat.isoDate(digest.tradingDate)}',
                  style: caption,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  digest.title,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: palette.textSecondary,
          ),
        ],
      ),
    );
  }
}
