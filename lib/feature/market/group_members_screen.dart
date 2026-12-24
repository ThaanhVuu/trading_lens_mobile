import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class GroupMembersScreen extends StatefulWidget {
  const GroupMembersScreen({super.key, required this.slug});

  final String slug;

  @override
  State<GroupMembersScreen> createState() => _GroupMembersScreenState();
}

class _GroupMembersScreenState extends State<GroupMembersScreen> {
  final _repo = getIt<MarketRepository>();
  bool _loading = true;
  String? _error;
  GroupMembers? _data;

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
      final data = await _repo.fetchGroupSymbols(widget.slug);
      if (!mounted) return;
      setState(() {
        _data = data;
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

    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(_data?.label ?? widget.slug),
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
                          '${_data!.label} (${_data!.symbols.length} mã)',
                          style: AppTextStyles.headline.copyWith(
                            color: palette.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                        if (_data!.observedOn != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Cập nhật: ${_data!.observedOn}',
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final s in _data!.symbols)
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
