abstract final class ApiEndpoints {
  // ── Identity: Auth ────────────────────────────────────────────────────────
  static const login = '/identity/auth/login';
  static const selectAccount = '/identity/auth/select-account';
  static const verifyDeviceOtp = '/identity/auth/verify-device-otp';
  static const register = '/identity/auth/register';
  static const registerConfirm = '/identity/auth/register/confirm';
  static const refreshToken = '/identity/auth/refresh';
  static const logout = '/identity/auth/logout';
  static const logoutAll = '/identity/auth/logout-all';
  static const devices = '/identity/devices';
  static const deviceEvents = '/identity/devices/events';
  static const passwordForgot = '/identity/auth/password/forgot';
  static const passwordReset = '/identity/auth/password/reset';
  static const passwordChangeOtp = '/identity/users/me/password/otp';
  static const passwordChange = '/identity/users/me/password';
  static const jwks = '/identity/.well-known/jwks.json';

  // ── Identity: Users & IAM ─────────────────────────────────────────────────
  static const userMe = '/identity/users/me';
  static const users = '/identity/users';
  static String userById(String id) => '/identity/users/$id';
  static String userStatus(String id) => '/identity/users/$id/status';
  static String userPermissionGroups(String id) =>
      '/identity/users/$id/permission-groups';

  static const plans = '/identity/plans';
  static const planMine = '/identity/plans/mine';
  static const planRequests = '/identity/plans/requests';
  static const planUsage = '/market/plan/usage';
  static const adminPlans = '/identity/admin/plans';
  static const adminPlanPayments = '/identity/admin/plans/payments';
  static const adminPlanSubscriptions = '/identity/admin/plans/subscriptions';

  static const permissionGroups = '/identity/permissionGroups';
  static const permissionsCatalog = '/identity/permissionGroups/permissions';
  static String permissionGroupById(String id) =>
      '/identity/permissionGroups/$id';
  static String permissionGroupStatus(String id) =>
      '/identity/permissionGroups/$id/status';

  // ── Market: Overview, Sector, Heatmap, News ───────────────────────────────
  static const marketOverview = '/market/overview/market';
  static const heatmap = '/market/heatmap';
  static const news = '/market/news';
  static const article = '/market/news/article';
  static const calendar = '/market/calendar';
  static const economy = '/market/economy';
  static String calendarDetail(String date) => '/market/calendar/$date';
  static String calendarItem(String date) => '/market/calendar/$date/item';

  // ── Market: Board, Search, Indexes, Groups, Screener ──────────────────────
  static const board = '/market/board';
  static const rankingModels = '/market/ranking/models';
  static String rankingPicks(String id) => '/market/ranking/models/$id/picks';
  static String rankingPerformance(String id) =>
      '/market/ranking/models/$id/performance';
  static String rankingJournal(String id) =>
      '/market/ranking/models/$id/journal';
  static String rankingWatchlist(String id) => '/market/ranking/watchlists/$id';
  static const rankingSubscriptions = '/market/ranking/subscriptions';
  static String rankingSubscription(String id) =>
      '/market/ranking/subscriptions/$id';
  static const symbols = '/market/symbols';
  static const screener = '/market/screener';
  static const indexes = '/market/indexes';
  static String indexMembers(String code) => '/market/indexes/$code/members';
  static const groups = '/market/groups';
  static const adminThemes = '/market/admin/themes';
  static String adminTheme(String slug) => '/market/admin/themes/$slug';
  static String groupSymbols(String slug) => '/market/groups/$slug/symbols';
  static const industryClassification = '/market/industry-classification';

  // ── Market: Stock Detail, Charts, Indicators, Company, Backtest ───────────
  static String stockDetail(String code) => '/market/symbols/$code/detail';
  static String stockChart(String code) => '/market/symbols/$code/chart';
  static String stockCandles(String code) => '/market/symbols/$code/candles';
  static String stockMinutes(String code) => '/market/symbols/$code/minutes';
  static String stockQuality(String code) => '/market/symbols/$code/quality';
  static String stockSessions(String code) => '/market/symbols/$code/sessions';
  static String stockIndicators(String code) =>
      '/market/symbols/$code/indicators';
  static String stockIndicatorsSummary(String code) =>
      '/market/symbols/$code/indicators/summary';
  static String stockReplay(String code) => '/market/symbols/$code/replay';
  static String stockValuation(String code) =>
      '/market/symbols/$code/valuation';
  static String stockStatements(String code) =>
      '/market/symbols/$code/statements';
  static String stockEvents(String code) => '/market/symbols/$code/events';
  static String stockNews(String code) => '/market/symbols/$code/news';
  static String stockShares(String code) => '/market/symbols/$code/shares';
  static const backtest = '/market/backtest';
  static String stockSimulate(String code) => '/market/symbols/$code/simulate';
  static String stockForecast(String code) => '/market/symbols/$code/forecast';
  static const forecastAccuracy = '/market/forecast/accuracy';
  static const crypto = '/market/crypto';

  // ── Market: Watchlists & Alerts ───────────────────────────────────────────
  static const watchlists = '/market/watchlists';
  static String watchlistById(String id) => '/market/watchlists/$id';
  static String watchlistSymbols(String id) => '/market/watchlists/$id/symbols';
  static String watchlistSymbol(String id, String code) =>
      '/market/watchlists/$id/symbols/$code';

  static const portfolio = '/market/portfolio';
  static const portfolioHistory = '/market/portfolio/history';
  static const portfolioReview = '/market/portfolio/review';
  static const portfolioTrades = '/market/portfolio/trades';
  static String portfolioTrade(String id) => '/market/portfolio/trades/$id';

  static const digest = '/market/digest';
  static const digestMine = '/market/digest/mine';
  static const digestSubscription = '/market/digest/mine/subscription';

  static const assistantAsk = '/market/assistant/ask';

  static const telegramLink = '/notification/telegram/link';

  static const alerts = '/market/alerts';
  static String alertStatus(String id) => '/market/alerts/$id/status';
  static String alertById(String id) => '/market/alerts/$id';
  static const alertEvents = '/market/alerts/events';
  static const alertEvaluate = '/market/alerts/evaluate';

  // ── Market: Realtime & Admin Sync ─────────────────────────────────────────
  static const realtimeSnapshot = '/market/realtime/snapshot';
  static const system = '/market/admin/system';
  static const adminPlanDesign = '/market/admin/plan-design';
  static const mlStatus = '/market/admin/ml/status';
  static String mlRun(String pipeline) =>
      '/market/admin/ml/run/${pipeline.toUpperCase()}';
  static const syncStatus = '/market/sync/status';
  static const syncRuns = '/market/sync/runs';
  static const syncRun = '/market/sync/run';
  static const syncStop = '/market/sync/stop';

  static String wsMarketUrl(String httpBaseUrl) {
    final uri = Uri.parse(httpBaseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    final cleanPath = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    return Uri(
      scheme: wsScheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: '$cleanPath/market/ws/market',
    ).toString();
  }
}
