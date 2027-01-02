import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/admin/plans/plan_editor_screen.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

enum _Tab { plans, subscriptions }

/// Quản lý gói đang bán và duyệt đăng ký. Mỗi thẻ hiện theo quyền tương ứng.
class AdminPlansScreen extends StatefulWidget {
  const AdminPlansScreen({
    super.key,
    required this.repository,
    required this.permissions,
  });

  final PlanRepository repository;
  final Set<String> permissions;

  @override
  State<AdminPlansScreen> createState() => _AdminPlansScreenState();
}

class _AdminPlansScreenState extends State<AdminPlansScreen> {
  late final _seesPlans = _can('CATALOG_READ') || _can('CATALOG_CREATE');
  late final _seesSubscriptions =
      _can('SUBSCRIPTION_READ') ||
      _can('SUBSCRIPTION_GRANT') ||
      _can('PAYMENT_READ');
  late _Tab _tab = _seesSubscriptions ? _Tab.subscriptions : _Tab.plans;
  List<Plan>? _plans;
  List<PlanSubscription>? _subscriptions;
  List<PlanPayment> _payments = const [];
  String? _errorKey;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _can(String action) => widget.permissions.contains('PLAN_$action');

  Future<void> _load() async {
    try {
      final plans = _can('CATALOG_READ')
          ? await widget.repository.all()
          : await widget.repository.onSale();
      final subscriptions = _can('SUBSCRIPTION_READ')
          ? await widget.repository.subscriptions()
          : <PlanSubscription>[];
      final payments = _can('PAYMENT_READ')
          ? await widget.repository.paymentsToHandle()
          : <PlanPayment>[];
      if (!mounted) return;
      setState(() {
        _plans = plans;
        _subscriptions = subscriptions;
        _payments = payments;
        _errorKey = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  Future<void> _edit(Plan? plan) async {
    final changed = await Navigator.of(context, rootNavigator: true).push<bool>(
      CupertinoPageRoute(
        builder: (_) => PlanEditorScreen(
          plan: plan,
          repository: widget.repository,
          canSave: _can(plan == null ? 'CATALOG_CREATE' : 'CATALOG_UPDATE'),
          canDelete: _can('CATALOG_DELETE'),
          canDesign: _can('CATALOG_DESIGN'),
        ),
      ),
    );
    if (changed != true) return;
    PlanCubit.instance?.refresh();
    if (mounted) await _load();
  }

  Future<void> _decide(PlanSubscription item, String action) async {
    final (question, confirm) = switch (action) {
      'approve' => (
        'Duyệt gói ${item.planName} cho ${item.username}? Gói chạy ngay.',
        'Duyệt',
      ),
      'reject' => ('Từ chối yêu cầu của ${item.username}?', 'Từ chối'),
      _ => (
        'Kết thúc gói ${item.planName} của ${item.username} ngay bây giờ? '
            'Những ngày còn lại sẽ mất.',
        'Kết thúc',
      ),
    };
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text('$question\n${item.username} sẽ nhận được email.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.devicesCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: action != 'approve',
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _send(() => widget.repository.decide(item.id, action));
  }

  Future<void> _assign(PlanPayment payment) async {
    final orders = [
      for (final s in _subscriptions ?? const <PlanSubscription>[])
        if (s.status == 'PENDING') s,
    ];
    final order = await showCupertinoModalPopup<PlanSubscription>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('Gán ${planPrice(payment.amount)} cho đơn nào?'),
        message: Text(
          orders.isEmpty
              ? 'Không có đơn nào đang chờ.'
              : 'Đủ tiền thì gói chạy ngay và khách nhận được email.',
        ),
        actions: [
          for (final s in orders)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(s),
              child: Text(
                '${s.username} · ${s.planName} · '
                'cần ${planPrice(s.price - s.paid)}',
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(ctx.l10n.devicesCancel),
        ),
      ),
    );
    if (order == null || !mounted) return;
    await _send(
      () => widget.repository.assignPayment(payment.transactionId, order.id),
    );
  }

  Future<void> _handled(PlanPayment payment) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text(
          'Đánh dấu đã xử lý ${planPrice(payment.surplus)}? App không tự '
          'chuyển tiền, nếu cần hoàn thì hãy chuyển khoản trước.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.devicesCancel),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Đã xử lý'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _send(() => widget.repository.handlePayment(payment.transactionId));
  }

  Future<void> _send(Future<void> Function() action) async {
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
    }
    if (mounted) await _load();
  }

  Future<void> _grant() async {
    final plans = [
      for (final p in _plans ?? const <Plan>[])
        if (!p.isDefault && p.active) p,
    ];
    if (plans.isEmpty) return;
    final done = await showNeuBottomSheet<bool>(
      context: context,
      title: 'Tặng gói',
      builder: (_) => _GrantForm(plans: plans, repository: widget.repository),
    );
    if (done == true && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final plans = _plans;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        middle: Text(context.l10n.plansTitle),
        trailing:
            plans == null ||
                !_can(
                  _tab == _Tab.plans ? 'CATALOG_CREATE' : 'SUBSCRIPTION_GRANT',
                )
            ? null
            : NavIconButton(
                size: 24,
                onPressed: _tab == _Tab.plans ? () => _edit(null) : _grant,
                icon: _tab == _Tab.plans
                    ? CupertinoIcons.add
                    : CupertinoIcons.gift,
                label: _tab == _Tab.plans ? 'Thêm gói' : 'Tặng gói',
              ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            if (_seesPlans && _seesSubscriptions) ...[
              NeuSegmentedGroove<_Tab>(
                items: const [_Tab.subscriptions, _Tab.plans],
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                labelBuilder: (tab) =>
                    tab == _Tab.plans ? 'Các gói' : 'Đăng ký',
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (_errorKey != null)
              ApiErrorView(errorKey: _errorKey!, onRetry: _load)
            else if (plans == null)
              const NeuSkeleton(height: 320)
            else if (_tab == _Tab.plans)
              for (final plan in plans) ...[
                _PlanRow(plan: plan, onTap: () => _edit(plan)),
                const SizedBox(height: AppSpacing.md),
              ]
            else
              ..._subscriptionSections(),
          ],
        ),
      ),
    );
  }

  List<Widget> _subscriptionSections() {
    final items = _subscriptions ?? const <PlanSubscription>[];
    if (items.isEmpty && _payments.isEmpty) {
      return const [
        NeuEmptyView(
          icon: CupertinoIcons.tray,
          message: 'Chưa có ai đăng ký gói.',
        ),
      ];
    }
    final pending = items.where((s) => s.status == 'PENDING').toList();
    final running = items.where((s) => s.status != 'PENDING').toList();
    final heading = AppTextStyles.label.copyWith(
      color: context.palette.textSecondary,
    );
    return [
      if (_payments.isNotEmpty) ...[
        Text('Tiền cần xử lý (${_payments.length})', style: heading),
        const SizedBox(height: AppSpacing.sm),
        for (final payment in _payments) ...[
          _PaymentCard(
            payment: payment,
            busy: _busy,
            onAssign: _can('PAYMENT_ASSIGN') && _can('SUBSCRIPTION_READ')
                ? () => _assign(payment)
                : null,
            onHandled: _can('PAYMENT_HANDLE') ? () => _handled(payment) : null,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
      for (final (title, list) in [
        ('Chờ duyệt (${pending.length})', pending),
        ('Đang chạy (${running.length})', running),
      ])
        if (list.isNotEmpty) ...[
          Text(title, style: heading),
          const SizedBox(height: AppSpacing.sm),
          for (final item in list) ...[
            _SubscriptionCard(
              item: item,
              onAction: _busy ? null : _decide,
              canApprove: _can('SUBSCRIPTION_APPROVE'),
              canReject: _can('SUBSCRIPTION_REJECT'),
              canEnd: _can('SUBSCRIPTION_END'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
    ];
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan, required this.onTap});

  final Plan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prices = [
      for (final v in plan.variants)
        if (v.active)
          '${PlanVariant.label(context.l10n, v.durationDays)} ${planPrice(v.price)}',
    ];
    return NeuPressable(
      card: true,
      radius: AppRadius.md,
      padding: const EdgeInsets.all(AppSpacing.md),
      onPressed: onTap,
      child: Row(
        children: [
          Container(
            width: 6,
            height: 40,
            decoration: BoxDecoration(
              color: PlanDesign.color(plan.design.accent) ?? palette.accent,
              borderRadius: AppRadius.pillAll,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      plan.name,
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    if (plan.isDefault)
                      const StatusBadge(
                        label: 'Mặc định',
                        tone: StatusTone.info,
                      ),
                    if (!plan.active)
                      const StatusBadge(
                        label: 'Ngừng bán',
                        tone: StatusTone.neutral,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  plan.isDefault
                      ? 'Dành cho khách và người chưa mua gói'
                      : prices.isEmpty
                      ? 'Chưa đặt giá'
                      : prices.join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: palette.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.item,
    required this.onAction,
    required this.canApprove,
    required this.canReject,
    required this.canEnd,
  });

  final PlanSubscription item;
  final void Function(PlanSubscription item, String action)? onAction;
  final bool canApprove;
  final bool canReject;
  final bool canEnd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final pending = item.status == 'PENDING';
    final muted = AppTextStyles.caption.copyWith(color: palette.textSecondary);
    Widget button(String label, String action, Color color) => _CardButton(
      label: label,
      color: color,
      onPressed: onAction == null ? null : () => onAction!(item, action),
    );
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.username,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              StatusBadge(
                label: switch (item.kind) {
                  'TRIAL' => 'Dùng thử',
                  'GRANT' => 'Được tặng',
                  _ => 'Mua',
                },
                tone: StatusTone.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            [
              item.planName,
              PlanVariant.label(l10n, item.durationDays),
              if (item.kind == 'PURCHASE') planPrice(item.price),
              if (item.paid > 0) 'đã nhận ${planPrice(item.paid)}',
            ].join(' · '),
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
          Text(
            pending
                ? 'Gửi lúc ${MarketFormat.dateTime(item.requestedAt?.toLocal())}'
                : 'Từ ${MarketFormat.date(item.startsAt?.toLocal())} '
                      'đến ${MarketFormat.date(item.endsAt?.toLocal())}',
            style: muted,
          ),
          if (pending && item.reportedAt != null)
            Text(
              'Khách báo đã chuyển tiền lúc '
              '${MarketFormat.dateTime(item.reportedAt!.toLocal())}. '
              'Hãy xem tài khoản ngân hàng.',
              style: muted.copyWith(color: palette.statusWarning),
            ),
          _CardActions([
            if (pending && canReject)
              button('Từ chối', 'reject', palette.danger),
            if (pending && canApprove)
              button('Duyệt', 'approve', palette.accent),
            if (!pending && canEnd)
              button('Kết thúc sớm', 'end', palette.danger),
          ]),
        ],
      ),
    );
  }
}

/// Hàng nút ở cuối thẻ; không có nút nào thì không chiếm chỗ.
class _CardActions extends StatelessWidget {
  const _CardActions(this.buttons);

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => buttons.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Row(spacing: AppSpacing.sm, children: buttons),
        );
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final primary = color == palette.accent;
    return Expanded(
      child: NeuPressable(
        height: 40,
        radius: AppRadius.pill,
        depth: 3,
        fill: primary ? color : null,
        onPressed: onPressed,
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: primary ? palette.onAccent : color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.busy,
    required this.onAssign,
    required this.onHandled,
  });

  final PlanPayment payment;
  final bool busy;

  /// Null là không có quyền, nút không hiện.
  final VoidCallback? onAssign;
  final VoidCallback? onHandled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final muted = AppTextStyles.caption.copyWith(color: palette.textSecondary);
    final owner = '${payment.username} · ${payment.planName}';
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            planPrice(payment.surplus),
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(switch (payment.orderStatus) {
            null => 'Không khớp đơn nào',
            'ACTIVE' => 'Chuyển thừa: $owner',
            _ => 'Đơn đã đóng: $owner',
          }, style: AppTextStyles.body.copyWith(color: palette.textPrimary)),
          Text(
            'Nhận lúc ${MarketFormat.dateTime(payment.receivedAt?.toLocal())}',
            style: muted,
          ),
          if (payment.content.isNotEmpty)
            Text('Nội dung: ${payment.content}', style: muted),
          if (payment.reference.isNotEmpty)
            Text('Mã tham chiếu: ${payment.reference}', style: muted),
          _CardActions([
            if (onHandled != null)
              _CardButton(
                label: 'Đã xử lý',
                color: palette.textPrimary,
                onPressed: busy ? null : onHandled,
              ),
            if (payment.assignable && onAssign != null)
              _CardButton(
                label: 'Gán cho đơn',
                color: palette.accent,
                onPressed: busy ? null : onAssign,
              ),
          ]),
        ],
      ),
    );
  }
}

class _GrantForm extends StatefulWidget {
  const _GrantForm({required this.plans, required this.repository});

  final List<Plan> plans;
  final PlanRepository repository;

  @override
  State<_GrantForm> createState() => _GrantFormState();
}

class _GrantFormState extends State<_GrantForm> {
  late String _planId = widget.plans.first.id;
  String _username = '';
  String _days = '30';
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    final days = int.tryParse(_days.trim());
    if (_username.trim().isEmpty || days == null || days <= 0) {
      setState(() => _error = 'Nhập tên đăng nhập và số ngày.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.grant(_username.trim(), _planId, days);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.code == 'common.not_found'
            ? 'Không có tài khoản này.'
            : context.l10n.apiErrorText(e.l10nKey);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputField(
          placeholder: 'Tên đăng nhập',
          icon: CupertinoIcons.person,
          onChanged: (v) => _username = v,
        ),
        const SizedBox(height: AppSpacing.sm),
        InputField(
          placeholder: 'Số ngày (mặc định 30)',
          icon: CupertinoIcons.calendar,
          keyboardType: TextInputType.number,
          onChanged: (v) => _days = v.trim().isEmpty ? '30' : v,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final p in widget.plans)
              NeuChip(
                label: p.name,
                selected: p.id == _planId,
                onTap: () => setState(() => _planId = p.id),
              ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTextStyles.caption.copyWith(color: palette.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        NeuPressable(
          fill: palette.accent,
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: _busy ? null : _submit,
          child: _busy
              ? CupertinoActivityIndicator(radius: 9, color: palette.onAccent)
              : Text(
                  'Tặng',
                  style: AppTextStyles.headline.copyWith(
                    color: palette.onAccent,
                    fontSize: 15,
                  ),
                ),
        ),
      ],
    );
  }
}
