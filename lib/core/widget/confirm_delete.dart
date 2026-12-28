import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Hỏi lại trước khi xóa. Trả về true khi người dùng đồng ý.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  String? message,
  String? action,
}) async {
  final l10n = context.l10n;
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.commonCancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(action ?? l10n.commonDelete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
