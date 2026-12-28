import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/price_flash_text.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class SymbolTile extends StatefulWidget {
  const SymbolTile({
    super.key,
    required this.code,
    this.subtitle,
    this.exchange,
    this.price,
    this.reference,
    this.ceiling,
    this.floor,
    this.changePct,
    this.volume,
    this.extraBadge,
    this.onTap,
    this.showDivider = false,
  });

  final String code;
  final String? subtitle;
  final String? exchange;
  final double? price;
  final double? reference;
  final double? ceiling;
  final double? floor;
  final double? changePct;
  final num? volume;
  final Widget? extraBadge;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  State<SymbolTile> createState() => _SymbolTileState();
}

class _SymbolTileState extends State<SymbolTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dir = MarketFormat.resolveDirection(
      close: widget.price,
      reference: widget.reference,
      ceiling: widget.ceiling,
      floor: widget.floor,
      changePct: widget.changePct,
    );

    final metaParts = <String>[
      if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
        MarketFormat.companyName(widget.subtitle!),
      if (widget.exchange != null && widget.exchange!.isNotEmpty)
        widget.exchange!,
    ];

    final price = PriceFlashText(
      // Danh sách đổi thứ tự không được làm mã này nháy theo giá mã khác.
      key: ValueKey(widget.code),
      price: widget.price,
      volume: widget.volume,
      direction: dir,
    );
    final chip = ChangeChip(
      changePct: widget.changePct,
      direction: dir,
      height: 20,
    );
    // Kính mờ xếp giá và % trên một dòng cho gờ của ô % có chỗ thở. Chữ to thì vẫn xếp
    // chồng, không thì tên mã hết chỗ.
    final inline =
        context.isFrost && MediaQuery.textScalerOf(context).scale(1) <= 1.15;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.symbolRowHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: _pressed ? palette.surfaceElevated : const Color(0x00000000),
          border: widget.showDivider
              ? context.rowDivider(inset: AppSpacing.md)
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.code,
                        style: AppTextStyles.headline.copyWith(
                          color: palette.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      if (widget.volume != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            context.l10n.volumeShort(
                              MarketFormat.compactVolume(widget.volume),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelNumber.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      if (widget.extraBadge != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        widget.extraBadge!,
                      ],
                    ],
                  ),
                  if (metaParts.isNotEmpty)
                    Text(
                      metaParts.join(' · '),
                      style: AppTextStyles.label.copyWith(
                        color: palette.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (inline) ...[
              price,
              const SizedBox(width: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 78),
                child: Align(alignment: Alignment.centerRight, child: chip),
              ),
            ] else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [price, const SizedBox(height: 2), chip],
              ),
          ],
        ),
      ),
    );
  }
}
