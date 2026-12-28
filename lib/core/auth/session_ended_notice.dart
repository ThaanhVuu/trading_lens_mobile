import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Máy này bị đăng xuất từ nơi khác thì về trang chủ và nói rõ chuyện gì xảy ra,
/// dù người dùng đang ở màn nào.
class SessionEndedNotice extends StatefulWidget {
  const SessionEndedNotice({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  State<SessionEndedNotice> createState() => _SessionEndedNoticeState();
}

class _SessionEndedNoticeState extends State<SessionEndedNotice> {
  @override
  void initState() {
    super.initState();
    // Bị đăng xuất lúc app đang tắt: biết được trước cả khi có giao diện.
    if (context.read<AuthSessionCubit>().state.endedByServer) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  Future<void> _show() async {
    widget.router.go(AppRouter.home);
    // Hộp thoại gắn với trang đang hiện: mở trước khi về tới trang chủ thì nó
    // biến mất cùng trang cũ.
    await Future<void>.delayed(Duration.zero);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final navigator = widget.router.routerDelegate.navigatorKey.currentContext;
    if (navigator == null || !navigator.mounted) return;
    final l10n = AppLocalizations.of(navigator);
    await showCupertinoDialog<void>(
      context: navigator,
      builder: (ctx) => NeuAlertDialog(
        title: l10n.sessionEndedTitle,
        message: l10n.sessionEndedMessage,
        buttonText: l10n.commonOk,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AuthSessionCubit, AuthSessionState>(
        listenWhen: (before, now) => !before.endedByServer && now.endedByServer,
        listener: (_, _) => _show(),
        child: widget.child,
      );
}
