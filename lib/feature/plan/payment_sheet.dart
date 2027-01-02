import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Mã QR và thông tin chuyển khoản của một đơn. Tự đổi sang báo thành công khi
/// tiền về.
Future<void> showPaymentSheet(
  BuildContext context, {
  required PlanCubit cubit,
  required String orderId,
}) => showNeuBottomSheet<void>(
  context: context,
  title: context.l10n.payTitle,
  builder: (_) => PaymentView(cubit: cubit, orderId: orderId),
);

class PaymentView extends StatefulWidget {
  const PaymentView({super.key, required this.cubit, required this.orderId});

  final PlanCubit cubit;
  final String orderId;

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  static const _interval = Duration(seconds: 4);

  /// Tạo đơn xong chừng này mới cho báo đã chuyển, để tiền kịp về.
  static const _checkDelay = Duration(minutes: 3);

  Timer? _timer;
  Timer? _countdown;
  DateTime? _checkFrom;
  PlanOrder? _order;
  String? _errorKey;
  String? _copied;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdown?.cancel();
    super.dispose();
  }

  Future<void> _load({bool check = false}) async {
    _timer?.cancel();
    PlanOrder? order;
    String? error;
    try {
      order = check
          ? await widget.cubit.checkPayment(widget.orderId)
          : await widget.cubit.order(widget.orderId);
    } on ApiException catch (e) {
      error = e.l10nKey;
    }
    if (!mounted) return;
    setState(() {
      _order = order ?? _order;
      // Đang hiện mã QR mà rớt mạng thì giữ nguyên, lần hỏi sau sẽ thử lại.
      _errorKey = _order == null ? error : null;
    });
    if (_order == null) return;
    if (_order!.subscription.status == 'PENDING') {
      _timer = Timer(_interval, _load);
      _startCountdown(_order!.subscription.requestedAt);
    } else {
      _countdown?.cancel();
      unawaited(widget.cubit.refresh(withUsage: true));
    }
  }

  /// Tính từ lúc tạo đơn nên đóng mở lại màn này không phải chờ lại từ đầu.
  void _startCountdown(DateTime? requestedAt) {
    if (_checkFrom != null) return;
    final now = DateTime.now();
    final latest = now.add(_checkDelay);
    final from = requestedAt?.add(_checkDelay) ?? latest;
    // Đồng hồ máy chạy chậm cũng không phải chờ quá thời gian quy định.
    setState(() => _checkFrom = from.isAfter(latest) ? latest : from);
    if (_checkWait == 0) return;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (_checkWait == 0) timer.cancel();
    });
  }

  /// Số giây còn phải chờ, tính theo giờ thật vì app ngủ khi khách sang app ngân hàng.
  int get _checkWait {
    final left = _checkFrom?.difference(DateTime.now()) ?? _checkDelay;
    return left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    await _load(check: true);
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) setState(() => _copied = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final order = _order;
    if (order == null) {
      return _errorKey == null
          ? const NeuSkeleton(height: 320)
          : NeuErrorView(
              message: l10n.apiErrorText(_errorKey!),
              onRetry: () {
                setState(() => _errorKey = null);
                _load();
              },
            );
    }
    final item = order.subscription;
    if (item.status == 'ACTIVE') {
      return _Notice(
        icon: CupertinoIcons.checkmark_circle_fill,
        color: context.palette.statusSuccess,
        text: l10n.payDone(
          item.planName,
          MarketFormat.date(item.endsAt?.toLocal()),
        ),
      );
    }
    if (item.status != 'PENDING') {
      return _Notice(
        icon: CupertinoIcons.xmark_circle_fill,
        color: context.palette.danger,
        text: l10n.payClosed,
      );
    }
    final transfer = order.transfer;
    if (transfer == null) {
      return _Notice(
        icon: CupertinoIcons.clock,
        color: context.palette.statusWarning,
        text: l10n.planRequested,
      );
    }
    return _transfer(item, transfer);
  }

  Widget _transfer(PlanSubscription item, PlanTransfer transfer) {
    final l10n = context.l10n;
    final palette = context.palette;
    final muted = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final wait = _checkWait;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${item.planName} · ${PlanVariant.label(l10n, item.durationDays)}',
          textAlign: TextAlign.center,
          style: muted,
        ),
        if (item.paid > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.payShort(planPrice(item.paid), planPrice(transfer.amount)),
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(color: palette.statusWarning),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Container(
            width: 232,
            height: 232,
            padding: const EdgeInsets.all(AppSpacing.md),
            // Mã QR luôn đen trên trắng thì máy nào cũng quét được.
            decoration: const BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
            ),
            child: Image.network(
              transfer.qrUrl,
              key: ValueKey(transfer.qrUrl),
              semanticLabel: l10n.payTitle,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const Center(child: CupertinoActivityIndicator()),
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  l10n.payQrFailed,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(
                    color: CupertinoColors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.payHint, textAlign: TextAlign.center, style: muted),
        const SizedBox(height: AppSpacing.md),
        _row(l10n.payBank, transfer.bankCode),
        _row(
          l10n.payAccount,
          transfer.accountNumber,
          copy: transfer.accountNumber,
        ),
        if (transfer.accountName.isNotEmpty)
          _row(l10n.payHolder, transfer.accountName),
        _row(
          l10n.payAmount,
          planPrice(transfer.amount),
          copy: '${transfer.amount}',
        ),
        _row(l10n.payContent, transfer.content, copy: transfer.content),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CupertinoActivityIndicator(radius: 8),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                item.reportedAt == null ? l10n.payWaiting : l10n.payReported,
                style: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        NeuPressable(
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: _checking || wait > 0 ? null : _check,
          child: _checking
              ? const CupertinoActivityIndicator(radius: 9)
              : Text(
                  item.reportedAt == null ? l10n.payCheck : l10n.payCheckAgain,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.accent,
                    fontSize: 15,
                  ),
                ),
        ),
        if (wait > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.payCheckIn('${wait ~/ 60}:${'${wait % 60}'.padLeft(2, '0')}'),
            textAlign: TextAlign.center,
            style: muted.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(String label, String value, {String? copy}) {
    final palette = context.palette;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelNumber.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: copy == null
                ? null
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _copy(copy),
                    child: Icon(
                      _copied == copy
                          ? CupertinoIcons.checkmark_alt
                          : CupertinoIcons.doc_on_doc,
                      size: 18,
                      color: palette.accent,
                      semanticLabel: context.l10n.payCopy(label),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Column(
      children: [
        Icon(icon, size: 56, color: color),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      ],
    ),
  );
}
