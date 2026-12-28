import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:byte_trading_mobile/feature/assistant/result_views.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

const _maxQuestion = 500;

/// Máy chủ chỉ dùng ba lượt gần nhất.
const _historyTurns = 3;

class _Exchange {
  _Exchange(this.question);

  final String question;
  AssistantAnswer? answer;
  String? errorKey;
}

/// Hỏi đáp về số liệu trong app. Cuộc trò chuyện chỉ giữ khi màn hình còn mở.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({
    super.key,
    required this.repository,
    required this.signedIn,
    this.symbol,
  });

  final AssistantRepository repository;
  final bool signedIn;
  final String? symbol;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Exchange> _exchanges = [];
  bool _busy = false;
  int? _remaining;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final question = text.trim();
    if (question.isEmpty || _busy) return;
    _input.clear();
    final exchange = _Exchange(question);
    _exchanges.add(exchange);
    _ask(exchange);
  }

  Future<void> _ask(_Exchange exchange) async {
    if (_busy) return;
    final answered = [
      for (final e in _exchanges)
        if (e != exchange)
          if (e.answer case final answer?)
            (question: e.question, answer: answer.answer),
    ];
    setState(() {
      _busy = true;
      exchange.errorKey = null;
    });
    _scrollToEnd();
    try {
      final answer = await widget.repository.ask(
        exchange.question,
        symbol: widget.symbol,
        history: answered.length > _historyTurns
            ? answered.sublist(answered.length - _historyTurns)
            : answered,
      );
      exchange.answer = answer;
      _remaining = answer.remaining;
    } on ApiException catch (e) {
      exchange.errorKey = e.l10nKey;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final symbol = widget.symbol;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(
          symbol == null
              ? l10n.assistantTitle
              : '${l10n.assistantTitle} · $symbol',
        ),
      ),
      child: SafeArea(
        child: widget.signedIn
            ? Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: const EdgeInsets.all(AppSpacing.screenH),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_exchanges.isEmpty) _suggestions(context),
                          for (final exchange in _exchanges) ...[
                            _QuestionBubble(exchange.question),
                            const SizedBox(height: AppSpacing.md),
                            _reply(context, exchange),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _composer(context),
                ],
              )
            : NeuEmptyView(
                icon: CupertinoIcons.chat_bubble_2,
                message: l10n.authGuestAssistant,
                actionLabel: l10n.loginTextButton,
                onAction: () => context.push(AppRouter.login),
              ),
      ),
    );
  }

  Widget _suggestions(BuildContext context) {
    final l10n = context.l10n;
    final symbol = widget.symbol;
    final questions = symbol == null
        ? [
            l10n.assistantAskMarket,
            l10n.assistantAskScreen,
            l10n.assistantAskTest,
            l10n.assistantAskMonth,
            l10n.assistantAskCompare,
            l10n.assistantAskPortfolio,
          ]
        : [
            l10n.assistantAskOverview(symbol),
            l10n.assistantAskRank(symbol),
            l10n.assistantAskStreak(symbol),
            l10n.assistantAskNews(symbol),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.assistantIntro,
          style: AppTextStyles.body.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
        for (final question in questions) ...[
          const SizedBox(height: AppSpacing.md),
          NeuPressable(
            card: true,
            radius: AppRadius.md,
            padding: const EdgeInsets.all(AppSpacing.md),
            onPressed: () => _submit(question),
            child: Text(
              question,
              style: AppTextStyles.body.copyWith(color: context.palette.accent),
            ),
          ),
        ],
      ],
    );
  }

  Widget _reply(BuildContext context, _Exchange exchange) {
    final l10n = context.l10n;
    final answer = exchange.answer;
    if (answer != null) return _AnswerCard(answer);
    final error = exchange.errorKey;
    if (error != null) {
      return ApiErrorView(
        errorKey: error,
        retryLabel: l10n.assistantRetry,
        onRetry: () => _ask(exchange),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: NeuSectionCard(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                l10n.assistantThinking,
                style: AppTextStyles.label.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _composer(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final remaining = _remaining;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.sm,
        AppSpacing.screenH,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: NeuInset(
                  radius: AppRadius.md,
                  child: CupertinoTextField(
                    controller: _input,
                    placeholder: l10n.assistantHint,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _submit,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(_maxQuestion),
                    ],
                    cursorColor: palette.accent,
                    style: AppTextStyles.body.copyWith(
                      color: palette.textPrimary,
                    ),
                    placeholderStyle: AppTextStyles.body.copyWith(
                      color: palette.textSecondary,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              NeuPressable(
                fill: palette.accent,
                width: AppSizes.minTouch,
                height: AppSizes.minTouch,
                radius: AppRadius.pill,
                semanticLabel: l10n.assistantSend,
                onPressed: _busy ? null : () => _submit(_input.text),
                child: Icon(
                  CupertinoIcons.arrow_up,
                  size: 20,
                  color: palette.onAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            remaining == null
                ? l10n.assistantNote
                : '${l10n.assistantRemaining(remaining)}. ${l10n.assistantNote}',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _QuestionBubble extends StatelessWidget {
  const _QuestionBubble(this.question);

  final String question;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.xl),
        child: NeuBox(
          depth: 4,
          color: context.palette.accent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            question,
            style: AppTextStyles.body.copyWith(color: context.palette.onAccent),
          ),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard(this.data);

  final AssistantAnswer data;

  @override
  Widget build(BuildContext context) {
    final hasFacts =
        data.symbols.isNotEmpty ||
        data.market != null ||
        data.portfolio != null;
    // Bảng và biểu đồ cần hết chiều ngang; chỉ có chữ thì chừa lề phải như tin nhắn.
    final wide =
        data.table != null || data.study != null || data.months != null;
    return Padding(
      padding: EdgeInsets.only(right: wide ? 0 : AppSpacing.xl),
      child: NeuSectionCard(child: _content(context, hasFacts)),
    );
  }

  Widget _content(BuildContext context, bool hasFacts) {
    final l10n = context.l10n;
    final palette = context.palette;
    final market = data.market;
    final portfolio = data.portfolio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.answer,
          style: AppTextStyles.body.copyWith(color: palette.textPrimary),
        ),
        if (data.table case final table?) ResultTableView(table),
        if (data.study case final study?) SignalStudyView(study),
        if (data.months case final months?) MonthStatsView(months),
        if (hasFacts) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.assistantSources,
            style: AppTextStyles.label.copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        for (final s in data.symbols)
          _FactRow(
            title: s.symbol,
            value: MarketFormat.price(s.close, withUnit: true),
            changePct: s.changePct,
            onTap: () => context.push('/stocks/${s.symbol}'),
            details: [
              l10n.assistantSession(MarketFormat.isoDate(s.priceDate)),
              if (s.pe != null) 'P/E ${MarketFormat.decimal(s.pe, 1)}',
              if (s.pb != null) 'P/B ${MarketFormat.decimal(s.pb)}',
              if (s.roePct != null)
                'ROE ${MarketFormat.decimal(s.roePct, 1)} %',
              if (s.rsi != null) 'RSI ${MarketFormat.decimal(s.rsi, 1)}',
              if (s.rank != null)
                '${l10n.assistantRank} ${s.rank}/${s.rankTotal}',
            ].join(' · '),
          ),
        if (market != null)
          _FactRow(
            title: 'VNINDEX',
            value: MarketFormat.indexValue(market.vnindex),
            changePct: market.changePct,
            details: [
              l10n.assistantSession(MarketFormat.isoDate(market.tradingDate)),
              l10n.assistantBreadth(
                market.advancing,
                market.declining,
                market.unchanged,
              ),
            ].join(' · '),
          ),
        if (portfolio != null)
          _FactRow(
            title: l10n.portfolioTitle,
            value: MarketFormat.price(portfolio.marketValue, withUnit: true),
            onTap: () => context.push(AppRouter.portfolio),
            details:
                '${l10n.portfolioPnl}: ${MarketFormat.signedInt(portfolio.pnl)} đ',
          ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.title,
    required this.value,
    required this.details,
    this.changePct,
    this.onTap,
  });

  final String title;
  final String value;
  final String details;
  final double? changePct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final change = changePct;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    color: onTap == null ? palette.textPrimary : palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                if (change != null)
                  Text(
                    MarketFormat.signedPct(change),
                    style: AppTextStyles.label.copyWith(
                      color: MarketFormat.colorFor(
                        context.market,
                        MarketFormat.resolveDirection(changePct: change),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              details,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
