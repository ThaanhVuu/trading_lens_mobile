import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Lỗi do gói không cho, khác với lỗi thật: cách xử lý là nâng gói chứ không phải
/// thử lại.
bool isPlanError(String errorKey) => errorKey.startsWith('market_plan_');

/// Khung báo lỗi của một màn; bị gói chặn thì mời xem các gói.
class ApiErrorView extends StatelessWidget {
  const ApiErrorView({
    super.key,
    required this.errorKey,
    this.onRetry,
    this.retryLabel,
  });

  final String errorKey;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final message = context.l10n.apiErrorText(errorKey);
    if (!isPlanError(errorKey)) {
      return NeuErrorView(
        message: message,
        onRetry: onRetry,
        retryLabel: retryLabel,
      );
    }
    return NeuEmptyView(
      icon: CupertinoIcons.lock,
      message: message,
      actionLabel: context.l10n.planSeeAll,
      onAction: () => context.push(AppRouter.plans),
    );
  }
}

/// Hộp thoại báo lỗi; bị gói chặn thì có thêm nút xem các gói.
Future<void> showApiErrorDialog(
  BuildContext context, {
  required String title,
  required String errorKey,
}) async {
  final l10n = context.l10n;
  final plan = isPlanError(errorKey);
  final seePlans = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => NeuAlertDialog(
      title: plan ? l10n.planLimitTitle : title,
      message: l10n.apiErrorText(errorKey),
      icon: plan ? CupertinoIcons.lock : CupertinoIcons.exclamationmark_circle,
      iconColor: plan ? ctx.palette.accent : null,
      buttonText: plan ? l10n.planSeeAll : l10n.commonOk,
      onPressed: () => Navigator.of(ctx).pop(plan),
      secondaryText: plan ? l10n.commonClose : null,
      onSecondary: () => Navigator.of(ctx).pop(false),
    ),
  );
  if ((seePlans ?? false) && context.mounted) context.push(AppRouter.plans);
}
