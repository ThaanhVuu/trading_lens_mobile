import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/liquid_tab_bar.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class AdminShellScreen extends StatelessWidget {
  const AdminShellScreen({super.key, required this.navigationShell});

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
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AppScaffold(
      child: Stack(
        children: [
          navigationShell,
          Positioned(
            left: AppSpacing.screenH,
            right: AppSpacing.screenH,
            bottom: bottomInset + AppSpacing.sm,
            child: LiquidTabBar(
              currentIndex: navigationShell.currentIndex,
              // Mục cuối không phải tab: thoát về app nhà đầu tư.
              onTap: (i) => i == 3 ? context.go('/home') : _onTap(i),
              items: [
                LiquidTabItem(
                  icon: CupertinoIcons.square_grid_2x2,
                  label: l10n.tabAdminDashboard,
                ),
                LiquidTabItem(
                  icon: CupertinoIcons.arrow_2_circlepath,
                  label: l10n.tabAdminSync,
                ),
                LiquidTabItem(
                  icon: CupertinoIcons.shield,
                  label: l10n.tabAdminIam,
                ),
                const LiquidTabItem(
                  icon: CupertinoIcons.arrow_uturn_left,
                  label: 'Investor App',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
