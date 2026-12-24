import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/chart/equity_curve_chart.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class IndexDetailScreen extends StatefulWidget {
  const IndexDetailScreen({super.key, required this.code});

  final String code;

  @override
  State<IndexDetailScreen> createState() => _IndexDetailScreenState();
}

class _IndexDetailScreenState extends State<IndexDetailScreen> {
  final _repo = getIt<MarketRepository>();
  bool _loading = true;
  String? _error;
  List<CandlePoint> _candles = const [];
  List<String> _members = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.fetchCandles(widget.code),
        _repo.fetchIndexMembers(widget.code),
      ]);
      if (!mounted) return;
      final mems = results[1] as List<IndexMembers>;
      setState(() {
        _candles = results[0] as List<CandlePoint>;
        _members = mems.isNotEmpty ? mems.first.symbols : const [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final latest = _candles.isNotEmpty ? _candles.last.close : null;

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(widget.code),
      ),
      child: SafeArea(
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.screenH),
                child: NeuSkeleton(height: 220),
              )
            : _error != null
            ? NeuErrorView(message: _error!, onRetry: _load)
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                children: [
                  NeuSectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MarketFormat.indexValue(latest),
                          style: AppTextStyles.displayPrice.copyWith(
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          height: 160,
                          child: EquityCurveChart(
                            points: _candles
                                .where((c) => c.close != null)
                                .map((c) => c.close!)
                                .toList(),
                            color: palette.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  NeuSectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thành phần (${_members.length} mã)',
                          style: AppTextStyles.headline.copyWith(
                            color: palette.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final s in _members)
                              NeuChip(
                                label: s,
                                selected: false,
                                onTap: () => context.push('/stocks/$s'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
