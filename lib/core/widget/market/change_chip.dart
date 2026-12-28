import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class ChangeChip extends StatelessWidget {
  const ChangeChip({
    super.key,
    required this.changePct,
    this.direction,
    this.height = AppSizes.chipHeight,
  });

  final double? changePct;
  final PriceDirection? direction;
  final double height;

  @override
  Widget build(BuildContext context) {
    final resolvedDir =
        direction ?? MarketFormat.resolveDirection(changePct: changePct);
    final color = MarketFormat.colorFor(context.market, resolvedDir);
    // Lớn theo cỡ chữ của máy, nếu không chữ to sẽ bị cắt chân.
    final fitted = math.max(
      height,
      MediaQuery.textScalerOf(context).scale(height),
    );
    final label = Text(
      MarketFormat.signedPct(changePct, withArrow: true),
      style: AppTextStyles.labelNumber.copyWith(
        color: color,
        fontWeight: context.isFrost ? FontWeight.w600 : null,
      ),
      maxLines: 1,
    );
    if (context.isFrost) {
      return FrostTag(color: color, height: fitted, child: label);
    }
    return Container(
      height: fitted,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.smAll,
      ),
      child: label,
    );
  }
}
