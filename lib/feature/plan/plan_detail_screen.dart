import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/plan/payment_sheet.dart';
import 'package:byte_trading_mobile/feature/plan/plan_card.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Một gói và các thời hạn đang bán: chọn thời hạn rồi đăng ký.
class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({
    super.key,
    required this.cubit,
    required this.planId,
  });

  final PlanCubit cubit;
  final String planId;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  int? _days;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Mở thẳng bằng đường dẫn thì danh sách gói chưa có.
    if (widget.cubit.state.plans.isEmpty) widget.cubit.refresh(withUsage: true);
  }

  /// Trả về false khi lỗi, đã báo cho người dùng.
  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    String? error;
    try {
      await action();
    } on ApiException catch (e) {
      error = e.l10nKey;
    }
    if (!mounted) return false;
    setState(() => _busy = false);
    if (error == null) return true;
    await showApiErrorDialog(
      context,
      title: context.l10n.plansTitle,
      errorKey: error,
    );
    return false;
  }

  Future<void> _subscribe(Plan plan, int days) async {
    String? id;
    final ok = await _run(
      () async => id = await widget.cubit.request(plan.id, days),
    );
    if (!ok || !mounted) return;
    await showPaymentSheet(context, cubit: widget.cubit, orderId: id!);
    // Đơn đang chờ nằm ở màn các gói.
    if (mounted) context.pop();
  }

  Future<void> _try(Plan plan) async {
    if (!await _run(() => widget.cubit.startTrial(plan.id)) || !mounted) return;
    await showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => NeuAlertDialog(
        icon: CupertinoIcons.checkmark_alt,
        iconColor: ctx.palette.statusSuccess,
        title: plan.name,
        message: ctx.l10n.planTrialStarted(plan.trialDays!),
        buttonText: ctx.l10n.commonOk,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<PlanCubit, PlanState>(
    bloc: widget.cubit,
    builder: (context, state) {
      final plan = state.plans.where((p) => p.id == widget.planId).firstOrNull;
      return AppScaffold(
        backgroundColor: context.palette.background,
        navigationBar: AppNavigationBar(
          middle: Text(plan?.name ?? context.l10n.plansTitle),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenH),
            children: plan != null
                ? _content(state, plan)
                : [
                    if (state.plans.isNotEmpty)
                      NeuEmptyView(
                        icon: CupertinoIcons.tray,
                        message: context.l10n.planNotSold,
                      )
                    else if (state.errorKey case final error?)
                      ApiErrorView(
                        errorKey: error,
                        onRetry: () => widget.cubit.refresh(withUsage: true),
                      )
                    else
                      const NeuSkeleton(height: 320),
                  ],
          ),
        ),
      );
    },
  );

  List<Widget> _content(PlanState state, Plan plan) {
    final l10n = context.l10n;
    final palette = context.palette;
    final mine = state.mine;
    final unlimited = mine?.unlimited ?? false;
    final using = mine != null && !unlimited && mine.plan.id == plan.id;
    final terms = plan.terms;
    final selected = terms
        .where((v) => v.durationDays == _days)
        .followedBy(terms)
        .firstOrNull;
    final signedIn = context.watch<AuthSessionCubit>().state.isAuthenticated;
    final pending = mine?.pending;
    final sells =
        !plan.isDefault && selected != null && !unlimited && pending == null;
    // Khách chưa đăng nhập vẫn thấy nút dùng thử, bấm vào thì đi đăng nhập.
    final trial =
        plan.trialDays != null &&
        !plan.isDefault &&
        (mine == null || mine.trialAvailable && !unlimited);

    VoidCallback? guard(VoidCallback action) => _busy
        ? null
        : signedIn
        ? action
        : () => context.push(AppRouter.login);
    final note = AppTextStyles.caption.copyWith(color: palette.textSecondary);

    return [
      PlanCard(
        plan: plan,
        badge: using ? l10n.planInUse : null,
        showLimits: true,
      ),
      if (!plan.isDefault && terms.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        Text(
          l10n.planChooseTerm,
          style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final term in terms) ...[
          _TermTile(
            term: term,
            saving: plan.saving(term),
            selected: term == selected,
            onTap: () => setState(() => _days = term.durationDays),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
      const SizedBox(height: AppSpacing.md),
      if (pending != null && !plan.isDefault)
        Text(
          l10n.planPending(
            pending.planName,
            PlanVariant.label(l10n, pending.durationDays),
          ),
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: palette.statusWarning),
        ),
      if (sells)
        PlanAction(
          label:
              '${using && !mine.trial ? l10n.planRenew : l10n.planSubscribe}'
              ' · ${planPrice(selected.price)}',
          onPressed: guard(() => _subscribe(plan, selected.durationDays)),
        ),
      if (trial) ...[
        const SizedBox(height: AppSpacing.sm),
        PlanAction(
          label: l10n.planTryDays(plan.trialDays!),
          primary: false,
          onPressed: guard(() => _try(plan)),
        ),
      ],
      if (sells) ...[
        const SizedBox(height: AppSpacing.md),
        Text(l10n.planPaymentNote, style: note),
      ],
    ];
  }
}

class _TermTile extends StatelessWidget {
  const _TermTile({
    required this.term,
    required this.saving,
    required this.selected,
    required this.onTap,
  });

  final PlanVariant term;

  /// Phần trăm rẻ hơn mỗi ngày so với thời hạn ngắn nhất; 0 là không rẻ hơn.
  final int saving;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Semantics(
      selected: selected,
      child: NeuPressable(
        card: true,
        padding: const EdgeInsets.all(AppSpacing.md),
        onPressed: onTap,
        child: Row(
          children: [
            Icon(
              selected
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.circle,
              color: selected ? palette.accent : palette.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PlanVariant.label(l10n, term.durationDays),
                    style: AppTextStyles.headline.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  if (saving > 0)
                    Text(
                      l10n.planSaving(saving),
                      style: AppTextStyles.caption.copyWith(
                        color: palette.statusSuccess,
                        fontWeight: FontWeight.w700,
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
                  planPrice(term.price),
                  style: AppTextStyles.bodyNumber.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.planPerDay(planPrice(term.perDay)),
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút ngang dùng ở các màn gói.
class PlanAction extends StatelessWidget {
  const PlanAction({
    super.key,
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
