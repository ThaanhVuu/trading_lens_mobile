import 'package:byte_trading_mobile/feature/admin/plans/admin_plans_screen.dart';
import 'package:byte_trading_mobile/feature/plan/plan_detail_screen.dart';
import 'package:byte_trading_mobile/feature/plan/plans_screen.dart';
import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/handbook/handbook_screen.dart';
import 'package:byte_trading_mobile/feature/stock_detail/simulate_screen.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_accuracy_screen.dart';
import 'package:byte_trading_mobile/feature/crypto/crypto_detail_screen.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/session_events.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_screen.dart';
import 'package:byte_trading_mobile/feature/admin/iam/admin_iam_screen.dart';
import 'package:byte_trading_mobile/feature/admin/sync/admin_sync_screen.dart';
import 'package:byte_trading_mobile/feature/admin/themes/admin_themes_screen.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_route.dart';
import 'package:byte_trading_mobile/feature/market/group_members_screen.dart';
import 'package:byte_trading_mobile/feature/market/index_detail_screen.dart';
import 'package:byte_trading_mobile/feature/market/market_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/feature/market/market_screen.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_repository.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_route.dart';
import 'package:byte_trading_mobile/feature/overview/news_screen.dart';
import 'package:byte_trading_mobile/feature/overview/overview_cubit.dart';
import 'package:byte_trading_mobile/feature/overview/overview_screen.dart';
import 'package:byte_trading_mobile/feature/personal/device_repository.dart';
import 'package:byte_trading_mobile/feature/personal/devices_screen.dart';
import 'package:byte_trading_mobile/feature/personal/profile_screen.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_cubit.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_screen.dart';
import 'package:byte_trading_mobile/feature/shell/admin_shell_screen.dart';
import 'package:byte_trading_mobile/feature/shell/investor_shell_screen.dart';
import 'package:byte_trading_mobile/feature/stock_detail/backtest_screen.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_screen.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_screen.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_cubit.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_screen.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:byte_trading_mobile/feature/digest/digest_screen.dart';
import 'package:byte_trading_mobile/feature/learn/learn_progress.dart';
import 'package:byte_trading_mobile/feature/learn/learn_screen.dart';
import 'package:byte_trading_mobile/feature/learn/lesson.dart';
import 'package:byte_trading_mobile/feature/learn/lesson_screen.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class AppRouter {
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const changePassword = '/change-password';
  static const selectAccount = '/auth/select-account';

  static const news = '/news';

  static const home = '/home';
  static const market = '/market';
  static const watchlist = '/watchlist';
  static const profile = '/profile';
  static const ranking = '/ranking';
  static const devices = '/devices';
  static const portfolio = '/portfolio';
  static const assistant = '/assistant';
  static const handbook = '/handbook';
  static const digest = '/digest';
  static const learn = '/learn';
  static const plans = '/plans';
  static String planDetail(String id) => '/plans/$id';
  static String lesson(String name) => '$learn/$name';
  static String assistantFor(String symbol) => '$assistant?symbol=$symbol';

  static const adminDashboard = '/admin/dashboard';
  static const adminSync = '/admin/sync';
  static const adminIam = '/admin/iam';
  static const adminThemes = '/admin/themes';
  static const adminPlans = '/admin/plans';
}

