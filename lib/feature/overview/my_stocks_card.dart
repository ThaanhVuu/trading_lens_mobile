import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Các mã đang theo dõi ở Tổng quan, giá chạy trực tiếp. Chưa theo dõi mã nào thì ẩn.
class MyStocksCard extends StatefulWidget {
  const MyStocksCard({super.key, required this.repository, required this.hub});

  final WatchlistAlertRepository repository;
  final MarketWsHub hub;

  static const _limit = 5;

  @override
  State<MyStocksCard> createState() => _MyStocksCardState();
}

class _MyStocksCardState extends State<MyStocksCard> {
  late final StreamSubscription<PriceTick> _ticks;
  List<WatchlistItem> _items = const [];
  Set<String> _subscribed = {};
  bool? _visible;

  @override
  void initState() {
    super.initState();
    _ticks = widget.hub.tickStream.listen(_onTick);
  }

  /// Tab ẩn bị tắt `TickerMode`: quay lại thì tải lại, vì danh sách có thể vừa đổi.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && _visible != true) _load();
    _visible = visible;
  }

  @override
  void dispose() {
    _ticks.cancel();
    widget.hub.unsubscribe(_subscribed);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final lists = await widget.repository.listWatchlists();
      if (!mounted) return;
      final byCode = {
        for (final list in lists)
          for (final item in list.items) item.code: item,
      };
      final items = byCode.values.take(MyStocksCard._limit).toList();
      final codes = {for (final item in items) item.code};
      final added = codes.difference(_subscribed);
      final removed = _subscribed.difference(codes);
      _subscribed = codes;
      setState(() => _items = items);
      widget.hub.subscribe(added);
      widget.hub.unsubscribe(removed);
    } on ApiException {
      // Giữ danh sách đang có.
    }
  }

  void _onTick(PriceTick tick) {
    final index = _items.indexWhere((item) => item.code == tick.code);
    if (index < 0 || !mounted) return;
    setState(
      () => _items = [..._items]..[index] = _items[index].copyWithTick(tick),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: NeuSectionCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.digestMine,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    onPressed: () => context.go(AppRouter.watchlist),
                    child: Text(
                      context.l10n.overviewMineAll,
                      style: AppTextStyles.label.copyWith(
                        color: palette.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final item in _items)
              SymbolTile(
                key: ValueKey(item.code),
                code: item.code,
                subtitle: item.name,
                exchange: item.exchange,
                price: item.close,
                changePct: item.changePct,
                volume: item.volume,
                showDivider: true,
                onTap: () => context.push('/stocks/${item.code}'),
              ),
          ],
        ),
      ),
    );
  }
}
