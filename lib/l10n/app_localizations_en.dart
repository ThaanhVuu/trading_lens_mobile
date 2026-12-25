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
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingSavingsTitle => 'Start with small steps';

  @override
  String get onboardingSavingsDescription =>
      'Every small saving today builds the foundation for your biggest goals.';

  @override
  String get onboardingGrowthTitle => 'Let your wealth grow';

  @override
  String get onboardingGrowthDescription =>
      'Patience and discipline help your capital develop step by step.';

  @override
  String get onboardingInsightsTitle => 'Understand the market';

  @override
  String get onboardingInsightsDescription =>
      'Clear charts and data help you make well-informed decisions.';

  @override
  String get onboardingMobileTitle => 'Everything in your hand';

  @override
  String get onboardingMobileDescription =>
      'Track your portfolio and price moves anytime, anywhere, right on your phone.';

  @override
  String get onboardingRewardsTitle => 'Enjoy rewards, keep your wallet tidy';

  @override
  String get onboardingRewardsDescription =>
      'Receive gifts and bonuses from Byte Trading, with all your assets in one secure wallet.';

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
  String get devicesRevokeFailed => 'Could not sign out the device.';

  @override
  String get authLogout => 'Sign out';

  @override
  String get authLogoutAll => 'Sign out all devices';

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
  String get profileAppearance => 'Appearance';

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
  String get overviewIndustries => 'Industry performance';

  @override
  String get overviewHeatmap => 'Sector heatmap';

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
  String get adminSyncRunEod => 'Run EOD batch';

  @override
  String get adminSyncRunMinutes => 'Run Minutes';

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
  String apiError(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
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
      'user_email_empty': 'Enter your email address.',
      'user_email_invalid': 'Enter a valid email address.',
      'user_email_immutable':
          'Email cannot be changed while unique emails are required.',
      'user_email_existed': 'This email address is already registered.',
      'user_username_empty': 'Enter your username.',
      'user_username_invalid': 'Use 3–50 letters, digits, dots, underscores or hyphens for your username.',
      'user_username_existed': 'This username is already taken.',
      'user_password_invalid': 'Use 8–72 characters including uppercase and lowercase letters, a number and a special character.',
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
}
