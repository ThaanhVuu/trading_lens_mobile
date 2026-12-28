import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_picker_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ngôi sao ở trang cổ phiếu: tô đặc khi mã đã nằm trong một danh sách theo dõi.
class WatchStarButton extends StatefulWidget {
  const WatchStarButton({super.key, required this.code});

  final String code;

  @override
  State<WatchStarButton> createState() => _WatchStarButtonState();
}

class _WatchStarButtonState extends State<WatchStarButton> {
  bool _watched = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!context.read<AuthSessionCubit>().state.isAuthenticated) {
      if (mounted) setState(() => _watched = false);
      return;
    }
    try {
      final lists = await getIt<WatchlistAlertRepository>().listWatchlists();
      if (!mounted) return;
      setState(() => _watched = lists.any((w) => w.contains(widget.code)));
    } on ApiException {
      // Giữ trạng thái đang có.
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AuthSessionCubit, AuthSessionState>(
        listenWhen: (prev, curr) => prev.user?.id != curr.user?.id,
        listener: (_, _) => _load(),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          onPressed: () async {
            await showAddToWatchlistSheet(context, widget.code);
            await _load();
          },
          child: Icon(
            _watched ? CupertinoIcons.star_fill : CupertinoIcons.star,
            size: 20,
            color: context.palette.accent,
            semanticLabel: _watched
                ? context.l10n.watchStarOn
                : context.l10n.stockDetailWatch,
          ),
        ),
      );
}