GoRouter createRouter() {
  final onboardingRepo = getIt<OnboardingRepository>();
  final authSession = getIt<AuthSessionCubit>();

  return GoRouter(
    initialLocation: onboardingRepo.isCompleted
        ? AppRouter.home
        : AppRouter.onboarding,
    redirect: (context, state) {
      final path = state.uri.path;
      if (path.startsWith('/admin')) {
        final user = authSession.state.user;
        if (user == null || !user.canAccessAdmin) {
          return AppRouter.home;
        }
        if (path == '/admin') {
          return AppRouter.adminDashboard;
        }
      }
      return null;
    },
    routes: [
      ...onboardingRoute,
      ...loginRoute,

      // Investor Shell (5 branches: Overview, Market, News, Watchlist/Alerts, Profile)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            InvestorShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.home,
                builder: (context, state) => BlocProvider(
                  create: (_) => getIt<OverviewCubit>()..loadAll(),
                  child: const OverviewScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.market,
                builder: (context, state) => BlocProvider(
                  create: (_) => getIt<MarketCubit>()..loadInitial(),
                  child: const MarketScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.news,
                builder: (context, state) => const NewsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.watchlist,
                builder: (context, state) => BlocProvider(
                  create: (_) {
                    final cubit = getIt<WatchlistAlertCubit>();
                    if (authSession.state.isAuthenticated) {
                      cubit.loadAll();
                    }
                    return cubit;
                  },
                  child: const WatchlistAlertScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Admin Console Shell (permission-gated)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdminShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.adminDashboard,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      getIt<AdminDashboardCubit>()
                        ..loadDashboard(authSession.state.user),
                  child: const AdminDashboardScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.adminSync,
                builder: (context, state) => const AdminSyncScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRouter.adminIam,
                builder: (context, state) => const AdminIamScreen(),
              ),
            ],
          ),
        ],
      ),

      // Detail Push Routes
      GoRoute(
        path: AppRouter.plans,
        builder: (context, state) => PlansScreen(cubit: getIt<PlanCubit>()),
      ),
      GoRoute(
        path: AppRouter.planDetail(':id'),
        builder: (context, state) => PlanDetailScreen(
          cubit: getIt<PlanCubit>(),
          planId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRouter.adminPlans,
        builder: (context, state) => AdminPlansScreen(
          repository: getIt<PlanRepository>(),
          permissions: authSession.state.user?.permissions ?? const {},
        ),
      ),
      GoRoute(
        path: AppRouter.adminThemes,
        builder: (context, state) =>
            AdminThemesScreen(repository: getIt<MarketRepository>()),
      ),
      GoRoute(
        path: AppRouter.ranking,
        builder: (context, state) => BlocProvider(
          create: (_) =>
              getIt<RankingCubit>()
                ..load(signedIn: authSession.state.isAuthenticated),
          child: const RankingScreen(),
        ),
      ),
      GoRoute(
        path: AppRouter.devices,
        builder: (context, state) => DevicesScreen(
          repository: getIt<DeviceRepository>(),
          changes: getIt<SessionEvents>().devicesChanged,
        ),
      ),
      GoRoute(
        path: AppRouter.assistant,
        builder: (context, state) => AssistantScreen(
          repository: getIt<AssistantRepository>(),
          signedIn: authSession.state.isAuthenticated,
          symbol: state.uri.queryParameters['symbol'],
        ),
      ),
      GoRoute(
        path: AppRouter.handbook,
        builder: (context, state) => const HandbookScreen(),
      ),
      GoRoute(
        path: AppRouter.digest,
        builder: (context, state) => DigestScreen(
          repository: getIt<DigestRepository>(),
          signedIn: authSession.state.isAuthenticated,
          onLinkTelegram: () async {
            final url = await getIt<WatchlistAlertRepository>()
                .createTelegramLink();
            await launchUrl(
              Uri.parse(url),
              mode: LaunchMode.externalApplication,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRouter.learn,
        builder: (context, state) =>
            LearnScreen(progress: getIt<LearnProgress>()),
      ),
      GoRoute(
        path: AppRouter.lesson(':name'),
        builder: (context, state) => LessonScreen(
          lesson:
              Lesson.values.asNameMap()[state.pathParameters['name']] ??
              Lesson.values.first,
          progress: getIt<LearnProgress>(),
        ),
      ),
      GoRoute(
        path: AppRouter.portfolio,
        builder: (context, state) => PortfolioScreen(
          repository: getIt<PortfolioRepository>(),
          signedIn: authSession.state.isAuthenticated,
          onHasTrades: () => getIt<LearnProgress>().finishTask(Lesson.practice),
        ),
      ),
      GoRoute(
        path: '/stocks/:code',
        builder: (context, state) {
          final code = state.pathParameters['code'] ?? 'FPT';
          return BlocProvider(
            create: (_) => getIt<StockDetailCubit>(param1: code)
              ..loadInitial(
                DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
              ),
            child: StockDetailScreen(code: code),
          );
        },
      ),
      GoRoute(
        path: '/crypto/:code',
        builder: (context, state) => CryptoDetailScreen(
          code: state.pathParameters['code'] ?? 'BTCUSDT',
          repository: getIt<ForecastRepository>(),
          charts: getIt<StockDetailRepository>(),
          wsHub: getIt<MarketWsHub>(),
        ),
      ),
      GoRoute(
        path: '/forecast-accuracy',
        builder: (context, state) => ForecastAccuracyScreen(
          market: state.uri.queryParameters['market'] ?? 'stock',
          repository: getIt<ForecastRepository>(),
          ranking: getIt<RankingRepository>(),
        ),
      ),
      GoRoute(
        path: '/stocks/:code/backtest',
        builder: (context, state) =>
            BacktestScreen(code: state.pathParameters['code'] ?? 'FPT'),
      ),
      GoRoute(
        path: '/stocks/:code/simulate',
        builder: (context, state) => SimulateScreen(
          code: state.pathParameters['code'] ?? 'FPT',
          date: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/indexes/:code',
        builder: (context, state) => IndexDetailScreen(
          code: state.pathParameters['code'] ?? 'VNINDEX',
          date: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/groups/:slug',
        builder: (context, state) =>
            GroupMembersScreen(slug: state.pathParameters['slug'] ?? ''),
      ),
    ],
  );
}
