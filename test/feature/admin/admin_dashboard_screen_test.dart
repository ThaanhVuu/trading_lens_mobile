import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/http/page_result.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_screen.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/system_monitor.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthSessionCubit extends AuthSessionCubit {
  _FakeAuthSessionCubit(UserProfile user)
    : super(tokenStore: TokenStore(InMemoryKvStore()), dio: Dio()) {
    emit(AuthSessionState(status: AuthStatus.authenticated, user: user));
  }
}

class _FakeSyncRepo extends SyncRepository {
  _FakeSyncRepo() : super(Dio());

  @override
  Future<JwksInfo> getJwks() async => const JwksInfo(
    keyCount: 1,
    kids: ['auth-key-1'],
    activeKid: 'auth-key-1',
    algorithm: 'RS256',
  );

  @override
  Future<SyncStatus> getStatus() async => const SyncStatus(
    running: false,
    latestDailyOhlcDate: '2026-12-24',
    symbolCount: 1628,
    latestRuns: {
      'SYMBOLS': SyncRun(
        id: 'r1',
        job: 'SYMBOLS',
        status: 'COMPLETED',
        rowsAffected: 1628,
      ),
      'NEWS': SyncRun(
        id: 'r2',
        job: 'NEWS',
        status: 'FAILED',
        errorMessage: 'RSS timeout',
      ),
    },
  );

  @override
  Future<List<SyncRun>> listRuns({int limit = 50}) async => const [
    SyncRun(id: 'r1', job: 'SYMBOLS', status: 'COMPLETED', rowsAffected: 1628),
    SyncRun(
      id: 'r2',
      job: 'NEWS',
      status: 'FAILED',
      errorMessage: 'RSS timeout',
    ),
  ];
}

class _FakeIamRepo extends IamRepository {
  _FakeIamRepo() : super(Dio());

  @override
  Future<PageResult<ManagedUserSummary>> listUsers({
    String? keyword,
    String? status,
    String? permissionGroupId,
    int page = 0,
    int size = 20,
  }) async {
    if (status == 'ACTIVE') {
      return const PageResult(
        items: [],
        totalElements: 120,
        totalPages: 120,
        page: 0,
        limit: 1,
      );
    }
    if (status == 'LOCK') {
      return const PageResult(
        items: [],
        totalElements: 8,
        totalPages: 8,
        page: 0,
        limit: 1,
      );
    }
    return const PageResult(
      items: [
        ManagedUserSummary(
          id: 'u1',
          username: 'ops.minh',
          email: 'minh@bytetrading.vn',
          status: 'ACTIVE',
        ),
      ],
      totalElements: 128,
      totalPages: 13,
      page: 0,
      limit: 10,
    );
  }

  @override
  Future<PageResult<PermissionGroupItem>> listPermissionGroups({
    String? name,
    int page = 0,
    int size = 100,
  }) async => const PageResult(
    items: [
      PermissionGroupItem(id: 'g1', name: 'ROOT_ADMIN', status: 'ACTIVE'),
      PermissionGroupItem(id: 'g2', name: 'MARKET_OPS', status: 'ACTIVE'),
    ],
    totalElements: 2,
    totalPages: 1,
    page: 0,
    limit: 100,
  );

  @override
  Future<List<PermissionItem>> getPermissionsCatalog() async => const [
    PermissionItem(code: 'MARKET_SYNC_READ'),
    PermissionItem(code: 'MARKET_SYNC_EXECUTE'),
    PermissionItem(code: 'IAM_USER_READ'),
  ];
}

class _FakeOverviewRepo extends OverviewRepository {
  _FakeOverviewRepo() : super(Dio());

  @override
  Future<MarketOverview> fetchMarketOverview({
    String? date,
    int topLimit = 5,
    int minVolume = 1000,
  }) async => const MarketOverview(
    tradingDate: '2026-12-24',
    indices: [],
    marketBreadth: MarketBreadth(
      overall: ExchangeBreadth(
        exchange: 'ALL',
        listedSymbols: 1628,
        tradedSymbols: 1120,
        advancing: 500,
        declining: 400,
        unchanged: 220,
        noReference: 0,
        sessionCoveredSymbols: 1120,
      ),
      exchanges: [],
    ),
    liquidity: MarketLiquidity(totalVolume: 0, totalValue: 0),
    foreignFlow: ForeignFlow(
      coveredSymbols: 0,
      tradedSymbols: 0,
      coverageRatio: 0,
    ),
    topGainers: [],
    topLosers: [],
    mostActiveByValue: [],
  );
}

class _FakeSystemRepo extends SystemRepository {
  _FakeSystemRepo() : super(Dio());

  int calls = 0;

  @override
  Future<SystemStatus> fetch() async {
    calls++;
    return const SystemStatus(
      cpuPercent: 42,
      memoryUsed: 12 * 1024 * 1024 * 1024,
      memoryTotal: 16 * 1024 * 1024 * 1024,
      services: [ServiceStatus(name: 'gateway', up: false)],
    );
  }
}

void main() {
  const adminUser = UserProfile(
    id: 'a1',
    username: 'root',
    email: 'root@bytetrading.vn',
    status: 'ACTIVE',
    permissions: {
      'MARKET_SYNC_READ',
      'MARKET_SYNC_EXECUTE',
      'MARKET_SYNC_STOP',
      'MARKET_ML_READ',
      'MARKET_SYSTEM_READ',
      'IAM_USER_READ',
      'IAM_USER_UPDATE',
      'IAM_PERMISSION_READ',
    },
  );

  for (final brightness in [Brightness.dark, Brightness.light]) {
    testWidgets(
      'AdminDashboardScreen renders KPIs, alerts and users in ${brightness.name}',
      (tester) async {
        final system = _FakeSystemRepo();
        getIt.registerSingleton<SystemRepository>(system);
        addTearDown(getIt.reset);
        final session = _FakeAuthSessionCubit(adminUser);
        final cubit = AdminDashboardCubit(
          syncRepo: _FakeSyncRepo(),
          iamRepo: _FakeIamRepo(),
          overviewRepo: _FakeOverviewRepo(),
          wsHub: MarketWsHub(wsUrl: 'ws://localhost:8000/market/ws/market'),
        );
        await cubit.loadDashboard(adminUser);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthSessionCubit>.value(value: session),
              BlocProvider<AdminDashboardCubit>.value(value: cubit),
            ],
            child: CupertinoApp(
              theme: AppTheme.theme(brightness: brightness),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AdminDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tổng quan quản trị'), findsOneWidget);
        expect(find.text('42%'), findsOneWidget);
        expect(find.text('12.0 GB / 16.0 GB · 75%'), findsOneWidget);
        expect(find.text('Đã tắt'), findsOneWidget);
        await tester.pump(SystemMonitorCard.interval);
        expect(system.calls, 2);
        expect(find.text('Mất kết nối'), findsNothing);
        expect(find.text('128'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('RSS timeout'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('RSS timeout'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('ops.minh'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('ops.minh'), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Gỡ màn để timer của thẻ máy chủ được huỷ.
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
