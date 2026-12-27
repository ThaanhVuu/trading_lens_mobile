import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/liquid_tab_bar.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class InvestorShellScreen extends StatelessWidget {
  const InvestorShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = navigationShell.currentIndex;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final username = context.select(
      (AuthSessionCubit c) => c.state.user?.username,
    );
    final initial = username == null || username.isEmpty
        ? null
        : username.characters.first.toUpperCase();

    return AppScaffold(
      child: Stack(
        children: [
          navigationShell,
          // Bàn phím mở thì ẩn thanh tab, không thì nó đè lên kết quả tìm.
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Positioned(
              left: AppSpacing.screenH,
              right: AppSpacing.screenH,
              bottom: bottomInset + AppSpacing.sm,
              child: LiquidTabBar(
                currentIndex: currentIndex,
                onTap: _onTap,
                items: [
                  LiquidTabItem(
                    icon: CupertinoIcons.house,
                    activeIcon: CupertinoIcons.house_fill,
                    label: l10n.tabHome,
                  ),
                  LiquidTabItem(
                    icon: CupertinoIcons.chart_bar,
                    activeIcon: CupertinoIcons.chart_bar_fill,
                    label: l10n.tabMarket,
                  ),
                  LiquidTabItem(
                    icon: CupertinoIcons.doc_text,
                    activeIcon: CupertinoIcons.doc_text_fill,
                    label: l10n.overviewNews,
                  ),
                  LiquidTabItem(
                    icon: CupertinoIcons.star,
                    activeIcon: CupertinoIcons.star_fill,
                    label: l10n.tabWatchlist,
                  ),
                  LiquidTabItem(
                    icon: CupertinoIcons.person_crop_circle,
                    activeIcon: CupertinoIcons.person_crop_circle_fill,
                    label: l10n.profileTitle,
                    avatarText: initial,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
