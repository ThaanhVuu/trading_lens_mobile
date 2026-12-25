import 'dart:async';

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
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
        message: 'Không tải được giá tiền số',
        onRetry: _load,
      );
    }
    final coins = _coins;
    if (coins == null) return const NeuSkeleton(height: 200);

    return Column(
      children: [
        for (final coin in coins) ...[
          NeuPressable(
            onPressed: () => context.push('/crypto/${coin.code}'),
            child: NeuSectionCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      coin.name,
                      style: AppTextStyles.label.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MarketFormat.usdt(
                          _ticks[coin.code]?.close ?? coin.close,
                        ),
                        style: AppTextStyles.labelNumber.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ChangeChip(
                        changePct:
                            _ticks[coin.code]?.changePct ?? coin.changePct,
                        direction: MarketFormat.resolveDirection(
                          changePct:
                              _ticks[coin.code]?.changePct ?? coin.changePct,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          'Giá USDT theo Binance, thay đổi so với giá đóng cửa hôm trước (UTC).',
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}
