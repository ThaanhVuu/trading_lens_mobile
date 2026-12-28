import 'dart:async';

import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/dpop_signer.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/session_events.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/device/device_id.dart';
import 'package:byte_trading_mobile/core/http/api_client.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/settings/app_settings_cubit.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/admin_dashboard_cubit.dart';
import 'package:byte_trading_mobile/feature/admin/dashboard/system_monitor.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_cubit.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_cubit.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_item.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_repository.dart';
import 'package:byte_trading_mobile/feature/overview/overview_cubit.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/feature/personal/device_repository.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_cubit.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/feature/forecast/forecast_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:byte_trading_mobile/feature/assistant/assistant_repository.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_cubit.dart';
import 'package:byte_trading_mobile/feature/ranking/ranking_repository.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_cubit.dart';
import 'package:byte_trading_mobile/feature/stock_detail/stock_detail_repository.dart';
import 'package:byte_trading_mobile/feature/digest/digest_repository.dart';
import 'package:byte_trading_mobile/feature/learn/learn_progress.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final prefs = await SharedPreferences.getInstance();
  final deviceId = DeviceId.loadOrCreate(prefs);

  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerSingleton<AppSettingsCubit>(AppSettingsCubit(prefs));

  final kvStore = FlutterSecureKvStore();
  final tokenStore = TokenStore(kvStore);
  final dpopSigner = DpopSigner(kvStore);

  getIt.registerSingleton<SecureKvStore>(kvStore);
  getIt.registerSingleton<TokenStore>(tokenStore);
  getIt.registerSingleton<DpopSigner>(dpopSigner);

  final dio = ApiClient.create(
    languageCode: () => getIt<AppSettingsCubit>().state.localeCode,
    deviceId: deviceId,
    tokenStore: tokenStore,
    dpopSigner: dpopSigner,
    onSessionExpired: () async {
      if (getIt.isRegistered<AuthSessionCubit>()) {
        await getIt<AuthSessionCubit>().forceLogout(endedByServer: true);
      }
    },
  );
  getIt.registerSingleton<Dio>(dio);

  final authSessionCubit = AuthSessionCubit(tokenStore: tokenStore, dio: dio);
  getIt.registerSingleton<AuthSessionCubit>(authSessionCubit);
  final sessionEvents = SessionEvents(dio: dio, session: authSessionCubit);
  getIt.registerSingleton<SessionEvents>(sessionEvents);

  getIt.registerSingleton<MarketWsHub>(
    MarketWsHub(wsUrl: ApiEndpoints.wsMarketUrl(ApiClient.baseUrl)),
  );

  // Repositories
  getIt.registerSingleton<OnboardingRepository>(OnboardingRepository(prefs));
  getIt.registerSingleton<AuthRepository>(AuthRepository(dio));
  getIt.registerSingleton<OverviewRepository>(OverviewRepository(dio));
  getIt.registerSingleton<MarketRepository>(MarketRepository(dio));
  getIt.registerSingleton<StockDetailRepository>(StockDetailRepository(dio));
  getIt.registerSingleton<WatchlistAlertRepository>(
    WatchlistAlertRepository(dio),
  );
  getIt.registerSingleton<SyncRepository>(SyncRepository(dio));
  getIt.registerSingleton<PortfolioRepository>(PortfolioRepository(dio));
  getIt.registerSingleton<DigestRepository>(DigestRepository(dio));
  getIt.registerSingleton<LearnProgress>(LearnProgress(prefs));
  getIt.registerSingleton<AssistantRepository>(AssistantRepository(dio));
  getIt.registerSingleton<RankingRepository>(RankingRepository(dio));
  getIt.registerSingleton<ForecastRepository>(ForecastRepository(dio));
  getIt.registerSingleton<SystemRepository>(SystemRepository(dio));
  getIt.registerSingleton<IamRepository>(IamRepository(dio));
  getIt.registerSingleton<DeviceRepository>(DeviceRepository(dio));
  getIt.registerSingleton<PlanRepository>(PlanRepository(dio));

  // Route-scoped Cubit factories
  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(getIt(), pageCount: onboardingItems.length),
  );
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt(), getIt()));
  getIt.registerFactory<OverviewCubit>(
    () => OverviewCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<MarketCubit>(() => MarketCubit(getIt(), getIt()));
  getIt.registerFactory<WatchlistAlertCubit>(
    () => WatchlistAlertCubit(getIt(), getIt()),
  );
  getIt.registerFactory<RankingCubit>(() => RankingCubit(getIt(), getIt()));
  getIt.registerFactory<AdminDashboardCubit>(
    () => AdminDashboardCubit(
      syncRepo: getIt(),
      iamRepo: getIt(),
      overviewRepo: getIt(),
      wsHub: getIt(),
    ),
  );
  getIt.registerFactoryParam<StockDetailCubit, String, void>(
    (code, _) => StockDetailCubit(getIt(), getIt(), code),
  );

  await authSessionCubit.bootstrap();
  final planCubit = PlanCubit(getIt(), authSessionCubit);
  getIt.registerSingleton<PlanCubit>(planCubit);
  unawaited(planCubit.refresh());
  sessionEvents.planChanged.listen((_) => planCubit.refresh(withUsage: true));
  sessionEvents.start();
}
