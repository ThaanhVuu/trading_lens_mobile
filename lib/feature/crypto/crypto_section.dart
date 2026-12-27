import 'dart:async';

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Danh sách đồng tiền số, giá chạy theo WebSocket.
class CryptoSection extends StatefulWidget {
  const CryptoSection({
    super.key,
    required this.repository,
    required this.wsHub,
  });

  final ForecastRepository repository;
  final MarketWsHub wsHub;

  @override
  State<CryptoSection> createState() => _CryptoSectionState();
}

class _CryptoSectionState extends State<CryptoSection> {
  List<Coin>? _coins;
  bool _failed = false;
  final Map<String, PriceTick> _ticks = {};
  StreamSubscription<PriceTick>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.wsHub.tickStream.listen((tick) {
      if (_coins?.any((c) => c.code == tick.code) ?? false) {
        setState(() => _ticks[tick.code] = tick);
      }
    });
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final coins = await widget.repository.fetchCoins();
      if (!mounted) return;
      widget.wsHub.subscribe([for (final c in coins) c.code]);
      setState(() => _coins = coins);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    final coins = _coins;
    if (coins != null) {
      widget.wsHub.unsubscribe([for (final c in coins) c.code]);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (_failed) {
      return NeuErrorView(
        message: context.l10n.cryptoLoadFailed,
        onRetry: _load,
      );
    }
    final coins = _coins;
    if (coins == null) return const NeuSkeleton(height: 200);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeuSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, coin) in coins.indexed)
                _CoinRow(
                  coin: coin,
                  // Hub giữ giá mới nhất nên mở lại tab không hiện giá cũ.
                  tick:
                      _ticks[coin.code] ?? widget.wsHub.latestTicks[coin.code],
                  showDivider: i > 0,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          context.l10n.cryptoNote,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}

class _CoinRow extends StatelessWidget {
  const _CoinRow({required this.coin, this.tick, required this.showDivider});

  final Coin coin;
  final PriceTick? tick;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final changePct = tick?.changePct ?? coin.changePct;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/crypto/${coin.code}'),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.symbolRowHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(top: BorderSide(color: palette.outline))
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.name,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      coin.code.replaceFirst('USDT', ''),
                      style: AppTextStyles.label.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MarketFormat.usdt(tick?.close ?? coin.close),
                    style: AppTextStyles.labelNumber.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ChangeChip(
                    changePct: changePct,
                    direction: MarketFormat.resolveDirection(
                      changePct: changePct,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
