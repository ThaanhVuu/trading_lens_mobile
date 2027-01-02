// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get or => 'or';

  @override
  String get errorEmailInvalid => 'Email is invalid';

  @override
  String get loginErrorTitle => 'Login failed';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonAll => 'All';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get empty => 'This field is required';

  @override
  String get disclaimerReferenceOnly =>
      'For reference only, not investment advice.';

  @override
  String get authGuestPortfolio =>
      'Sign in to practise trading and see your results.';

  @override
  String get authGuestAssistant =>
      'Sign in to ask AI about the market and any stock.';

  @override
  String get authGuestAlert => 'Sign in to create price alerts.';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get tabNews => 'News';

  @override
  String get tabWatch => 'Watchlist';

  @override
  String get tabAdminHome => 'Overview';

  @override
  String get tabAdminData => 'Data';

  @override
  String get tabAdminAccess => 'Access';

  @override
  String get tabAdminExit => 'Exit';

  @override
  String watchlistRemoveAsk(String code, String list) {
    return 'Remove $code from \"$list\"?';
  }

  @override
  String get watchlistRemove => 'Remove';

  @override
  String watchlistDeleteAsk(String name, int count) {
    return '\"$name\" and its $count symbols will be deleted.';
  }

  @override
  String get watchlistDeleteTitle => 'Delete this list?';

  @override
  String alertDeleteAsk(String code) {
    return 'Delete the $code alert?';
  }

  @override
  String get pickerAdded => 'Added, tap to remove';

  @override
  String get watchStarOn => 'In your watchlist';

  @override
  String get stockDetailChart => 'Chart';

  @override
  String netShares(String value) {
    return 'Net $value shares';
  }

  @override
  String get rankingAbout => 'How this model performs';

  @override
  String get digestTelegramUnknown =>
      'Could not check Telegram. Pull down to try again.';

  @override
  String get digestMineFailed =>
      'Could not load your stocks. Pull down to try again.';

  @override
  String get overviewMineAll => 'See all';

  @override
  String get onboardingMarketTitle => 'The whole market on one screen';

  @override
  String get onboardingMarketDescription =>
      'Indexes, prices, candle charts and news for HOSE, HNX and UPCOM.';

  @override
  String get onboardingAlertTitle => 'Know when a price hits your level';

  @override
  String get onboardingAlertDescription =>
      'Follow the stocks you care about and get alerts, even on Telegram.';

  @override
  String get onboardingPracticeTitle => 'Ask AI, practise trading';

  @override
  String get onboardingPracticeDescription =>
      'Ask about any stock and invest virtual money before using your own.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginHint => 'Sign in with username or email';

  @override
  String get loginUsernameTextFieldPlaceHolder => 'Username or email';

  @override
  String get loginPasswordTextFieldPlaceHolder => 'Enter your password';

  @override
  String get loginTextButton => 'Login';

  @override
  String get loginInvalidCredentials => 'Bad credentials';

  @override
  String get authForgetPassword => 'Forgot password?';

  @override
  String get authRegister => 'Register';

  @override
  String get authRegisterTitle => 'Create account';

  @override
  String get authRegisterHint => 'Enter your details to receive an OTP';

  @override
  String get authUsernamePlaceholder => 'Username';

  @override
  String get authEmailPlaceholder => 'Email address';

  @override
  String get authOtpTitle => 'Verify OTP';

  @override
  String get authOtpPlaceholder => '6-digit OTP code';

  @override
  String get authResendOtp => 'Resend code';

  @override
  String authResendOtpIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get authOtpResent => 'A new code has been sent.';

  @override
  String get newsOpenOriginal => 'View original page';

  @override
  String get symbolSearchEmpty => 'No matching symbol.';

  @override
  String calendarDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get calendarToday => 'today';

  @override
  String get calendarReleased => 'released';

  @override
  String calendarItemCount(int count) {
    return '$count releases on this day';
  }

  @override
  String get calendarNoItems =>
      'Could not extract the release list for this day.';

  @override
  String get calendarOpenSource => 'Open source document (PDF)';

  @override
  String get adminSystemTitle => 'Server';

  @override
  String get adminSystemDisk => 'Disk';

  @override
  String adminSystemUptime(int days, int hours) {
    return 'Up ${days}d ${hours}h';
  }

  @override
  String get newsEmpty => 'Nothing here yet.';

  @override
  String get newsLoadMoreRetry => 'Could not load, tap to retry';

  @override
  String get authConfirmOtp => 'Confirm OTP';

  @override
  String get authSelectAccountTitle => 'Choose account';

  @override
  String get authSelectAccountHint => 'Multiple accounts match this email';

  @override
  String get authDeviceOtpTitle => 'Verify new device';

  @override
  String get authDeviceOtpHint =>
      'Enter the OTP sent to your email to trust this device';

  @override
  String get devicesTitle => 'Signed-in devices';

  @override
  String get devicesCurrent => 'This device';

  @override
  String get devicesUnknown => 'Unknown device';

  @override
  String devicesLastSeen(String time) {
    return 'Last active $time';
  }

  @override
  String get devicesRevokeTitle => 'Sign out this device?';

  @override
  String get devicesRevokeMessage =>
      'The next sign-in on it will ask for an OTP.';

  @override
  String get devicesCancel => 'Cancel';

  @override
  String get devicesRetry => 'Retry';

  @override
  String get devicesLoadFailed => 'Could not load your devices.';

  @override
  String get devicesRevokeFailed => 'That did not work. Please try again.';

  @override
  String get devicesTrusted => 'Remembered devices';

  @override
  String get devicesTrustedHint =>
      'These are signed out but still remembered, so signing in on them needs no OTP. Remove any you no longer use.';

  @override
  String get devicesForget => 'Remove';

  @override
  String get devicesForgetTitle => 'Remove this remembered device?';

  @override
  String get authLogout => 'Sign out';

  @override
  String get authLogoutAll => 'Sign out all devices';

  @override
  String get authLogoutAllTitle => 'Sign out all devices?';

  @override
  String get authLogoutAllMessage =>
      'Every device, including this one, will be signed out and forgotten. The next sign-in on each will need an OTP sent by email.';

  @override
  String get authLogoutAllFailed =>
      'Could not sign out your devices. Check your connection and try again.';

  @override
  String get authGuestPrompt => 'Sign in to save watchlists and price alerts.';

  @override
  String get tabHome => 'Overview';

  @override
  String get tabMarket => 'Market';

  @override
  String get tabWatchlist => 'Watchlist';

  @override
  String get tabPortfolio => 'Portfolio';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabAdminDashboard => 'Dashboard';

  @override
  String get tabAdminSync => 'Market Sync';

  @override
  String get tabAdminIam => 'IAM & Users';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'System health, data sync & IAM overview';

  @override
  String get adminDashboardSystemHealth => 'System & Auth Health';

  @override
  String get adminDashboardSyncHealth => 'Sync Pipeline (13 Jobs)';

  @override
  String get adminDashboardIamHealth => 'IAM Hierarchy & Users';

  @override
  String get adminDashboardQuickActions => 'Quick Actions';

  @override
  String get adminDashboardRecentRuns => 'Recent Sync Activity & Alerts';

  @override
  String get adminDashboardRecentUsers => 'Recently Updated Users';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileStyle => 'Style';

  @override
  String get profileStyleNeu => 'Soft relief';

  @override
  String get profileStyleGlass => 'Liquid Glass';

  @override
  String get profileStyleFrost => 'Raised glass';

  @override
  String get profileStyleLens => 'Liquid Glass 2';

  @override
  String get profileStyleTradingView => 'TradingView';

  @override
  String get profileStyleSsi => 'SSI';

  @override
  String get profileAppearance => 'Light / dark';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeSystem => 'System';

  @override
  String get profileAdminConsole => 'Admin Console';

  @override
  String get profileBackToInvestor => 'Investor App';

  @override
  String get overviewTitle => 'Market Overview';

  @override
  String get overviewBreadth => 'Market breadth';

  @override
  String get overviewLiquidity => 'Liquidity';

  @override
  String get overviewForeignFlow => 'Foreign flow';

  @override
  String get overviewGroups => 'Industries and themes';

  @override
  String get groupSortValue => 'Most traded';

  @override
  String get groupSortGain => 'Top gains';

  @override
  String get groupSortLoss => 'Top losses';

  @override
  String get groupSortEmpty => 'No groups yet.';

  @override
  String get overviewNews => 'Business news';

  @override
  String get overviewCalendar => 'Economic calendar';

  @override
  String get overviewTopGainers => 'Top gainers';

  @override
  String get overviewTopGainersShort => 'Gainers';

  @override
  String get overviewTopLosers => 'Top losers';

  @override
  String get overviewTopLosersShort => 'Losers';

  @override
  String get overviewMostActive => 'Most active';

  @override
  String get overviewMostActiveShort => 'Active';

  @override
  String get marketTitle => 'Market';

  @override
  String get marketTabBoard => 'Board';

  @override
  String get marketTabIndexes => 'Indexes & Groups';

  @override
  String get marketTabScreener => 'Screener';

  @override
  String get passwordChange => 'Change password';

  @override
  String get passwordHint => 'We will email you a 6-digit code.';

  @override
  String get passwordSentHint =>
      'If the account exists, a code has been sent to its email. It expires in 5 minutes.';

  @override
  String get passwordSentOwnHint =>
      'A code has been sent to your email. It expires in 5 minutes.';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirm => 'Repeat new password';

  @override
  String get passwordSendCode => 'Send code';

  @override
  String get passwordResend => 'Send a new code';

  @override
  String get passwordSubmit => 'Set new password';

  @override
  String get passwordFillAll => 'Fill in all fields.';

  @override
  String get passwordMismatch => 'The two passwords do not match.';

  @override
  String get passwordContinue => 'Confirm';

  @override
  String get passwordChangeHint =>
      'A 6-digit code will be sent to your email in the next step.';

  @override
  String get authPasswordConfirm => 'Repeat password';

  @override
  String get passwordDone => 'Password updated. Please sign in again.';

  @override
  String get mlTitle => 'Ranking & forecast';

  @override
  String get mlSchedule =>
      'Automatic: full update 19:30 Mon–Fri, crypto 07:15 daily.';

  @override
  String get mlDaily => 'Full daily update';

  @override
  String get mlCrypto => 'Crypto only';

  @override
  String get mlRunNow => 'Run now';

  @override
  String get mlCancel => 'Cancel';

  @override
  String get mlReload => 'Reload';

  @override
  String get mlConfirmDaily =>
      'Takes several minutes and may send real notifications to ranking subscribers.';

  @override
  String get mlConfirmCrypto =>
      'Fetches crypto prices and refreshes forecasts.';

  @override
  String get mlSuccess => 'Done';

  @override
  String get mlFailed => 'Failed';

  @override
  String get mlNeverRun => 'Never run';

  @override
  String get mlManual => 'manual';

  @override
  String get mlScheduled => 'scheduled';

  @override
  String get marketTabCrypto => 'Crypto';

  @override
  String get marketSearchHint => 'Search symbol, company, index...';

  @override
  String get marketFilter => 'Filter';

  @override
  String get marketIndexes => 'Market indexes';

  @override
  String get marketGroups => 'Industries & themes';

  @override
  String get stockDetailValuation => 'Valuation';

  @override
  String get stockDetailStatements => 'Financials';

  @override
  String get stockDetailEvents => 'Events';

  @override
  String get stockDetailSessions => 'Sessions';

  @override
  String get stockDetailBacktest => 'Backtest';

  @override
  String get stockDetailReplay => 'Bar Replay';

  @override
  String get stockDetailWatch => 'Watch';

  @override
  String get stockDetailAlert => 'Alert';

  @override
  String get watchlistTitle => 'Watchlists';

  @override
  String get watchlistCreate => 'New watchlist';

  @override
  String get watchlistRename => 'Rename list';

  @override
  String get watchlistNameHint => 'Watchlist name';

  @override
  String get watchlistAlerts => 'Price alerts';

  @override
  String get alertCreate => 'New alert';

  @override
  String get alertEvaluate => 'Evaluate now';

  @override
  String get alertTelegram => 'Get via Telegram';

  @override
  String get alertHistory => 'Triggered history';

  @override
  String get adminSyncTitle => 'Market Sync';

  @override
  String get adminSyncRunEod => 'End-of-day prices';

  @override
  String get adminSyncRunMinutes => 'Minute prices';

  @override
  String get adminSyncRunReference => 'Run Reference';

  @override
  String get adminSyncRunNews => 'Sync News';

  @override
  String get adminSyncStop => 'Emergency stop';

  @override
  String get adminSyncHistory => 'Run history';

  @override
  String get adminIamTitle => 'IAM & Users';

  @override
  String get adminIamGroupsTab => 'Permission tree';

  @override
  String get adminIamUsersTab => 'Managed users';

  @override
  String get adminIamYourGroup => 'Your group';

  @override
  String get adminIamAddChild => 'Add child';

  @override
  String tooManyAttempts(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String apiError(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'auth_too_many_attempts':
          'Too many attempts. Wait a while and try again.',
      'auth_invalid_credentials': 'Incorrect username, email or password.',
      'auth_dpop_proof_required':
          'Device verification failed. Please try again.',
      'common_required':
          'Some required information is missing. Please try again.',
      'common_not_found': 'Requested data was not found.',
      'common_forbidden': 'You do not have permission for this action.',
      'common_unauthorized': 'Your session expired. Please sign in again.',
      'common_conflict':
          'Data conflict occurred. Please refresh and try again.',
      'network':
          'Unable to connect. Please check your connection and try again.',
      'permission_code_invalid':
          'Use MODULE_RESOURCE_ACTION for the permission code.',
      'permission_code_too_long': 'The permission code is too long.',
      'permission_group_family_tree_invalid':
          'The parent must be the last group in the ancestor list.',
      'permission_group_not_a_subset':
          'You can only assign permissions held by the parent group.',
      'permission_group_expired': 'This permission group has expired.',
      'permission_group_parent_null': 'Select a parent group.',
      'permission_group_parent_locked': 'The parent group is locked.',
      'permission_group_has_children':
          'This group still has child groups. Delete them first.',
      'permission_group_default_undeletable':
          'New accounts join this group, so it cannot be deleted.',
      'user_email_empty': 'Enter your email address.',
      'user_email_invalid': 'Enter a valid email address.',
      'user_email_immutable':
          'Email cannot be changed while unique emails are required.',
      'user_email_existed': 'This email address is already registered.',
      'user_username_empty': 'Enter your username.',
      'user_username_invalid': 'Use 3–50 letters, digits, dots, underscores or hyphens for your username.',
      'user_username_existed': 'This username is already taken.',
      'user_password_invalid': 'Use 8–72 characters including uppercase and lowercase letters, a number and a special character.',
      'user_current_password_invalid': 'The current password is incorrect.',
      'ml_job_running': 'A job is already running.',
      'ml_unavailable': 'The ML service is not responding.',
      'auth_otp_format': 'Enter the six-digit code.',
      'auth_otp_invalid': 'Incorrect code. Please try again.',
      'auth_otp_expired':
          'This code has expired or is no longer valid. Request a new code.',
      'auth_otp_attempts_exceeded':
          'Too many incorrect attempts. Request a new code.',
      'auth_selection_invalid':
          'The account selection is no longer valid. Sign in again.',
      'auth_session_invalid': 'Your session is no longer valid. Sign in again.',
      'common_too_many_requests':
          'Too many requests. Please wait before trying again.',
      'common_validation_failed':
          'Check the information you entered and try again.',
      'common_conflict_detail': 'This information is already in use.',
      'common_bad_request': 'Check the information you entered and try again.',
      'common_internal_error': 'Server error. Please try again later.',
      'common_service_unavailable': 'The service is temporarily unavailable.',
      'common_stale_data': 'Data has changed. Refresh and try again.',
      'market_assistant_limit':
          'No questions left today. Please come back tomorrow.',
      'market_assistant_busy':
          'The assistant is busy. Please try again in a minute.',
      'market_assistant_unavailable':
          'The assistant is not available. Please try again later.',
      'market_portfolio_not_enough_shares':
          'Not enough shares to sell on that date.',
      'market_symbol_data_not_found': 'No price data for this symbol.',
      'market_theme_label_invalid':
          'The theme needs a name of at most 60 characters.',
      'market_theme_source_invalid':
          'Enter a source name and a link starting with https://',
      'market_theme_symbols_invalid': 'A theme needs 1 to 100 symbols.',
      'market_theme_symbols_unknown': 'Some symbols are not listed.',
      'market_theme_existed': 'A group with this name already exists.',
      'market_symbol_invalid': 'Invalid symbol.',
      'market_group_not_found': 'This group no longer exists.',
      'market_plan_feature': 'Your plan does not include this feature.',
      'market_plan_history': 'Your plan does not go back that far.',
      'market_plan_watchlist_limit':
          'You are following as many symbols as your plan allows.',
      'market_plan_alert_limit': 'You have as many active alerts as your plan allows. Pause one or upgrade to add more.',
      'market_plan_alert_repeat':
          'Your plan does not allow alerts to repeat that often.',
      'market_plan_indicator_limit': 'You are showing as many indicators as your plan allows. Turn one off or upgrade to add more.',
      'plan_input_invalid': 'Some fields are not valid. Check the plan again.',
      'plan_name_existed': 'A plan with this name already exists.',
      'plan_changed': 'Someone else just changed this plan. Open it again.',
      'plan_default_required':
          'The default plan cannot be turned off or deleted.',
      'plan_in_use': 'People have used this plan, so it cannot be deleted. Stop selling it instead.',
      'plan_not_available': 'This plan is no longer sold for that period.',
      'plan_request_pending': 'You already have a request waiting.',
      'plan_request_closed': 'This request has already been handled.',
      'plan_trial_used': 'Each account gets one trial.',
      'other': 'Something went wrong. Please try again.',
    });
    return '$_temp0';
  }

  @override
  String get rankingTitle => 'Stock ranking';

  @override
  String get rankingEntrySubtitle => 'Stocks the models rank highest';

  @override
  String get rankingPicksTab => 'Top picks';

  @override
  String get rankingJournalTab => 'Journal';

  @override
  String get rankingWatchlistTab => 'Watchlist';

  @override
  String get rankingPrimary => 'Primary model';

  @override
  String get rankingBacktest => 'Backtest 2021-2025';

  @override
  String get rankingTest2026 => '2026 holdout';

  @override
  String get rankingReturn => 'Return/yr';

  @override
  String get rankingSharpe => 'Sharpe';

  @override
  String get rankingDrawdown => 'Max drawdown';

  @override
  String get rankingChartLegend =>
      'Colored: model. Grey: VNINDEX. Simulated 2026.';

  @override
  String get rankingBearish =>
      'VNINDEX is below its 50-day average. Top-ranked stocks can still lose money.';

  @override
  String get rankingDisclaimer =>
      'Experimental model, not investment advice. The primary model made no profit in 2026.';

  @override
  String rankingSession(String date) {
    return 'Session $date';
  }

  @override
  String get rankingSubscribe => 'Send to Telegram';

  @override
  String get rankingSubscribed => 'Sending to Telegram. Tap to stop.';

  @override
  String rankingJournalSummary(String count, String average, String index) {
    return '$count settled predictions: average $average%, VNINDEX $index%';
  }

  @override
  String get rankingJournalPending => 'Results appear after 5 sessions.';

  @override
  String get rankingPending => 'Pending';

  @override
  String get rankingEmpty => 'No ranking data yet.';

  @override
  String get rankingSignIn => 'Sign in to see scores for your watchlist.';

  @override
  String get rankingWatchlistEmpty => 'Your watchlist is empty.';

  @override
  String get rankingNotScored => 'Too illiquid to score';

  @override
  String rankingPosition(String rank, String total) {
    return 'Rank $rank/$total';
  }

  @override
  String sessionOn(Object date) {
    return 'Session $date';
  }

  @override
  String volumeShort(Object value) {
    return 'Vol $value';
  }

  @override
  String tradedSymbols(Object count) {
    return '$count traded';
  }

  @override
  String ceilingCount(Object count) {
    return ' ($count ceiling)';
  }

  @override
  String floorCount(Object count) {
    return ' ($count floor)';
  }

  @override
  String unchangedCount(Object count) {
    return '$count unchanged';
  }

  @override
  String netFlow(Object value) {
    return 'Net $value';
  }

  @override
  String get kindIndustry => 'Industry';

  @override
  String get kindTheme => 'Theme';

  @override
  String get chartNoData => 'No candle data';

  @override
  String get sortValue => 'Value';

  @override
  String get sortChange => '% Chg';

  @override
  String get sortCode => 'Symbol';

  @override
  String get loadMore => 'Load more';

  @override
  String get presetBreakout => 'Up > 3%';

  @override
  String get presetLiquidity => 'Vol > 1M';

  @override
  String get screenerEmpty => 'No stocks match the filters.';

  @override
  String get screenerAdvanced => 'Advanced filters';

  @override
  String get screenerMinRsi => 'Min RSI (e.g. 30)';

  @override
  String get screenerMaxRsi => 'Max RSI (e.g. 70)';

  @override
  String get screenerMinChange => 'Min % change (e.g. 2)';

  @override
  String get screenerMinVolume => 'Min volume (e.g. 500000)';

  @override
  String get screenerApply => 'Apply filters';

  @override
  String get volumeLabel => 'Volume';

  @override
  String get allLabel => 'All';

  @override
  String searchNotFound(Object query) {
    return 'No symbol found for \"$query\"';
  }

  @override
  String symbolCount(Object count) {
    return '$count symbols';
  }

  @override
  String resultCount(Object count) {
    return '$count results';
  }

  @override
  String constituents(Object count) {
    return 'Constituents ($count)';
  }

  @override
  String groupTitle(Object name, Object count) {
    return '$name ($count)';
  }

  @override
  String updatedOn(Object date) {
    return 'Updated: $date';
  }

  @override
  String get watchlistNone => 'No watchlists yet.';

  @override
  String get watchlistAddHint => 'Add symbol (e.g. FPT)';

  @override
  String watchlistEmptyList(Object name) {
    return '\"$name\" has no symbols yet.';
  }

  @override
  String watchlistDelete(Object name) {
    return 'Delete \"$name\"';
  }

  @override
  String get alertsNone => 'No price alerts yet.';

  @override
  String get actualValue => 'actual';

  @override
  String pickerTitle(Object code) {
    return 'Add $code to a list';
  }

  @override
  String get pickerNewList => 'Or create a new list...';

  @override
  String pickerCreate(Object code) {
    return 'Create & add $code';
  }

  @override
  String get alertSymbolHint => 'Stock symbol (e.g. FPT)';

  @override
  String get alertThresholdHint => 'Trigger threshold';

  @override
  String get alertNoteHint => 'Note (optional)';

  @override
  String get cryptoWaiting => 'Waiting for price…';

  @override
  String get chartLoadFailed => 'Could not load the chart';

  @override
  String get cryptoUtc =>
      'Days follow UTC (a new candle starts at 7:00 Vietnam time).';

  @override
  String get cryptoLoadFailed => 'Could not load crypto prices';

  @override
  String get cryptoNote =>
      'USDT prices from Binance, change against the previous close (UTC).';

  @override
  String get unitDay => 'days';

  @override
  String get unitSession => 'sess.';

  @override
  String get forecastRetry => 'Could not load the forecast. Retry';

  @override
  String get forecastNone => 'No forecast for this symbol yet.';

  @override
  String get forecastTitle => 'Price forecast';

  @override
  String get forecastStale => 'Old forecast: newer prices exist.';

  @override
  String forecastMeta(Object model, Object base, Object created) {
    return '$model · from the close of $base · made $created';
  }

  @override
  String get forecastDisclaimer =>
      'For reference only, not investment advice. The price estimate is no more accurate than assuming the price stays put.';

  @override
  String get forecastHistory => 'Track record';

  @override
  String get forecastUp => '▲ Up';

  @override
  String get forecastDown => '▼ Down';

  @override
  String get forecastFlat => 'Sideways';

  @override
  String forecastEstimate(Object price) {
    return 'estimate $price ';
  }

  @override
  String forecastConfidence(Object value) {
    return 'confidence $value%';
  }

  @override
  String forecastRange(Object low, Object high) {
    return 'range $low – $high';
  }

  @override
  String get methodModel => 'Model';

  @override
  String get methodNaive => 'Naive guess';

  @override
  String get methodMa => '20 average';

  @override
  String get accuracyTitle => 'How often is the AI right';

  @override
  String get accuracyLoadFailed => 'Could not load the figures';

  @override
  String get accuracyIntro =>
      'Tested on 2021–2025 data. Higher \"direction hit\" and lower \"price error\" are better. Guessing among three directions gets about 33%.';

  @override
  String get accuracyPublished => 'Published forecasts';

  @override
  String get accuracyNone => 'No forecast has come due yet.';

  @override
  String accuracyLine(Object horizon, Object unit, Object rate, Object rows) {
    return '$horizon $unit: $rate% right of $rows forecasts';
  }

  @override
  String get accuracyInRange => 'Price within range';

  @override
  String get accuracyHit => 'Direction hit';

  @override
  String get accuracyError => 'Price error';

  @override
  String get accuracyTarget => 'The price range aims for 80%.';

  @override
  String get finIncome => 'Income';

  @override
  String get finBalance => 'Balance sheet';

  @override
  String get finCashflow => 'Cash flow';

  @override
  String get finNone => 'No such statement yet.';

  @override
  String get finUnit => 'VND billion';

  @override
  String get priceCeiling => 'Ceiling';

  @override
  String get priceReference => 'Reference';

  @override
  String get priceFloor => 'Floor';

  @override
  String get totalVolume => 'Total volume';

  @override
  String indicatorFailed(Object name) {
    return 'Could not load $name.';
  }

  @override
  String get guideTitle => 'What the indicators mean';

  @override
  String get replayOff => 'Stop replay';

  @override
  String get technicalSignal => 'Technical signal';

  @override
  String get valuationNone => 'No valuation data yet.';

  @override
  String get marketCap => 'Market cap';

  @override
  String get byQuarter => 'Quarterly';

  @override
  String get byYear => 'Yearly';

  @override
  String get statementsNone => 'No financial statements yet.';

  @override
  String get eventsNone => 'No corporate events yet.';

  @override
  String get sharesHistory => 'Outstanding share history';

  @override
  String get sessionsNone => 'No session data yet.';

  @override
  String get signalBullish => 'Bullish';

  @override
  String get signalBearish => 'Bearish';

  @override
  String get signalOverbought => 'Overbought';

  @override
  String get signalOversold => 'Oversold';

  @override
  String get signalNeutral => 'Neutral';

  @override
  String btRsiRule(String low, String high) {
    return 'Buy when RSI falls to $low (oversold), sell when it rises to $high (overbought).';
  }

  @override
  String btCrossRule(Object fast, Object slow) {
    return 'Buy when the short average ($fast candles) crosses above the long one ($slow candles), sell when it crosses below.';
  }

  @override
  String get btEmaNote => ' EMA weighs recent prices more than SMA.';

  @override
  String get btIntro =>
      'A backtest replays a trading rule on past prices: what you would have gained or lost by following it. No real order is placed, and past results do not guarantee future ones.';

  @override
  String get btSma => 'SMA cross';

  @override
  String get btEma => 'EMA cross';

  @override
  String get btRsi => 'RSI reversal';

  @override
  String get btCapital => 'Starting capital (VND)';

  @override
  String get btFast => 'Short (10)';

  @override
  String get btSlow => 'Long (30)';

  @override
  String get btRun => 'Run backtest';

  @override
  String get btReturn => 'Return';

  @override
  String get btHold => 'Buy and hold';

  @override
  String get btWinRate => 'Win rate';

  @override
  String get btDrawdown => 'Max drawdown';

  @override
  String get btTrades => 'Trades';

  @override
  String btResult(Object count) {
    return 'Result ($count trades)';
  }

  @override
  String get guideSmaTitle => 'SMA · Price average';

  @override
  String get guideSmaBody =>
      'Average close of the last 14 candles, to see the trend with less noise. Price above the line usually means rising, below means falling.';

  @override
  String get guideEmaTitle => 'EMA · Weighted to recent prices';

  @override
  String get guideEmaBody =>
      'Like SMA but recent sessions count more, so it turns sooner.';

  @override
  String get guideBollingerTitle => 'BOLLINGER · Range bands';

  @override
  String get guideBollingerBody =>
      'Three lines: the middle is the average price, the outer two mark its usual range. Wide bands mean big swings. Touching the upper edge is high for recent times, the lower edge is low.';

  @override
  String get guideVwapTitle => 'VWAP · Average traded price';

  @override
  String get guideVwapBody =>
      'Average price over 14 candles, weighted by how many shares traded. Price above it is dearer than what most buyers paid.';

  @override
  String get guideRsiTitle => 'RSI · Overbought or oversold';

  @override
  String get guideRsiBody =>
      'Runs from 0 to 100. Above 70: rose fast, may pull back. Below 30: fell hard, may rebound.';

  @override
  String get guideMacdTitle => 'MACD · Trend momentum';

  @override
  String get guideMacdBody =>
      'Gap between the short and long price averages. Above 0 and rising means a strengthening rise; below 0 and falling means a decline.';

  @override
  String get guideStochasticTitle =>
      'STOCHASTIC · Position in the recent range';

  @override
  String get guideStochasticBody =>
      'Runs from 0 to 100: whether the close is near the 14-candle high or low. Above 80 is near the high, below 20 near the low.';

  @override
  String get guideAtrTitle => 'ATR · Range of movement';

  @override
  String get guideAtrBody =>
      'How much price typically moves per candle. Higher means more risk. It does not say up or down.';

  @override
  String get guideMomentumTitle => 'MOMENTUM · Price momentum';

  @override
  String get guideMomentumBody =>
      'How far the price is above or below 14 candles ago. Above 0 means it is up since then.';

  @override
  String get guideOnPrice => 'Drawn on the price chart (several at once)';

  @override
  String get guideBelow => 'Drawn in the lower pane (one at a time)';

  @override
  String get guideFooter =>
      'A candle is one period of the chosen frame: 1D is a day, 1W a week. No indicator predicts prices for certain.';

  @override
  String get dateLatest => 'Latest';

  @override
  String get pickDate => 'Choose a date';

  @override
  String get dateView => 'View';

  @override
  String get holidayHint => 'Non-trading days show the previous session.';

  @override
  String tfMinutes(int n) {
    return '$n min';
  }

  @override
  String get tfHour => '1 hour';

  @override
  String get tfDay => 'Day';

  @override
  String get tfWeek => 'Week';

  @override
  String get tfMonth => 'Month';

  @override
  String get btMacdRule =>
      'Buy when the MACD line (12, 26) crosses above its signal line (9), sell when it crosses below.';

  @override
  String get btHelpTitle => 'What do these mean?';

  @override
  String get btHelpSma =>
      'Plain average of closing prices. The short line crossing above the long one means recent prices are strengthening.';

  @override
  String get btHelpEma =>
      'Like SMA but weights recent sessions more, so it reacts faster and gives more false alarms.';

  @override
  String get btHelpRsi =>
      'Momentum from 0 to 100. Low means heavily sold, high means heavily bought.';

  @override
  String get btHelpMacd =>
      'Gap between two EMAs, compared with its own average to catch momentum turning.';

  @override
  String get btHelpReturn =>
      'Profit or loss on your capital following the rule, after fees.';

  @override
  String get btHelpHold =>
      'Profit or loss from buying at the start and holding. A strategy should beat this to be worth it.';

  @override
  String get btHelpWinRate =>
      'Share of trades that made money. A high rate can still lose if the losers are large.';

  @override
  String get btHelpDrawdown =>
      'Deepest fall of your capital from a peak. The larger it is, the harder to sit through.';

  @override
  String get btFee => 'Trading fee';

  @override
  String get btHelpFee => 'Fee on each buy or sell, in %. Default 0.15%.';

  @override
  String get btFeeHint => 'Fee per side % (0.15)';

  @override
  String get btHelpTimeframe =>
      'Each candle covers this period. The hourly frame only has a few recent months.';

  @override
  String get btFrom => 'From';

  @override
  String get btTo => 'to';

  @override
  String get btDefaultStart => 'Default';

  @override
  String get btPeriodHint =>
      'Candles used for the short and long averages. Smaller reacts faster and trades more.';

  @override
  String get btOversold => 'Buy below (30)';

  @override
  String get btOverbought => 'Sell above (70)';

  @override
  String get btRsiHint =>
      'Wider thresholds (20 and 80) mean fewer but stronger signals.';

  @override
  String get btResultHint =>
      'Compare the return with buy and hold: only a higher one means the rule helped over this period.';

  @override
  String get simTitle => 'Practice trade';

  @override
  String get simIntro =>
      'Go back to a past date, \"buy\" at that day\'s close, then step forward session by session to see the profit or loss. Signals below only use data up to the buy date.';

  @override
  String get simBuyDate => 'Buy date';

  @override
  String get simToday => 'Today';

  @override
  String get simAgoWeek => '1 week ago';

  @override
  String get simAgoMonth => '1 month ago';

  @override
  String get simAgoQuarter => '3 months ago';

  @override
  String get simAgoYear => '1 year ago';

  @override
  String simBought(String date, String price) {
    return 'Bought $date at $price';
  }

  @override
  String simSoldAt(int n, String date, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return 'After $_temp0, $date, at $price';
  }

  @override
  String simValueNow(String value) {
    return 'Worth $value';
  }

  @override
  String get simNoFuture =>
      'No session after the buy date yet. Choose an earlier date.';

  @override
  String get simPrev => '◀ Previous';

  @override
  String get simNext => 'Next ▶';

  @override
  String simSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get simRules =>
      'Adjusted prices, 0.15% fee per side, no lot rounding. In reality shares can only be sold about 2 sessions after buying.';

  @override
  String get simSignals => 'If you had followed the signals';

  @override
  String get simBuy => 'Buy';

  @override
  String get simStayOut => 'Stay out';

  @override
  String get simNoCall => 'No call';

  @override
  String get simRight => 'Right';

  @override
  String get simWrong => 'Wrong';

  @override
  String simRank(int rank, int total) {
    return 'Rank $rank/$total, buy if in the top 10';
  }

  @override
  String simForecast(String pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return 'Forecasts $pct after $_temp0';
  }

  @override
  String simAtSession(int n) {
    return 'at session $n';
  }

  @override
  String simNotDue(int n) {
    return 'Session $n not reached';
  }

  @override
  String simMlName(String name) {
    return '$name · ranking';
  }

  @override
  String get simNoMl =>
      'No ML/DL signal for this symbol on that date. Rankings start in 2021, price forecasts in 2026, and only liquid symbols are scored.';

  @override
  String get simGuideTitle => 'What are these signals?';

  @override
  String get simGuideSma =>
      'Compares the 10-session average price with the 30-session one on the buy date. 10 above 30 means buy, otherwise stay out.';

  @override
  String get simGuideEma =>
      'Like SMA but weighs recent sessions more, so it changes its mind sooner and is also wrong more easily.';

  @override
  String get simGuideMacd =>
      'Measures momentum. MACD line above its signal line means buy, otherwise stay out.';

  @override
  String get simGuideRsi =>
      'From 0 to 100. 30 or below (oversold) means buy, 70 or above (overbought) means stay out, in between is no call.';

  @override
  String get simGuideForecastTitle => 'Price forecast (ML)';

  @override
  String get simGuideForecast =>
      'A machine learning model predicts the price after 1, 3 and 7 sessions. Each is judged at its own session, not the one you are viewing. Available from 2026 only.';

  @override
  String get simGuideRankTitle => 'Ranking (ML and DL)';

  @override
  String get simGuideRank =>
      'Models score the liquid symbols and rank them from 1. Top 10 means buy; outside it is no call, which does not mean bad.';

  @override
  String get simGuideModelsTitle => 'The models';

  @override
  String get simGuideModels =>
      'LightGBM: decision trees on price and volume. \"Financial reports\": adds ROE, growth and leverage. DL: a neural network reading 20 sessions of prices. \"News\": also reads headlines.';

  @override
  String get simGuideReadTitle => 'Reading the result';

  @override
  String get simGuideRead =>
      'The amount is what you would gain or lose by following it; stay out or no call gives 0. \"Right\" means it said buy and you profited, or said stay out and the price did not rise. Being right once does not make a signal good.';

  @override
  String get portfolioTitle => 'Virtual portfolio';

  @override
  String get portfolioAdd => 'Record a trade';

  @override
  String get portfolioBuy => 'Buy';

  @override
  String get portfolioSell => 'Sell';

  @override
  String get portfolioValue => 'Current value';

  @override
  String get portfolioPnl => 'Open profit/loss';

  @override
  String get portfolioRealized => 'Realized';

  @override
  String get portfolioEmpty =>
      'No trades yet. Record your first buy to track profit and loss.';

  @override
  String get portfolioQuantityHint => 'Number of shares';

  @override
  String get portfolioPriceHint => 'Price (blank: market price that day)';

  @override
  String get portfolioToday => 'Today';

  @override
  String get portfolioPositions => 'Holdings';

  @override
  String get portfolioTrades => 'Trade history';

  @override
  String portfolioHolding(String quantity, String cost) {
    return '$quantity shares · cost $cost';
  }

  @override
  String get portfolioChart => 'Profit/loss by day';

  @override
  String portfolioLegend(String index) {
    return 'Colored line: portfolio. Gray line: same money in VNINDEX ($index).';
  }

  @override
  String get portfolioNote =>
      'Simulated only, no real orders. Includes a 0.15% fee each way and 0.1% sales tax. Dividends and splits are not included.';

  @override
  String get portfolioDeleteAsk => 'Delete this trade?';

  @override
  String get alertMetricPrice => 'Price';

  @override
  String get alertMetricVolume => 'Volume';

  @override
  String get alertMetricChange => '% change';

  @override
  String get alertMetricRsi => 'RSI';

  @override
  String get alertMetricVolumeRatio => 'Volume / 20-day avg';

  @override
  String get alertMetricMacdUp => 'MACD crosses up';

  @override
  String get alertMetricMacdDown => 'MACD crosses down';

  @override
  String get alertMetricNews => 'New article';

  @override
  String get alertAddCondition => '+ Add condition';

  @override
  String get alertAllHint => 'Alerts only when every condition holds.';

  @override
  String get alertRatioHint => 'Multiple (e.g. 2)';

  @override
  String get newsRelated => 'Related news';

  @override
  String get newsSummary => 'AI summary';

  @override
  String get newsPositive => 'Positive';

  @override
  String get newsNegative => 'Negative';

  @override
  String get newsNeutral => 'Neutral';

  @override
  String get newsAiNote =>
      'AI can be wrong. Read the full article before deciding.';

  @override
  String get assistantTitle => 'Ask AI';

  @override
  String get assistantEntrySubtitle =>
      'Ask about stocks, the market and your virtual portfolio';

  @override
  String get assistantHint => 'Ask about a stock or the market';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantIntro =>
      'The assistant answers only from data in the app.';

  @override
  String get assistantThinking => 'Checking the data…';

  @override
  String get assistantNote =>
      'AI can be wrong. Check it against the source data under each answer. Not investment advice.';

  @override
  String assistantRemaining(int count) {
    return '$count questions left today';
  }

  @override
  String get assistantRetry => 'Ask again';

  @override
  String get assistantSources => 'Source data';

  @override
  String assistantSession(String date) {
    return 'Session $date';
  }

  @override
  String get assistantRank => 'Rank';

  @override
  String assistantBreadth(int up, int down, int flat) {
    return '$up up, $down down, $flat unchanged';
  }

  @override
  String get assistantAskMarket => 'How is the market today?';

  @override
  String get assistantAskCompare => 'Compare FPT and HPG';

  @override
  String get assistantAskPortfolio => 'How is my portfolio doing?';

  @override
  String assistantAskOverview(String symbol) {
    return 'What stands out about $symbol?';
  }

  @override
  String assistantAskRank(String symbol) {
    return 'Why does $symbol have its current rank?';
  }

  @override
  String assistantAskNews(String symbol) {
    return 'Recent news about $symbol';
  }

  @override
  String get assistantAskScreen =>
      'Which stocks have P/E under 10 and ROE above 15%?';

  @override
  String get assistantAskTest => 'Is buying when RSI is below 30 profitable?';

  @override
  String get assistantAskMonth => 'Which months does VNINDEX usually rise?';

  @override
  String assistantAskStreak(String symbol) {
    return 'What usually happens after $symbol falls 5 sessions in a row?';
  }

  @override
  String assistantMoreRows(int count) {
    return 'Only the first $count rows are shown.';
  }

  @override
  String get assistantPeriods =>
      'P/E, ROE, EPS, revenue and profit use the last 4 quarters, or the latest annual report when quarters are missing.';

  @override
  String get assistantSql => 'Show the query';

  @override
  String get assistantNoRows => 'No matching rows.';

  @override
  String get studyScope => 'All liquid HOSE and HNX stocks';

  @override
  String studyRule(String conditions, int sessions) {
    return '$conditions. Buy the next session, hold $sessions sessions.';
  }

  @override
  String get studyTrades => 'Occurrences';

  @override
  String get studyAverage => 'Average return';

  @override
  String get studyAfterCost => 'After fees and tax';

  @override
  String get studyWinRate => 'Share with a gain';

  @override
  String get studyBaseline => 'Buying on any day';

  @override
  String get studyIndex => 'VNINDEX, same periods';

  @override
  String get studyRange => 'Best / worst';

  @override
  String get studyYears => 'Average by year';

  @override
  String get studyVerdictFew => 'Too few cases to conclude';

  @override
  String get studyVerdictNone => 'No clear difference';

  @override
  String get studyVerdictBetter => 'Better than any day';

  @override
  String get studyVerdictWorse => 'Worse than any day';

  @override
  String get studyNote =>
      'Data since 2016, excluding cash dividends and cases that cross a split date. The past does not guarantee the future.';

  @override
  String studyMonth(int month) {
    return 'Month $month';
  }

  @override
  String studyMonthUp(int up, int years) {
    return 'up $up/$years years';
  }

  @override
  String get handbookTitle => 'Beginner’s guide';

  @override
  String get handbookShort => 'Guide';

  @override
  String get handbookIntro =>
      'Never bought a stock? Start with the Basics, about 3 minutes. On other screens, tap (?) for an explanation.';

  @override
  String get handbookBasics => 'Basics';

  @override
  String get handbookPrices => 'Prices and charts';

  @override
  String get handbookValue => 'Is a company expensive?';

  @override
  String get handbookTools => 'Tools in this app';

  @override
  String get hintOpen => 'Explain';

  @override
  String get hintMore => 'Open the full guide';

  @override
  String get rankingShort => 'Ranking';

  @override
  String get backtestShort => 'Backtest';

  @override
  String get chartIndicators => 'Indicators';

  @override
  String get candleOpen => 'Open';

  @override
  String get candleHigh => 'High';

  @override
  String get candleLow => 'Low';

  @override
  String get candleClose => 'Close';

  @override
  String get candleChange => 'Vs previous';

  @override
  String get candleVolume => 'Volume';

  @override
  String get candlePrevious => 'Previous candle';

  @override
  String get candleNext => 'Next candle';

  @override
  String get chartZoomIn => 'Zoom in';

  @override
  String get chartZoomOut => 'Zoom out';

  @override
  String get chartPrice => 'Price chart';

  @override
  String foreignShares(String value) {
    return 'Foreign $value shares';
  }

  @override
  String get termStockTitle => 'Stocks and codes';

  @override
  String get termStockBody =>
      'Buying a stock means owning a small part of a company. Each company has a code, such as FPT or VNM. You gain when the price rises and you sell, or when the company pays dividends. The price can also fall, and you lose money.';

  @override
  String get termExchangeTitle => 'HOSE, HNX, UPCOM';

  @override
  String get termExchangeBody =>
      'The three places stocks trade in Vietnam. HOSE has many large companies and the strictest listing rules. HNX is in the middle. UPCOM is easier to join, moves more, and many of its stocks trade rarely.';

  @override
  String get termMarketIndexTitle => 'VNINDEX and other indexes';

  @override
  String get termMarketIndexBody =>
      'One number showing whether a group of stocks is rising or falling. VNINDEX covers all of HOSE, VN30 covers 30 large stocks. A rising VNINDEX does not mean your stock is rising.';

  @override
  String get termSessionTitle => 'Trading session';

  @override
  String get termSessionBody =>
      'One day the market is open, Monday to Friday, about 9:00 to 15:00 with a lunch break. \"5 sessions\" is 5 trading days, about a week. What you buy today can be sold about 2 sessions later.';

  @override
  String get termVolumeTitle => 'Volume and liquidity';

  @override
  String get termVolumeBody =>
      'Volume is the number of shares traded, liquidity is the money involved. The larger, the easier to buy and sell. Stocks with very low volume can be hard to sell and their price is easy to push around.';

  @override
  String get termRiskTitle => 'Before buying for real';

  @override
  String get termRiskBody =>
      'Use only spare money and never borrow to buy. Do not put everything in one stock. Decide in advance how much loss you can take, and stick to it. Be wary of groups promising sure gains: nobody knows tomorrow’s price.';

  @override
  String get termPriceLimitsTitle => 'Ceiling, floor, reference';

  @override
  String get termPriceLimitsBody =>
      'The reference is the base price of the day, usually the previous close. The ceiling and floor are the highest and lowest prices allowed that day: about 7% on HOSE, 10% on HNX, 15% on UPCOM. Purple is ceiling, blue is floor, yellow is unchanged, green is up, red is down.';

  @override
  String get termCandleTitle => 'Reading a candle chart';

  @override
  String get termCandleBody =>
      'Each candle is a period, such as one day. The body joins the opening and closing price: green closed higher, red closed lower. The thin lines are the highest and lowest prices. The bars below are volume. Tap a candle to see its numbers, tap again to clear.';

  @override
  String get termBreadthTitle => 'Market breadth';

  @override
  String get termBreadthBody =>
      'Counts how many stocks rose, stayed flat and fell. If the index rises while most stocks fall, a few large stocks are usually lifting it and the rest are weaker than it looks.';

  @override
  String get termForeignTitle => 'Foreign investors';

  @override
  String get termForeignBody =>
      '\"Net\" is what they bought minus what they sold: positive means they bought more, negative means they sold more. Many people watch it, but foreign buying does not guarantee a rise.';

  @override
  String get termHeatmapTitle => 'Industries and themes';

  @override
  String get termHeatmapBody =>
      'An industry groups companies in the same business. A theme groups stocks that share one story and may span several industries. The % is the overall move, with heavily traded stocks counting more. The last line shows money traded, then rising and falling stocks. Top gains and Top losses skip groups with almost no trading. Tap a tile to see its stocks.';

  @override
  String get termPeTitle => 'P/E';

  @override
  String get termPeBody =>
      'How many times yearly profit the price is. A P/E of 10 means you pay 10 for every 1 of yearly profit. Low often means cheap, but the company may be in trouble. Compare within the same industry.';

  @override
  String get termPbTitle => 'P/B';

  @override
  String get termPbBody =>
      'How many times net assets per share (assets minus debt) the price is. Below 1 means the price is under book value. Often used for banks.';

  @override
  String get termRoeTitle => 'ROE';

  @override
  String get termRoeBody =>
      'How much yearly profit each 100 of shareholder money earns. ROE of 20% means a profit of 20. Higher is better, but heavy borrowing can also raise it.';

  @override
  String get termEpsTitle => 'EPS';

  @override
  String get termEpsBody =>
      'Yearly profit per share, in dong. EPS rising steadily over the years suggests the business is improving.';

  @override
  String get termBvpsTitle => 'BVPS';

  @override
  String get termBvpsBody =>
      'The company’s net assets per share, its book value. Price divided by BVPS gives P/B.';

  @override
  String get termMarketCapTitle => 'Market cap';

  @override
  String get termMarketCapBody =>
      'Price times the number of shares: what the whole company is worth on the market. Larger companies usually move less. A high share price does not mean a larger company.';

  @override
  String get termDividendTitle => 'Dividends and splits';

  @override
  String get termDividendBody =>
      'A dividend is profit paid to shareholders, in cash or extra shares. On the ex-date the price is usually lowered to match, so a drop that day is not necessarily bad news.';

  @override
  String get termSignalTitle => 'Technical signal';

  @override
  String get termSignalBody =>
      'An automatic reading of recent prices. RSI of 70 or more is overbought, 30 or less is oversold. A price above its 20-session average with rising momentum is an uptrend, the opposite is a downtrend. It describes the past and is not advice.';

  @override
  String get termForecastTitle => 'Price forecast';

  @override
  String get termForecastBody =>
      'A model learns from past prices to guess the next few sessions. \"Confidence\" is its own score: 45% means even the model is unsure. Its error is about the same as guessing no change, so do not trade on this number alone.';

  @override
  String get termRankingTitle => 'Model ranking';

  @override
  String get termRankingBody =>
      'A model scores easily traded stocks and sorts them. ▲ raised the score, ▼ lowered it. DL is a neural network and LightGBM uses decision trees: two ways of scoring. A high rank can still lose money.';

  @override
  String get termPerformanceTitle => 'Return, Sharpe, deepest drop';

  @override
  String get termPerformanceBody =>
      'Return is the average gain per year. Deepest drop is the largest fall from a peak: −52% means 100 million once became 48 million. Sharpe compares gain with risk: above 1 is decent, near 0 or negative is not worth it.';

  @override
  String get termPracticeTitle => 'Practice before real money';

  @override
  String get termPracticeBody =>
      'Practice trade: go back to a past day, pretend to buy and see the result. Virtual portfolio: log pretend trades and follow them at current prices. Backtest: try a trading rule on past prices. None of them use real money.';

  @override
  String get marketLive => 'Trading';

  @override
  String get marketClosed => 'Market closed';

  @override
  String get marketDisconnected => 'Disconnected';

  @override
  String get newsTitle => 'News';

  @override
  String get watchlistLists => 'Lists';

  @override
  String get loginSkip => 'Back to home';

  @override
  String get sessionEndedTitle => 'Your session has ended';

  @override
  String get sessionEndedMessage => 'Sign in to use all features.';

  @override
  String get alertStatusActive => 'Active';

  @override
  String get alertStatusPaused => 'Paused';

  @override
  String get alertStatusTriggered => 'Triggered';

  @override
  String get digestTitle => 'Closing brief';

  @override
  String get digestTerms => 'What do these terms mean?';

  @override
  String get digestMine => 'Your stocks';

  @override
  String get digestMineEmpty =>
      'Follow a stock or add a trade to the virtual portfolio and it will show here.';

  @override
  String get digestTelegram => 'Send to Telegram every session';

  @override
  String get digestTelegramNote =>
      'On trading afternoons you get this brief with your own stocks.';

  @override
  String get digestTelegramUnlinked =>
      'Turned on, but no Telegram is linked yet, so nothing can be sent. After linking, pull down to refresh.';

  @override
  String get digestLink => 'Link Telegram';

  @override
  String get digestGuest =>
      'Sign in to see your own stocks and get this brief on Telegram.';

  @override
  String get digestAiNote =>
      'Written by AI from session data and may be wrong. Not investment advice.';

  @override
  String get digestDataNote =>
      'Built automatically from session data. Not investment advice.';

  @override
  String get reviewTitle => 'AI portfolio review';

  @override
  String get reviewIntro =>
      'See where your money is concentrated, what drags it down, and how it compares with VNINDEX.';

  @override
  String get reviewAsk => 'Review my portfolio';

  @override
  String get reviewNoComment =>
      'AI could not write an explanation right now. The points above are computed by the app and still hold.';

  @override
  String get reviewNote =>
      'The comment is written by AI and may be wrong. Not investment advice.';

  @override
  String reviewSingleStock(String symbol, String pct) {
    return '$symbol makes up $pct% of the portfolio';
  }

  @override
  String reviewIndustry(String name, String pct) {
    return '$name makes up $pct% of the portfolio';
  }

  @override
  String reviewFewStocks(int count) {
    return 'Only $count stocks, so one falling hits the whole portfolio';
  }

  @override
  String reviewSpreadOut(int count) {
    return 'Money is spread over $count industries';
  }

  @override
  String reviewBiggestLoss(String symbol, String pct, String amount) {
    return '$symbol is the biggest loss: −$pct%, $amount';
  }

  @override
  String reviewBiggestGain(String symbol, String pct, String amount) {
    return '$symbol is the biggest gain: +$pct%, $amount';
  }

  @override
  String reviewBeatsIndex(String amount) {
    return '$amount better than the same money in VNINDEX';
  }

  @override
  String reviewTrailsIndex(String amount) {
    return '$amount worse than the same money in VNINDEX';
  }

  @override
  String reviewThinTrading(String symbol) {
    return '$symbol trades very little and may be hard to sell';
  }

  @override
  String get learnTitle => 'Beginner path';

  @override
  String get learnShort => 'Lessons';

  @override
  String get learnIntro =>
      'Six short lessons: read, answer two questions, then try it in the app. No real money.';

  @override
  String get learnAllDone =>
      'You finished all six lessons. Keep practising with the virtual portfolio before using real money.';

  @override
  String learnProgress(int done, int total) {
    return '$done of $total lessons done';
  }

  @override
  String learnLesson(int number) {
    return 'Lesson $number';
  }

  @override
  String get learnHandbook => 'Open the glossary';

  @override
  String get learnDone => 'Done';

  @override
  String get learnTaskLeft => 'Task left';

  @override
  String get learnMinutes => 'About 3 minutes';

  @override
  String get learnRead => 'Read';

  @override
  String get learnQuiz => 'Answer';

  @override
  String get learnTask => 'Try it';

  @override
  String get learnTaskGo => 'Do it now';

  @override
  String get learnTryAgain => 'Not quite, try again.';

  @override
  String get learnNext => 'Next lesson';

  @override
  String get learnFinish => 'Back to lessons';

  @override
  String get lessonBasicsTitle => 'Stocks and the market';

  @override
  String get lessonBasicsTask =>
      'Open VNINDEX to see whether the HOSE exchange went up or down.';

  @override
  String get lessonBasicsQ1 => 'What does buying 100 FPT shares mean?';

  @override
  String get lessonBasicsQ1Why =>
      'Right. You are one of the owners: you share the gains, and the losses when the price falls.';

  @override
  String get lessonBasicsQ1A => 'Lending money to FPT';

  @override
  String get lessonBasicsQ1B => 'Owning a small part of FPT';

  @override
  String get lessonBasicsQ1C => 'Ordering FPT products';

  @override
  String get lessonBasicsQ2 => 'VNINDEX is up 1%. Which is true?';

  @override
  String get lessonBasicsQ2Why =>
      'Right. The index is an overall figure; the stock you hold can still fall.';

  @override
  String get lessonBasicsQ2A => 'Every stock is up 1%';

  @override
  String get lessonBasicsQ2B => 'It will rise again tomorrow';

  @override
  String get lessonBasicsQ2C => 'HOSE rose overall, single stocks may differ';

  @override
  String get lessonPricesTitle => 'Reading prices';

  @override
  String get lessonPricesTask =>
      'Open FPT and find its ceiling, floor and volume.';

  @override
  String get lessonPricesQ1 =>
      'A HOSE stock has a reference price of 50,000 VND. About how high can it go today?';

  @override
  String get lessonPricesQ1Why =>
      'Right. HOSE allows up to 7%: 50,000 + 3,500.';

  @override
  String get lessonPricesQ1A => '53,500 VND';

  @override
  String get lessonPricesQ1B => '55,000 VND';

  @override
  String get lessonPricesQ1C => 'No limit';

  @override
  String get lessonPricesQ2 =>
      'The price jumped but only a few hundred shares traded. What does it tell you?';

  @override
  String get lessonPricesQ2Why =>
      'Right. With few traders one small order moves the price, and you may not find a buyer later.';

  @override
  String get lessonPricesQ2A => 'Many people want to buy';

  @override
  String get lessonPricesQ2B =>
      'Only a few people traded, so the price means little';

  @override
  String get lessonPricesQ2C => 'The company just made a big profit';

  @override
  String get lessonChartTitle => 'Reading candles';

  @override
  String get lessonChartTask =>
      'Open the VNM chart and tap a candle to see that day.';

  @override
  String get lessonChartQ1 => 'What does a green daily candle tell you?';

  @override
  String get lessonChartQ1Why =>
      'Right. The colour describes that day only; it does not predict the next.';

  @override
  String get lessonChartQ1A => 'It closed higher than it opened';

  @override
  String get lessonChartQ1B => 'The price will rise tomorrow';

  @override
  String get lessonChartQ1C => 'Volume was very high that day';

  @override
  String get lessonChartQ2 =>
      'A candle has a very long thin line on top. What happened that day?';

  @override
  String get lessonChartQ2Why =>
      'Right. The tip is the day’s high, while the body stops at the lower close.';

  @override
  String get lessonChartQ2A => 'The price rose until the close';

  @override
  String get lessonChartQ2B => 'Nobody traded';

  @override
  String get lessonChartQ2C =>
      'The price went high, then fell back before the close';

  @override
  String get lessonValueTitle => 'Cheap or expensive';

  @override
  String get lessonValueTask =>
      'Ask the AI assistant: \"Is the P/E of FPT high or low?\"';

  @override
  String get lessonValueQ1 => 'What does a P/E of 10 mean?';

  @override
  String get lessonValueQ1Why =>
      'Right. P/E compares price with profit, so stocks at different prices can be compared.';

  @override
  String get lessonValueQ1A => 'The company earns 10% a year';

  @override
  String get lessonValueQ1B => 'You pay 10 for every 1 of yearly profit';

  @override
  String get lessonValueQ1C => 'The price will rise tenfold';

  @override
  String get lessonValueQ2 =>
      'A stock has a much lower P/E than its industry. So?';

  @override
  String get lessonValueQ2Why =>
      'Right. A low figure is a reason to look closer, not a conclusion.';

  @override
  String get lessonValueQ2A =>
      'It may be cheap, or the company may be in trouble';

  @override
  String get lessonValueQ2B => 'It is surely a bargain';

  @override
  String get lessonValueQ2C => 'It will surely go bankrupt';

  @override
  String get lessonRiskTitle => 'Protect your money first';

  @override
  String get lessonRiskTask =>
      'See how often the forecast is right, and why not to rely on it.';

  @override
  String get lessonRiskQ1 => 'Which one lowers your risk?';

  @override
  String get lessonRiskQ1Why =>
      'Right. If one stock falls hard, the rest cushion you.';

  @override
  String get lessonRiskQ1A => 'Put everything in the safest stock';

  @override
  String get lessonRiskQ1B => 'Borrow to buy more';

  @override
  String get lessonRiskQ1C => 'Spread money over several stocks and industries';

  @override
  String get lessonRiskQ2 =>
      'A chat group promises a sure 30% a month. What do you think?';

  @override
  String get lessonRiskQ2Why =>
      'Right. Higher returns always come with higher risk.';

  @override
  String get lessonRiskQ2A => 'A scam sign: nobody knows prices for sure';

  @override
  String get lessonRiskQ2B => 'A rare chance, join early';

  @override
  String get lessonRiskQ2C => 'Safe if many people joined';

  @override
  String get lessonPracticeTitle => 'Practise trading';

  @override
  String get lessonPracticeTask =>
      'Record your first purchase in the virtual portfolio. The lesson is done once it has a trade.';

  @override
  String get lessonPracticeQ1 =>
      'How much real money does a virtual purchase cost?';

  @override
  String get lessonPracticeQ1Why =>
      'Right. It is a simulation to practise and to see how you react to losses.';

  @override
  String get lessonPracticeQ1A => 'The share price';

  @override
  String get lessonPracticeQ1B => 'Only the 0.15% fee';

  @override
  String get lessonPracticeQ1C => 'Nothing';

  @override
  String get lessonPracticeQ2 =>
      'Your portfolio gained 5% while VNINDEX rose 12%. What does it mean?';

  @override
  String get lessonPracticeQ2Why =>
      'Right. Comparing with VNINDEX shows whether you chose well or the whole market rose.';

  @override
  String get lessonPracticeQ2A => 'You picked stocks very well';

  @override
  String get lessonPracticeQ2B => 'A gain, but below the market';

  @override
  String get lessonPracticeQ2C => 'VNINDEX is wrong';

  @override
  String calendarYearData(int year) {
    return 'Economic data for Q4 and full year $year';
  }

  @override
  String calendarQuarterData(String quarter, int year) {
    return 'Economic data for Q$quarter $year';
  }

  @override
  String calendarMonthData(int month, int year) {
    return 'Economic data for $month/$year';
  }

  @override
  String get calendarIntro =>
      'On this day the statistics office publishes the data below. Tap a group to see everything in it, then a line to see its figures.';

  @override
  String get calendarGrowth => 'Economic growth';

  @override
  String get calendarGrowthWhy =>
      'How fast the economy is growing. Fast growth usually helps companies.';

  @override
  String get calendarPrices => 'Prices and exchange rate';

  @override
  String get calendarPricesWhy =>
      'Fast-rising prices can push interest rates up, which usually makes stocks less attractive.';

  @override
  String get calendarInvestment => 'Investment and budget';

  @override
  String get calendarInvestmentWhy =>
      'Money spent on building and expanding. Matters for construction, materials and industrial parks.';

  @override
  String get calendarJobs => 'Jobs and population';

  @override
  String get calendarJobsWhy =>
      'When more people have work and incomes rise, spending usually rises.';

  @override
  String get calendarTrade => 'Exports and imports';

  @override
  String get calendarTradeWhy =>
      'Goods sold to and bought from abroad. Matters for seafood, textiles, wood and ports.';

  @override
  String get calendarConsumption => 'Shopping and travel';

  @override
  String get calendarConsumptionWhy =>
      'How much people spend. Matters for retail, tourism and airlines.';

  @override
  String get calendarProduction => 'Production';

  @override
  String get calendarProductionWhy =>
      'How much factories and farms make. Matters for steel, power, chemicals and farm goods.';

  @override
  String get calendarOther => 'Other data';

  @override
  String get calendarOtherWhy => 'Everything else published on the same day.';

  @override
  String themeSource(String name) {
    return 'Source: $name';
  }

  @override
  String get themesTitle => 'Market themes';

  @override
  String get themeNew => 'Add theme';

  @override
  String get themeEdit => 'Edit theme';

  @override
  String get themeName => 'Theme name';

  @override
  String get themeNameHint => 'e.g. Industrial parks';

  @override
  String get themeSourceName => 'Source and date';

  @override
  String get themeSourceNameHint => 'e.g. Mirae Asset, 7/2026';

  @override
  String get themeSourceLink => 'Link to the original';

  @override
  String themeSymbols(int count) {
    return 'Symbols ($count), tap one to remove it';
  }

  @override
  String get themeSymbolsHint => 'Type or paste symbols';

  @override
  String get themeAddSymbol => 'Add';

  @override
  String themeRemoveSymbol(String code) {
    return 'Remove $code';
  }

  @override
  String get themeDelete => 'Delete this theme';

  @override
  String themeDeleteTitle(String name) {
    return 'Delete theme \"$name\"?';
  }

  @override
  String get themeDeleteBody =>
      'The theme disappears for every user. The stocks themselves are not affected. This cannot be undone.';

  @override
  String get economyTitle => 'Key figures';

  @override
  String get economyUnit => 'Versus a year earlier';

  @override
  String get economyThis => 'This period';

  @override
  String get economyPrevious => 'Previous';

  @override
  String get economyPending => 'Not yet out';

  @override
  String get economyNote =>
      'First figures from the National Statistics Office report; they may be revised later. Tap a row to see the original sentence.';

  @override
  String economyQuote(String quote) {
    return 'The report says: “$quote”';
  }

  @override
  String economyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'GDP': 'GDP growth (quarter)',
      'CPI': 'Inflation (CPI)',
      'INDUSTRY': 'Industrial output, year to date',
      'RETAIL': 'Retail and services',
      'EXPORT': 'Exports',
      'TRADE_BALANCE': 'Trade balance',
      'other': 'Other figure',
    });
    return '$_temp0';
  }

  @override
  String economySurplus(String value) {
    return 'Surplus \$${value}bn';
  }

  @override
  String economyDeficit(String value) {
    return 'Deficit \$${value}bn';
  }

  @override
  String get examIntro =>
      'The AI learned only from data up to the end of 2025, then predicted each 2026 session it had never seen. Here is how it scored.';

  @override
  String examHorizon(int count) {
    return 'After $count sessions';
  }

  @override
  String examHeadline(int hits) {
    return 'Right direction $hits times out of 100';
  }

  @override
  String get examAi => 'AI';

  @override
  String get examAlwaysFlat => 'Always saying “flat”';

  @override
  String get examRandom => 'Random guess';

  @override
  String examBasis(String count) {
    return 'Based on $count predictions. These were scored afterwards; they were not published in advance.';
  }

  @override
  String get examCallsTitle => 'What happened when the AI said…';

  @override
  String get examCallsNote => 'Each bar shows where the price really went.';

  @override
  String get examUp => 'Up';

  @override
  String get examFlat => 'Flat';

  @override
  String get examDown => 'Down';

  @override
  String examCall(String said, int hits) {
    return 'AI said “$said”: right $hits times out of 100';
  }

  @override
  String examCallDetail(int up, int flat, int down) {
    return 'Actually up $up%, flat $flat%, down $down%';
  }

  @override
  String get examPriceTitle => 'Predicting the price';

  @override
  String examPrice(String ai, String naive) {
    return 'The AI price is off by $ai% on average. Simply using today’s price is off by $naive%.';
  }

  @override
  String get examPriceSame =>
      'The two are about equal: do not rely on the exact price the AI gives.';

  @override
  String get examPriceBetter => 'The AI price is closer.';

  @override
  String get examPriceWorse => 'The AI price is worse; do not rely on it.';

  @override
  String get examRankingTitle => 'What if you bought the AI ranking';

  @override
  String examRanking(String ai, String index) {
    return 'Simulated since the start of 2026: AI portfolio $ai, VNINDEX $index.';
  }

  @override
  String get examRankingNote =>
      'This is a simulation, not real money. Past results do not guarantee the future.';

  @override
  String get examOpenRanking => 'Open the ranking ▸';

  @override
  String get accuracyBacktestTitle => '2021–2025 test results';

  @override
  String get econItemScreen => 'Figure details';

  @override
  String econItemPending(String date, String period) {
    return 'This period is not out yet; it is due on $date. Below are the latest figures available, for $period.';
  }

  @override
  String econItemReleased(String period, String date) {
    return 'Figures for $period, released on $date';
  }

  @override
  String get econItemReport => 'The report says';

  @override
  String get econItemNote =>
      'A + or − is the change against the period named in the column header. Preliminary and estimated figures may be revised later. Source: National Statistics Office.';

  @override
  String get econItemNone =>
      'The statistics office\'s regular report does not include this figure. It is published in a separate document the app cannot read yet.';

  @override
  String econItemOpen(String period) {
    return 'Open the $period report on the statistics office site';
  }

  @override
  String econPeriodMonth(int month, String year) {
    return '$month/$year';
  }

  @override
  String econPeriodQuarter(String quarter, String year) {
    return 'Q$quarter $year';
  }

  @override
  String devicesPlace(String place) {
    return 'Location: $place (estimated from the network)';
  }

  @override
  String get devicesNoPlace => 'Location unknown';

  @override
  String get plansTitle => 'Plans';

  @override
  String get planYours => 'Your plan';

  @override
  String get planStaff => 'Admin, no limits';

  @override
  String planUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String planTrialUntil(String date) {
    return 'Trial until $date';
  }

  @override
  String planPending(String plan, String duration) {
    return 'Waiting for payment: $plan, $duration';
  }

  @override
  String get planInUse => 'Current';

  @override
  String get planSubscribe => 'Subscribe';

  @override
  String get planRenew => 'Renew';

  @override
  String planTryDays(int days) {
    return 'Try for $days days';
  }

  @override
  String planTrialStarted(int days) {
    return 'Your $days-day trial starts now.';
  }

  @override
  String get planRequested =>
      'Request sent. You will get an email once an admin approves it, and the plan starts right away.';

  @override
  String get planCancelled => 'Request cancelled.';

  @override
  String get planPaymentNote =>
      'Pay by bank transfer and the plan starts as soon as the money arrives. Renewing early adds to the days you have left.';

  @override
  String get payTitle => 'Payment';

  @override
  String payOpen(String amount) {
    return 'Pay $amount';
  }

  @override
  String get payHint =>
      'Scan with your banking app. If it is on this phone, take a screenshot and pick it there, or copy the details below.';

  @override
  String get payBank => 'Bank';

  @override
  String get payAccount => 'Account number';

  @override
  String get payHolder => 'Account holder';

  @override
  String get payAmount => 'Amount';

  @override
  String get payContent => 'Message';

  @override
  String payCopy(String field) {
    return 'Copy $field';
  }

  @override
  String get payWaiting =>
      'Waiting for the money. You can close this; the plan will still start.';

  @override
  String payShort(String paid, String left) {
    return 'Received $paid, $left to go.';
  }

  @override
  String payDone(String plan, String date) {
    return 'Payment received. $plan runs until $date.';
  }

  @override
  String get payClosed =>
      'This order is closed. If you already paid, please contact an admin.';

  @override
  String get payQrFailed => 'The QR code did not load. Use the details below.';

  @override
  String get payCheck => 'I have paid';

  @override
  String payCheckIn(String time) {
    return 'Available in $time';
  }

  @override
  String get payCheckAgain => 'Check again';

  @override
  String get payReported =>
      'No money seen yet. An admin has been told to check; do not pay again.';

  @override
  String get planSeeAll => 'See plans';

  @override
  String get planLimitTitle => 'Upgrade needed';

  @override
  String get planSeeDetail => 'See details';

  @override
  String get planSeeTerms => 'See durations';

  @override
  String get planFree => 'Free';

  @override
  String planFromPerDay(String price) {
    return 'From $price/day';
  }

  @override
  String planPerDay(String price) {
    return '$price/day';
  }

  @override
  String get planChooseTerm => 'Choose a duration';

  @override
  String planSaving(int percent) {
    return '$percent% less per day';
  }

  @override
  String get planNotSold => 'This plan is not on sale right now';

  @override
  String planMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String planYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String planDays(int count) {
    return '$count days';
  }

  @override
  String get planUnlimited => 'Unlimited';

  @override
  String get planHistoryAll => 'All';

  @override
  String get planLimitHistory => 'Price history';

  @override
  String get planLimitIndicators => 'Indicators at once';

  @override
  String get planLimitWatchlist => 'Watched symbols';

  @override
  String get planLimitAlerts => 'Active alerts';

  @override
  String get planLimitRepeat => 'Alerts repeat after';

  @override
  String get planLimitAssistant => 'AI questions a day';

  @override
  String get planFeatureRanking => 'Stock ranking';

  @override
  String get planFeatureForecast => 'Price forecast';

  @override
  String get planFeatureBacktest => 'Backtesting';

  @override
  String get alertRepeat => 'Repeat while the conditions still hold';

  @override
  String get alertRepeatOnce => 'Once';

  @override
  String alertRepeatHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String alertRepeatsEvery(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'repeats after $_temp0';
  }
}
