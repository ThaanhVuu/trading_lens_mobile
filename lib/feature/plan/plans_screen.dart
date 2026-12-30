import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/plan/payment_sheet.dart';
import 'package:byte_trading_mobile/feature/plan/plan_card.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Gói đang dùng và các gói đang bán.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key, required this.cubit});

  final PlanCubit cubit;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  int? _days;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.cubit.refresh(withUsage: true);
  }

  /// [done] null thì không báo gì thêm khi xong.
  Future<void> _run(Future<void> Function() action, [String? done]) async {
    setState(() => _busy = true);
    String? error;
    try {
      await action();
    } on ApiException catch (e) {
      error = e.l10nKey;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      await showApiErrorDialog(
        context,
        title: context.l10n.plansTitle,
        errorKey: error,
      );
      return;
    }
    if (done == null) return;
    await showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => NeuAlertDialog(
        icon: CupertinoIcons.checkmark_alt,
        iconColor: ctx.palette.statusSuccess,
        title: ctx.l10n.plansTitle,
        message: done,
        buttonText: ctx.l10n.commonOk,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  void _pay(String orderId) =>
      showPaymentSheet(context, cubit: widget.cubit, orderId: orderId);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(middle: Text(l10n.plansTitle)),
      child: SafeArea(
        child: BlocBuilder<PlanCubit, PlanState>(
          bloc: widget.cubit,
          builder: (context, state) {
            final durations = {
              for (final p in state.plans)
                for (final v in p.variants)
                  if (v.active) v.durationDays,
            }.toList()..sort();
            final days = durations.contains(_days)
                ? _days!
                : durations.firstOrNull ?? 30;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.screenH),
              children: [
                if (state.plans.isEmpty)
                  state.errorKey == null
                      ? const NeuSkeleton(height: 320)
                      : ApiErrorView(
                          errorKey: state.errorKey!,
                          onRetry: () => widget.cubit.refresh(withUsage: true),
                        ),
                if (state.mine case final mine?) ...[
                  _MyPlanCard(
                    mine: mine,
                    usage: state.usage,
                    onPay: _busy ? null : _pay,
                    onCancel: _busy
                        ? null
                        : (id) => _run(
                            () => widget.cubit.cancelRequest(id),
                            l10n.planCancelled,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (durations.length > 1) ...[
                  NeuSegmentedGroove<int>(
                    items: durations,
                    selected: days,
                    onChanged: (v) => setState(() => _days = v),
                    labelBuilder: (d) => PlanVariant.label(l10n, d),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                for (final plan in state.plans) ...[
                  _planCard(state, plan, days),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (state.plans.isNotEmpty)
                  Text(
                    l10n.planPaymentNote,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _planCard(PlanState state, Plan plan, int days) {
    final l10n = context.l10n;
    final mine = state.mine;
    final using = mine != null && !mine.unlimited && mine.plan.id == plan.id;
    final signedIn = context.watch<AuthSessionCubit>().state.isAuthenticated;

    VoidCallback? guard(VoidCallback action) => _busy
        ? null
        : signedIn
        ? action
        : () => context.push(AppRouter.login);

    final sells =
        !plan.isDefault &&
        plan.variant(days) != null &&
        !(mine?.unlimited ?? false) &&
        mine?.pending == null;
    // Khách chưa đăng nhập vẫn thấy nút dùng thử, bấm vào thì đi đăng nhập.
    final trial =
        plan.trialDays != null &&
        !plan.isDefault &&
        (mine == null || mine.trialAvailable && !mine.unlimited);

    return PlanCard(
      plan: plan,
      durationDays: days,
      badge: using ? l10n.planInUse : null,
      actions: [
        if (trial)
          _Action(
            label: l10n.planTryDays(plan.trialDays!),
            onPressed: guard(
              () => _run(
                () => widget.cubit.startTrial(plan.id),
                l10n.planTrialStarted(plan.trialDays!),
              ),
            ),
          ),
        if (trial && sells) const SizedBox(height: AppSpacing.sm),
        if (sells)
          _Action(
            label: using && !mine.trial ? l10n.planRenew : l10n.planSubscribe,
            primary: !trial,
            onPressed: guard(
              () => _run(() async {
                final id = await widget.cubit.request(plan.id, days);
                if (mounted) _pay(id);
              }),
            ),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.onPressed,
    this.primary = true,
  });

  final String label;
  final bool primary;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => NeuPressable(
    height: AppSizes.buttonHeight,
    radius: AppRadius.pill,
    fill: primary ? context.palette.accent : null,
    onPressed: onPressed,
    child: Text(
      label,
      style: AppTextStyles.headline.copyWith(
        color: primary ? context.palette.onAccent : context.palette.accent,
        fontSize: 15,
      ),
    ),
  );
}

class _MyPlanCard extends StatelessWidget {
  const _MyPlanCard({
    required this.mine,
    required this.usage,
    required this.onPay,
    required this.onCancel,
  });

  final MyPlan mine;
  final PlanUsage? usage;
  final void Function(String id)? onPay;
  final void Function(String id)? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final muted = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final limits = mine.plan.limits;
    final used = usage;
    final pending = mine.pending;
    return NeuSectionCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.planYours, style: muted),
          const SizedBox(height: AppSpacing.xs),
          Text(
            mine.unlimited ? l10n.planStaff : mine.plan.name,
            style: AppTextStyles.title.copyWith(color: palette.textPrimary),
          ),
          if (!mine.unlimited) ...[
            if (mine.endsAt case final ends?)
              Text(
                mine.trial
                    ? l10n.planTrialUntil(MarketFormat.date(ends.toLocal()))
                    : l10n.planUntil(MarketFormat.date(ends.toLocal())),
                style: muted,
              ),
            if (used != null) ...[
              const SizedBox(height: AppSpacing.md),
              _UsageRow(
                l10n.planLimitWatchlist,
                used.watchlistSymbols,
                limits.watchlistSymbols,
              ),
              _UsageRow(l10n.planLimitAlerts, used.alerts, limits.alerts),
              _UsageRow(
                l10n.planLimitAssistant,
                used.assistantToday,
                limits.assistantPerDay,
              ),
            ],
          ],
          if (pending != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  CupertinoIcons.clock,
                  size: 16,
                  color: palette.statusWarning,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.planPending(
                      pending.planName,
                      PlanVariant.label(l10n, pending.durationDays),
                    ),
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  onPressed: onCancel == null
                      ? null
                      : () => onCancel!(pending.id),
                  child: Text(
                    l10n.devicesCancel,
                    style: AppTextStyles.label.copyWith(color: palette.danger),
                  ),
                ),
              ],
            ),
            if (pending.price > pending.paid) ...[
              const SizedBox(height: AppSpacing.sm),
              _Action(
                label: l10n.payOpen(planPrice(pending.price - pending.paid)),
                onPressed: onPay == null ? null : () => onPay!(pending.id),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _UsageRow extends StatelessWidget {
  const _UsageRow(this.label, this.used, this.limit);

  final String label;
  final int used;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final max = limit;
    final full = max != null && used >= max;
    final color = full ? palette.statusWarning : palette.accent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Text(
                max == null ? '$used' : '$used/$max',
                style: AppTextStyles.labelNumber.copyWith(
                  color: full ? color : palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (max != null) ...[
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: Container(
                height: 6,
                alignment: Alignment.centerLeft,
                color: palette.outline,
                child: FractionallySizedBox(
                  widthFactor: max == 0 ? 1 : (used / max).clamp(0, 1),
                  child: Container(color: color),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
