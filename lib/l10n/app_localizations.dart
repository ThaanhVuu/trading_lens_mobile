import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalCupertinoLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalCupertinoLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Email is invalid'**
  String get errorEmailInvalid;

  /// No description provided for @loginErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginErrorTitle;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get empty;

  /// No description provided for @disclaimerReferenceOnly.
  ///
  /// In en, this message translates to:
  /// **'For reference only, not investment advice.'**
  String get disclaimerReferenceOnly;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with small steps'**
  String get onboardingSavingsTitle;

  /// No description provided for @onboardingSavingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Every small saving today builds the foundation for your biggest goals.'**
  String get onboardingSavingsDescription;

  /// No description provided for @onboardingGrowthTitle.
  ///
  /// In en, this message translates to:
  /// **'Let your wealth grow'**
  String get onboardingGrowthTitle;

  /// No description provided for @onboardingGrowthDescription.
  ///
  /// In en, this message translates to:
  /// **'Patience and discipline help your capital develop step by step.'**
  String get onboardingGrowthDescription;

  /// No description provided for @onboardingInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Understand the market'**
  String get onboardingInsightsTitle;

  /// No description provided for @onboardingInsightsDescription.
  ///
  /// In en, this message translates to:
  /// **'Clear charts and data help you make well-informed decisions.'**
  String get onboardingInsightsDescription;

  /// No description provided for @onboardingMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Everything in your hand'**
  String get onboardingMobileTitle;

  /// No description provided for @onboardingMobileDescription.
  ///
  /// In en, this message translates to:
  /// **'Track your portfolio and price moves anytime, anywhere, right on your phone.'**
  String get onboardingMobileDescription;

  /// No description provided for @onboardingRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy rewards, keep your wallet tidy'**
  String get onboardingRewardsTitle;

  /// No description provided for @onboardingRewardsDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive gifts and bonuses from Byte Trading, with all your assets in one secure wallet.'**
  String get onboardingRewardsDescription;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with username or email'**
  String get loginHint;

  /// No description provided for @loginUsernameTextFieldPlaceHolder.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get loginUsernameTextFieldPlaceHolder;

  /// No description provided for @loginPasswordTextFieldPlaceHolder.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordTextFieldPlaceHolder;

  /// No description provided for @loginTextButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTextButton;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Bad credentials'**
  String get loginInvalidCredentials;

  /// No description provided for @authForgetPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgetPassword;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to receive an OTP'**
  String get authRegisterHint;

  /// No description provided for @authUsernamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsernamePlaceholder;

  /// No description provided for @authEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailPlaceholder;

  /// No description provided for @authOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get authOtpTitle;

  /// No description provided for @authOtpPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP code'**
  String get authOtpPlaceholder;

  /// No description provided for @authResendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendOtp;

  /// No description provided for @authResendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authResendOtpIn(int seconds);

  /// No description provided for @authOtpResent.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent.'**
  String get authOtpResent;

  /// No description provided for @newsOpenOriginal.
  ///
  /// In en, this message translates to:
  /// **'View original page'**
  String get newsOpenOriginal;

  /// No description provided for @symbolSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching symbol.'**
  String get symbolSearchEmpty;

  /// No description provided for @calendarDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String calendarDaysLeft(int days);

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get calendarToday;

  /// No description provided for @calendarReleased.
  ///
  /// In en, this message translates to:
  /// **'released'**
  String get calendarReleased;

  /// No description provided for @calendarItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} releases on this day'**
  String calendarItemCount(int count);

  /// No description provided for @calendarNoItems.
  ///
  /// In en, this message translates to:
  /// **'Could not extract the release list for this day.'**
  String get calendarNoItems;

  /// No description provided for @calendarOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open source document (PDF)'**
  String get calendarOpenSource;

  /// No description provided for @adminSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get adminSystemTitle;

  /// No description provided for @adminSystemDisk.
  ///
  /// In en, this message translates to:
  /// **'Disk'**
  String get adminSystemDisk;

  /// No description provided for @adminSystemUptime.
  ///
  /// In en, this message translates to:
  /// **'Up {days}d {hours}h'**
  String adminSystemUptime(int days, int hours);

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get newsEmpty;

  /// No description provided for @newsLoadMoreRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load, tap to retry'**
  String get newsLoadMoreRetry;

  /// No description provided for @authConfirmOtp.
  ///
  /// In en, this message translates to:
  /// **'Confirm OTP'**
  String get authConfirmOtp;

  /// No description provided for @authSelectAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get authSelectAccountTitle;

  /// No description provided for @authSelectAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Multiple accounts match this email'**
  String get authSelectAccountHint;

  /// No description provided for @authDeviceOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify new device'**
  String get authDeviceOtpTitle;

  /// No description provided for @authDeviceOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP sent to your email to trust this device'**
  String get authDeviceOtpHint;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get devicesTitle;

  /// No description provided for @devicesCurrent.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get devicesCurrent;

  /// No description provided for @devicesUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get devicesUnknown;

  /// No description provided for @devicesLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last active {time}'**
  String devicesLastSeen(String time);

  /// No description provided for @devicesRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device?'**
  String get devicesRevokeTitle;

  /// No description provided for @devicesRevokeMessage.
  ///
  /// In en, this message translates to:
  /// **'The next sign-in on it will ask for an OTP.'**
  String get devicesRevokeMessage;

  /// No description provided for @devicesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get devicesCancel;

  /// No description provided for @devicesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get devicesRetry;

  /// No description provided for @devicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your devices.'**
  String get devicesLoadFailed;

  /// No description provided for @devicesRevokeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out the device.'**
  String get devicesRevokeFailed;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authLogout;

  /// No description provided for @authLogoutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices'**
  String get authLogoutAll;

  /// No description provided for @authGuestPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save watchlists and price alerts.'**
  String get authGuestPrompt;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabHome;

  /// No description provided for @tabMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get tabMarket;

  /// No description provided for @tabWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get tabWatchlist;

  /// No description provided for @tabPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get tabPortfolio;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get tabAdminDashboard;

  /// No description provided for @tabAdminSync.
  ///
  /// In en, this message translates to:
  /// **'Market Sync'**
  String get tabAdminSync;

  /// No description provided for @tabAdminIam.
  ///
  /// In en, this message translates to:
  /// **'IAM & Users'**
  String get tabAdminIam;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System health, data sync & IAM overview'**
  String get adminDashboardSubtitle;

  /// No description provided for @adminDashboardSystemHealth.
  ///
  /// In en, this message translates to:
  /// **'System & Auth Health'**
  String get adminDashboardSystemHealth;

  /// No description provided for @adminDashboardSyncHealth.
  ///
  /// In en, this message translates to:
  /// **'Sync Pipeline (13 Jobs)'**
  String get adminDashboardSyncHealth;

  /// No description provided for @adminDashboardIamHealth.
  ///
  /// In en, this message translates to:
  /// **'IAM Hierarchy & Users'**
  String get adminDashboardIamHealth;

  /// No description provided for @adminDashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get adminDashboardQuickActions;

  /// No description provided for @adminDashboardRecentRuns.
  ///
  /// In en, this message translates to:
  /// **'Recent Sync Activity & Alerts'**
  String get adminDashboardRecentRuns;

  /// No description provided for @adminDashboardRecentUsers.
  ///
  /// In en, this message translates to:
  /// **'Recently Updated Users'**
  String get adminDashboardRecentUsers;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get profileThemeSystem;

  /// No description provided for @profileAdminConsole.
  ///
  /// In en, this message translates to:
  /// **'Admin Console'**
  String get profileAdminConsole;

  /// No description provided for @profileBackToInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor App'**
  String get profileBackToInvestor;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Market Overview'**
  String get overviewTitle;

  /// No description provided for @overviewBreadth.
  ///
  /// In en, this message translates to:
  /// **'Market breadth'**
  String get overviewBreadth;

  /// No description provided for @overviewLiquidity.
  ///
  /// In en, this message translates to:
  /// **'Liquidity'**
  String get overviewLiquidity;

  /// No description provided for @overviewForeignFlow.
  ///
  /// In en, this message translates to:
  /// **'Foreign flow'**
  String get overviewForeignFlow;

  /// No description provided for @overviewIndustries.
  ///
  /// In en, this message translates to:
  /// **'Industry performance'**
  String get overviewIndustries;

  /// No description provided for @overviewHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Sector heatmap'**
  String get overviewHeatmap;

  /// No description provided for @overviewNews.
  ///
  /// In en, this message translates to:
  /// **'Business news'**
  String get overviewNews;

  /// No description provided for @overviewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Economic calendar'**
  String get overviewCalendar;

  /// No description provided for @overviewTopGainers.
  ///
  /// In en, this message translates to:
  /// **'Top gainers'**
  String get overviewTopGainers;

  /// No description provided for @overviewTopGainersShort.
  ///
  /// In en, this message translates to:
  /// **'Gainers'**
  String get overviewTopGainersShort;

  /// No description provided for @overviewTopLosers.
  ///
  /// In en, this message translates to:
  /// **'Top losers'**
  String get overviewTopLosers;

  /// No description provided for @overviewTopLosersShort.
  ///
  /// In en, this message translates to:
  /// **'Losers'**
  String get overviewTopLosersShort;

  /// No description provided for @overviewMostActive.
  ///
  /// In en, this message translates to:
  /// **'Most active'**
  String get overviewMostActive;

  /// No description provided for @overviewMostActiveShort.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get overviewMostActiveShort;

  /// No description provided for @marketTitle.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketTitle;

  /// No description provided for @marketTabBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get marketTabBoard;

  /// No description provided for @marketTabIndexes.
  ///
  /// In en, this message translates to:
  /// **'Indexes & Groups'**
  String get marketTabIndexes;

  /// No description provided for @marketTabScreener.
  ///
  /// In en, this message translates to:
  /// **'Screener'**
  String get marketTabScreener;

  /// No description provided for @marketTabCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get marketTabCrypto;

  /// No description provided for @marketSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search symbol, company, index...'**
  String get marketSearchHint;

  /// No description provided for @marketFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get marketFilter;

  /// No description provided for @marketIndexes.
  ///
  /// In en, this message translates to:
  /// **'Market indexes'**
  String get marketIndexes;

  /// No description provided for @marketGroups.
  ///
  /// In en, this message translates to:
  /// **'Industries & themes'**
  String get marketGroups;

  /// No description provided for @stockDetailValuation.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get stockDetailValuation;

  /// No description provided for @stockDetailStatements.
  ///
  /// In en, this message translates to:
  /// **'Financials'**
  String get stockDetailStatements;

  /// No description provided for @stockDetailEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get stockDetailEvents;

  /// No description provided for @stockDetailSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get stockDetailSessions;

  /// No description provided for @stockDetailBacktest.
  ///
  /// In en, this message translates to:
  /// **'Backtest'**
  String get stockDetailBacktest;

  /// No description provided for @stockDetailReplay.
  ///
  /// In en, this message translates to:
  /// **'Bar Replay'**
  String get stockDetailReplay;

  /// No description provided for @stockDetailWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get stockDetailWatch;

  /// No description provided for @stockDetailAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get stockDetailAlert;

  /// No description provided for @watchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Watchlists'**
  String get watchlistTitle;

  /// No description provided for @watchlistCreate.
  ///
  /// In en, this message translates to:
  /// **'New watchlist'**
  String get watchlistCreate;

  /// No description provided for @watchlistNameHint.
  ///
  /// In en, this message translates to:
  /// **'Watchlist name'**
  String get watchlistNameHint;

  /// No description provided for @watchlistAlerts.
  ///
  /// In en, this message translates to:
  /// **'Price alerts'**
  String get watchlistAlerts;

  /// No description provided for @alertCreate.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get alertCreate;

  /// No description provided for @alertEvaluate.
  ///
  /// In en, this message translates to:
  /// **'Evaluate now'**
  String get alertEvaluate;

  /// No description provided for @alertTelegram.
  ///
  /// In en, this message translates to:
  /// **'Get via Telegram'**
  String get alertTelegram;

  /// No description provided for @alertHistory.
  ///
  /// In en, this message translates to:
  /// **'Triggered history'**
  String get alertHistory;

  /// No description provided for @adminSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Market Sync'**
  String get adminSyncTitle;

  /// No description provided for @adminSyncRunEod.
  ///
  /// In en, this message translates to:
  /// **'Run EOD batch'**
  String get adminSyncRunEod;

  /// No description provided for @adminSyncRunMinutes.
  ///
  /// In en, this message translates to:
  /// **'Run Minutes'**
  String get adminSyncRunMinutes;

  /// No description provided for @adminSyncRunReference.
  ///
  /// In en, this message translates to:
  /// **'Run Reference'**
  String get adminSyncRunReference;

  /// No description provided for @adminSyncRunNews.
  ///
  /// In en, this message translates to:
  /// **'Sync News'**
  String get adminSyncRunNews;

  /// No description provided for @adminSyncStop.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop'**
  String get adminSyncStop;

  /// No description provided for @adminSyncHistory.
  ///
  /// In en, this message translates to:
  /// **'Run history'**
  String get adminSyncHistory;

  /// No description provided for @adminIamTitle.
  ///
  /// In en, this message translates to:
  /// **'IAM & Users'**
  String get adminIamTitle;

  /// No description provided for @adminIamGroupsTab.
  ///
  /// In en, this message translates to:
  /// **'Permission tree'**
  String get adminIamGroupsTab;

  /// No description provided for @adminIamUsersTab.
  ///
  /// In en, this message translates to:
  /// **'Managed users'**
  String get adminIamUsersTab;

  /// No description provided for @adminIamYourGroup.
  ///
  /// In en, this message translates to:
  /// **'Your group'**
  String get adminIamYourGroup;

  /// No description provided for @adminIamAddChild.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get adminIamAddChild;

  /// Translated error messages keyed by backend error code.
  ///
  /// In en, this message translates to:
  /// **'{code, select, auth_invalid_credentials{Incorrect username, email or password.} auth_dpop_proof_required{Device verification failed. Please try again.} common_required{Some required information is missing. Please try again.} common_not_found{Requested data was not found.} common_forbidden{You do not have permission for this action.} common_unauthorized{Your session expired. Please sign in again.} common_conflict{Data conflict occurred. Please refresh and try again.} network{Unable to connect. Please check your connection and try again.} permission_code_invalid{Use MODULE_RESOURCE_ACTION for the permission code.} permission_code_too_long{The permission code is too long.} permission_group_family_tree_invalid{The parent must be the last group in the ancestor list.} permission_group_not_a_subset{You can only assign permissions held by the parent group.} permission_group_expired{This permission group has expired.} permission_group_parent_null{Select a parent group.} permission_group_parent_locked{The parent group is locked.} user_email_empty{Enter your email address.} user_email_invalid{Enter a valid email address.} user_email_immutable{Email cannot be changed while unique emails are required.} user_email_existed{This email address is already registered.} user_username_empty{Enter your username.} user_username_invalid{Use 3–50 letters, digits, dots, underscores or hyphens for your username.} user_username_existed{This username is already taken.} user_password_invalid{Use 8–72 characters including uppercase and lowercase letters, a number and a special character.} auth_otp_format{Enter the six-digit code.} auth_otp_invalid{Incorrect code. Please try again.} auth_otp_expired{This code has expired or is no longer valid. Request a new code.} auth_otp_attempts_exceeded{Too many incorrect attempts. Request a new code.} auth_selection_invalid{The account selection is no longer valid. Sign in again.} auth_session_invalid{Your session is no longer valid. Sign in again.} common_too_many_requests{Too many requests. Please wait before trying again.} common_validation_failed{Check the information you entered and try again.} common_conflict_detail{This information is already in use.} common_bad_request{Check the information you entered and try again.} common_internal_error{Server error. Please try again later.} common_service_unavailable{The service is temporarily unavailable.} common_stale_data{Data has changed. Refresh and try again.} other{Something went wrong. Please try again.}}'**
  String apiError(String code);

  /// No description provided for @rankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock ranking'**
  String get rankingTitle;

  /// No description provided for @rankingEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stocks the models rank highest'**
  String get rankingEntrySubtitle;

  /// No description provided for @rankingPicksTab.
  ///
  /// In en, this message translates to:
  /// **'Top picks'**
  String get rankingPicksTab;

  /// No description provided for @rankingJournalTab.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get rankingJournalTab;

  /// No description provided for @rankingWatchlistTab.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get rankingWatchlistTab;

  /// No description provided for @rankingPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary model'**
  String get rankingPrimary;

  /// No description provided for @rankingBacktest.
  ///
  /// In en, this message translates to:
  /// **'Backtest 2021-2025'**
  String get rankingBacktest;

  /// No description provided for @rankingTest2026.
  ///
  /// In en, this message translates to:
  /// **'2026 holdout'**
  String get rankingTest2026;

  /// No description provided for @rankingReturn.
  ///
  /// In en, this message translates to:
  /// **'Return/yr'**
  String get rankingReturn;

  /// No description provided for @rankingSharpe.
  ///
  /// In en, this message translates to:
  /// **'Sharpe'**
  String get rankingSharpe;

  /// No description provided for @rankingDrawdown.
  ///
  /// In en, this message translates to:
  /// **'Max drawdown'**
  String get rankingDrawdown;

  /// No description provided for @rankingChartLegend.
  ///
  /// In en, this message translates to:
  /// **'Colored: model. Grey: VNINDEX. Simulated 2026.'**
  String get rankingChartLegend;

  /// No description provided for @rankingBearish.
  ///
  /// In en, this message translates to:
  /// **'VNINDEX is below its 50-day average. Top-ranked stocks can still lose money.'**
  String get rankingBearish;

  /// No description provided for @rankingDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Experimental model, not investment advice. The primary model made no profit in 2026.'**
  String get rankingDisclaimer;

  /// No description provided for @rankingSession.
  ///
  /// In en, this message translates to:
  /// **'Session {date}'**
  String rankingSession(String date);

  /// No description provided for @rankingSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Send to Telegram'**
  String get rankingSubscribe;

  /// No description provided for @rankingSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Sending to Telegram. Tap to stop.'**
  String get rankingSubscribed;

  /// No description provided for @rankingJournalSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} settled predictions: average {average}%, VNINDEX {index}%'**
  String rankingJournalSummary(String count, String average, String index);

  /// No description provided for @rankingJournalPending.
  ///
  /// In en, this message translates to:
  /// **'Results appear after 5 sessions.'**
  String get rankingJournalPending;

  /// No description provided for @rankingPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get rankingPending;

  /// No description provided for @rankingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ranking data yet.'**
  String get rankingEmpty;

  /// No description provided for @rankingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see scores for your watchlist.'**
  String get rankingSignIn;

  /// No description provided for @rankingWatchlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty.'**
  String get rankingWatchlistEmpty;

  /// No description provided for @rankingNotScored.
  ///
  /// In en, this message translates to:
  /// **'Too illiquid to score'**
  String get rankingNotScored;

  /// No description provided for @rankingPosition.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}/{total}'**
  String rankingPosition(String rank, String total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
