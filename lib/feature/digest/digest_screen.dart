import 'package:byte_trading_mobile/core/widget/frost/frost_switch.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_tile.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class DigestScreen extends StatefulWidget {
  const DigestScreen({
    super.key,
    required this.repository,
    required this.signedIn,
    required this.onLinkTelegram,
  });

  final DigestRepository repository;
  final bool signedIn;

  /// Mở bot Telegram để liên kết tài khoản.
  final Future<void> Function() onLinkTelegram;

  @override
  State<DigestScreen> createState() => _DigestScreenState();
}

class _DigestScreenState extends State<DigestScreen> {
  Digest? _digest;
  MyDigest? _mine;
  bool? _linked;
  bool _mineFailed = false;
  bool _linkFailed = false;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final digest = await widget.repository.fetch();
      if (!mounted) return;
      setState(() {
        _digest = digest;
        _errorKey = null;
      });
      if (!widget.signedIn) return;
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
      return;
    }
    await _loadMine();
  }

  /// Phần riêng hỏng thì chỉ báo tại chỗ, bản tin vẫn đọc được.
  Future<void> _loadMine() async {
    try {
      final mine = await widget.repository.fetchMine();
      if (!mounted) return;
      setState(() {
        _mine = mine;
        _mineFailed = false;
      });
    } on ApiException {
      if (mounted) setState(() => _mineFailed = true);
      return;
    }
    try {
      final linked = await widget.repository.isTelegramLinked();
      if (!mounted) return;
      setState(() {
        _linked = linked;
        _linkFailed = false;
      });
    } on ApiException {
      if (mounted) setState(() => _linkFailed = true);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await _load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final digest = _digest;
    final error = _errorKey;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.digestTitle),
      ),
      child: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverRefreshControl(onRefresh: _load),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              sliver: SliverList.list(
                children: [
                  if (error != null) ...[
                    NeuErrorView(message: l10n.apiError(error), onRetry: _load),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (digest != null) ...[
                    _Points(digest: digest),
                    const SizedBox(height: AppSpacing.lg),
                    if (widget.signedIn)
                      ..._personal(context)
                    else
                      _SignInCard(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      digest.aiWritten
                          ? l10n.digestAiNote
                          : l10n.digestDataNote,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ] else if (error == null)
                    const NeuSkeleton(height: 260),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _personal(BuildContext context) {
    final mine = _mine;
    if (mine == null) {
      return _mineFailed
          ? [
              Text(
                context.l10n.digestMineFailed,
                style: AppTextStyles.body.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ]
          : const [NeuSkeleton(height: 120)];
    }
    return [
      _Movers(movers: mine.movers),
      const SizedBox(height: AppSpacing.lg),
      _TelegramCard(
        subscribed: mine.subscribed,
        linked: _linked,
        linkFailed: _linkFailed,
        onChanged: (on) => _run(() => widget.repository.setSubscribed(on)),
        onLink: () => _run(widget.onLinkTelegram),
      ),
    ];
  }
}

class _Points extends StatelessWidget {
  const _Points({required this.digest});

  final Digest digest;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return NeuSectionCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.sessionOn(MarketFormat.isoDate(digest.tradingDate)),
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            digest.title,
            style: AppTextStyles.title.copyWith(
              color: palette.textPrimary,
              fontSize: 20,
            ),
          ),
          for (final point in digest.points) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              point,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const HintTap(
            terms: [
              MarketTerm.marketIndex,
              MarketTerm.breadth,
              MarketTerm.volume,
              MarketTerm.foreign,
            ],
            child: SizedBox(
              height: AppSizes.minTouch,
              child: Align(alignment: Alignment.centerLeft, child: _HintLine()),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintLine extends StatelessWidget {
  const _HintLine();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const HintIcon(),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(
          context.l10n.digestTerms,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(color: context.palette.accent),
        ),
      ),
    ],
  );
}

class _Movers extends StatelessWidget {
  const _Movers({required this.movers});

  final List<DigestMover> movers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return NeuSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SectionTitle(l10n.digestMine),
          ),
          if (movers.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Text(
                l10n.digestMineEmpty,
                style: AppTextStyles.body.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            )
          else
            for (final m in movers)
              SymbolTile(
                code: m.symbol,
                price: m.close,
                changePct: m.changePct,
                showDivider: true,
                onTap: () => context.push('/stocks/${m.symbol}'),
              ),
        ],
      ),
    );
  }
}

class _TelegramCard extends StatelessWidget {
  const _TelegramCard({
    required this.subscribed,
    required this.linked,
    required this.linkFailed,
    required this.onChanged,
    required this.onLink,
  });

  final bool subscribed;

  /// Null khi chưa biết.
  final bool? linked;
  final bool linkFailed;
  final ValueChanged<bool> onChanged;
  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return NeuSectionCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Expanded(child: SectionTitle(l10n.digestTelegram)),
                AppSwitch(value: subscribed, onChanged: onChanged),
              ],
            ),
          ),
          Text(
            subscribed && linkFailed
                ? l10n.digestTelegramUnknown
                : subscribed && linked == false
                ? l10n.digestTelegramUnlinked
                : l10n.digestTelegramNote,
            style: AppTextStyles.body.copyWith(color: palette.textSecondary),
          ),
          if (subscribed && linked == false)
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: onLink,
              child: Text(
                l10n.digestLink,
                style: AppTextStyles.body.copyWith(color: palette.accent),
              ),
            ),
        ],
      ),
    );
  }
}

class _SignInCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return NeuSectionCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.digestGuest,
            style: AppTextStyles.body.copyWith(color: palette.textSecondary),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => context.push(AppRouter.login),
            child: Text(
              l10n.loginTextButton,
              style: AppTextStyles.body.copyWith(color: palette.accent),
            ),
          ),
        ],
      ),
    );
  }
}
