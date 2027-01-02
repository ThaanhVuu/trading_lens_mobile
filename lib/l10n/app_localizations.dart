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

  /// No description provided for @authGuestPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Sign in to practise trading and see your results.'**
  String get authGuestPortfolio;

  /// No description provided for @authGuestAssistant.
  ///
  /// In en, this message translates to:
  /// **'Sign in to ask AI about the market and any stock.'**
  String get authGuestAssistant;

  /// No description provided for @authGuestAlert.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create price alerts.'**
  String get authGuestAlert;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @tabNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get tabNews;

  /// No description provided for @tabWatch.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get tabWatch;

  /// No description provided for @tabAdminHome.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabAdminHome;

  /// No description provided for @tabAdminData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get tabAdminData;

  /// No description provided for @tabAdminAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get tabAdminAccess;

  /// No description provided for @tabAdminExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get tabAdminExit;

  /// No description provided for @watchlistRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {code} from \"{list}\"?'**
  String watchlistRemoveAsk(String code, String list);

  /// No description provided for @watchlistRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get watchlistRemove;

  /// No description provided for @watchlistDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its {count} symbols will be deleted.'**
  String watchlistDeleteAsk(String name, int count);

  /// No description provided for @watchlistDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this list?'**
  String get watchlistDeleteTitle;

  /// No description provided for @alertDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete the {code} alert?'**
  String alertDeleteAsk(String code);

  /// No description provided for @pickerAdded.
  ///
  /// In en, this message translates to:
  /// **'Added, tap to remove'**
  String get pickerAdded;

  /// No description provided for @watchStarOn.
  ///
  /// In en, this message translates to:
  /// **'In your watchlist'**
  String get watchStarOn;

  /// No description provided for @stockDetailChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get stockDetailChart;

  /// No description provided for @netShares.
  ///
  /// In en, this message translates to:
  /// **'Net {value} shares'**
  String netShares(String value);

  /// No description provided for @rankingAbout.
  ///
  /// In en, this message translates to:
  /// **'How this model performs'**
  String get rankingAbout;

  /// No description provided for @digestTelegramUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not check Telegram. Pull down to try again.'**
  String get digestTelegramUnknown;

  /// No description provided for @digestMineFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your stocks. Pull down to try again.'**
  String get digestMineFailed;

  /// No description provided for @overviewMineAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get overviewMineAll;

  /// No description provided for @onboardingMarketTitle.
  ///
  /// In en, this message translates to:
  /// **'The whole market on one screen'**
  String get onboardingMarketTitle;

  /// No description provided for @onboardingMarketDescription.
  ///
  /// In en, this message translates to:
  /// **'Indexes, prices, candle charts and news for HOSE, HNX and UPCOM.'**
  String get onboardingMarketDescription;

  /// No description provided for @onboardingAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Know when a price hits your level'**
  String get onboardingAlertTitle;

  /// No description provided for @onboardingAlertDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow the stocks you care about and get alerts, even on Telegram.'**
  String get onboardingAlertDescription;

  /// No description provided for @onboardingPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask AI, practise trading'**
  String get onboardingPracticeTitle;

  /// No description provided for @onboardingPracticeDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask about any stock and invest virtual money before using your own.'**
  String get onboardingPracticeDescription;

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
  /// **'That did not work. Please try again.'**
  String get devicesRevokeFailed;

  /// No description provided for @devicesTrusted.
  ///
  /// In en, this message translates to:
  /// **'Remembered devices'**
  String get devicesTrusted;

  /// No description provided for @devicesTrustedHint.
  ///
  /// In en, this message translates to:
  /// **'These are signed out but still remembered, so signing in on them needs no OTP. Remove any you no longer use.'**
  String get devicesTrustedHint;

  /// No description provided for @devicesForget.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get devicesForget;

  /// No description provided for @devicesForgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this remembered device?'**
  String get devicesForgetTitle;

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

  /// No description provided for @authLogoutAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices?'**
  String get authLogoutAllTitle;

  /// No description provided for @authLogoutAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Every device, including this one, will be signed out and forgotten. The next sign-in on each will need an OTP sent by email.'**
  String get authLogoutAllMessage;

  /// No description provided for @authLogoutAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out your devices. Check your connection and try again.'**
  String get authLogoutAllFailed;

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

  /// No description provided for @profileStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get profileStyle;

  /// No description provided for @profileStyleNeu.
  ///
  /// In en, this message translates to:
  /// **'Soft relief'**
  String get profileStyleNeu;

  /// No description provided for @profileStyleGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get profileStyleGlass;

  /// No description provided for @profileStyleFrost.
  ///
  /// In en, this message translates to:
  /// **'Raised glass'**
  String get profileStyleFrost;

  /// No description provided for @profileStyleLens.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass 2'**
  String get profileStyleLens;

  /// No description provided for @profileStyleTradingView.
  ///
  /// In en, this message translates to:
  /// **'TradingView'**
  String get profileStyleTradingView;

  /// No description provided for @profileStyleSsi.
  ///
  /// In en, this message translates to:
  /// **'SSI'**
  String get profileStyleSsi;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Light / dark'**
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

  /// No description provided for @overviewGroups.
  ///
  /// In en, this message translates to:
  /// **'Industries and themes'**
  String get overviewGroups;

  /// No description provided for @groupSortValue.
  ///
  /// In en, this message translates to:
  /// **'Most traded'**
  String get groupSortValue;

  /// No description provided for @groupSortGain.
  ///
  /// In en, this message translates to:
  /// **'Top gains'**
  String get groupSortGain;

  /// No description provided for @groupSortLoss.
  ///
  /// In en, this message translates to:
  /// **'Top losses'**
  String get groupSortLoss;

  /// No description provided for @groupSortEmpty.
  ///
  /// In en, this message translates to:
  /// **'No groups yet.'**
  String get groupSortEmpty;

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

  /// No description provided for @passwordChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChange;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'We will email you a 6-digit code.'**
  String get passwordHint;

  /// No description provided for @passwordSentHint.
  ///
  /// In en, this message translates to:
  /// **'If the account exists, a code has been sent to its email. It expires in 5 minutes.'**
  String get passwordSentHint;

  /// No description provided for @passwordSentOwnHint.
  ///
  /// In en, this message translates to:
  /// **'A code has been sent to your email. It expires in 5 minutes.'**
  String get passwordSentOwnHint;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get passwordConfirm;

  /// No description provided for @passwordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get passwordSendCode;

  /// No description provided for @passwordResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get passwordResend;

  /// No description provided for @passwordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get passwordSubmit;

  /// No description provided for @passwordFillAll.
  ///
  /// In en, this message translates to:
  /// **'Fill in all fields.'**
  String get passwordFillAll;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @passwordContinue.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get passwordContinue;

  /// No description provided for @passwordChangeHint.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit code will be sent to your email in the next step.'**
  String get passwordChangeHint;

  /// No description provided for @authPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get authPasswordConfirm;

  /// No description provided for @passwordDone.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Please sign in again.'**
  String get passwordDone;

  /// No description provided for @mlTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranking & forecast'**
  String get mlTitle;

  /// No description provided for @mlSchedule.
  ///
  /// In en, this message translates to:
  /// **'Automatic: full update 19:30 Mon–Fri, crypto 07:15 daily.'**
  String get mlSchedule;

  /// No description provided for @mlDaily.
  ///
  /// In en, this message translates to:
  /// **'Full daily update'**
  String get mlDaily;

  /// No description provided for @mlCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto only'**
  String get mlCrypto;

  /// No description provided for @mlRunNow.
  ///
  /// In en, this message translates to:
  /// **'Run now'**
  String get mlRunNow;

  /// No description provided for @mlCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mlCancel;

  /// No description provided for @mlReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get mlReload;

  /// No description provided for @mlConfirmDaily.
  ///
  /// In en, this message translates to:
  /// **'Takes several minutes and may send real notifications to ranking subscribers.'**
  String get mlConfirmDaily;

  /// No description provided for @mlConfirmCrypto.
  ///
  /// In en, this message translates to:
  /// **'Fetches crypto prices and refreshes forecasts.'**
  String get mlConfirmCrypto;

  /// No description provided for @mlSuccess.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mlSuccess;

  /// No description provided for @mlFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get mlFailed;

  /// No description provided for @mlNeverRun.
  ///
  /// In en, this message translates to:
  /// **'Never run'**
  String get mlNeverRun;

  /// No description provided for @mlManual.
  ///
  /// In en, this message translates to:
  /// **'manual'**
  String get mlManual;

  /// No description provided for @mlScheduled.
  ///
  /// In en, this message translates to:
  /// **'scheduled'**
  String get mlScheduled;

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

  /// No description provided for @watchlistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get watchlistRename;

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
  /// **'End-of-day prices'**
  String get adminSyncRunEod;

  /// No description provided for @adminSyncRunMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minute prices'**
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

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {minutes, plural, =1{1 minute} other{{minutes} minutes}}.'**
  String tooManyAttempts(int minutes);

  /// Translated error messages keyed by backend error code.
  ///
  /// In en, this message translates to:
  /// **'{code, select, auth_too_many_attempts{Too many attempts. Wait a while and try again.} auth_invalid_credentials{Incorrect username, email or password.} auth_dpop_proof_required{Device verification failed. Please try again.} common_required{Some required information is missing. Please try again.} common_not_found{Requested data was not found.} common_forbidden{You do not have permission for this action.} common_unauthorized{Your session expired. Please sign in again.} common_conflict{Data conflict occurred. Please refresh and try again.} network{Unable to connect. Please check your connection and try again.} permission_code_invalid{Use MODULE_RESOURCE_ACTION for the permission code.} permission_code_too_long{The permission code is too long.} permission_group_family_tree_invalid{The parent must be the last group in the ancestor list.} permission_group_not_a_subset{You can only assign permissions held by the parent group.} permission_group_expired{This permission group has expired.} permission_group_parent_null{Select a parent group.} permission_group_parent_locked{The parent group is locked.} permission_group_has_children{This group still has child groups. Delete them first.} permission_group_default_undeletable{New accounts join this group, so it cannot be deleted.} user_email_empty{Enter your email address.} user_email_invalid{Enter a valid email address.} user_email_immutable{Email cannot be changed while unique emails are required.} user_email_existed{This email address is already registered.} user_username_empty{Enter your username.} user_username_invalid{Use 3–50 letters, digits, dots, underscores or hyphens for your username.} user_username_existed{This username is already taken.} user_password_invalid{Use 8–72 characters including uppercase and lowercase letters, a number and a special character.} user_current_password_invalid{The current password is incorrect.} ml_job_running{A job is already running.} ml_unavailable{The ML service is not responding.} auth_otp_format{Enter the six-digit code.} auth_otp_invalid{Incorrect code. Please try again.} auth_otp_expired{This code has expired or is no longer valid. Request a new code.} auth_otp_attempts_exceeded{Too many incorrect attempts. Request a new code.} auth_selection_invalid{The account selection is no longer valid. Sign in again.} auth_session_invalid{Your session is no longer valid. Sign in again.} common_too_many_requests{Too many requests. Please wait before trying again.} common_validation_failed{Check the information you entered and try again.} common_conflict_detail{This information is already in use.} common_bad_request{Check the information you entered and try again.} common_internal_error{Server error. Please try again later.} common_service_unavailable{The service is temporarily unavailable.} common_stale_data{Data has changed. Refresh and try again.} market_assistant_limit{No questions left today. Please come back tomorrow.} market_assistant_busy{The assistant is busy. Please try again in a minute.} market_assistant_unavailable{The assistant is not available. Please try again later.} market_portfolio_not_enough_shares{Not enough shares to sell on that date.} market_symbol_data_not_found{No price data for this symbol.} market_theme_label_invalid{The theme needs a name of at most 60 characters.} market_theme_source_invalid{Enter a source name and a link starting with https://} market_theme_symbols_invalid{A theme needs 1 to 100 symbols.} market_theme_symbols_unknown{Some symbols are not listed.} market_theme_existed{A group with this name already exists.} market_symbol_invalid{Invalid symbol.} market_group_not_found{This group no longer exists.} market_plan_feature{Your plan does not include this feature.} market_plan_history{Your plan does not go back that far.} market_plan_watchlist_limit{You are following as many symbols as your plan allows.} market_plan_alert_limit{You have as many active alerts as your plan allows. Pause one or upgrade to add more.} market_plan_alert_repeat{Your plan does not allow alerts to repeat that often.} market_plan_indicator_limit{You are showing as many indicators as your plan allows. Turn one off or upgrade to add more.} plan_input_invalid{Some fields are not valid. Check the plan again.} plan_name_existed{A plan with this name already exists.} plan_changed{Someone else just changed this plan. Open it again.} plan_default_required{The default plan cannot be turned off or deleted.} plan_in_use{People have used this plan, so it cannot be deleted. Stop selling it instead.} plan_not_available{This plan is no longer sold for that period.} plan_request_pending{You already have a request waiting.} plan_request_closed{This request has already been handled.} plan_trial_used{Each account gets one trial.} other{Something went wrong. Please try again.}}'**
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

  /// No description provided for @sessionOn.
  ///
  /// In en, this message translates to:
  /// **'Session {date}'**
  String sessionOn(Object date);

  /// No description provided for @volumeShort.
  ///
  /// In en, this message translates to:
  /// **'Vol {value}'**
  String volumeShort(Object value);

  /// No description provided for @tradedSymbols.
  ///
  /// In en, this message translates to:
  /// **'{count} traded'**
  String tradedSymbols(Object count);

  /// No description provided for @ceilingCount.
  ///
  /// In en, this message translates to:
  /// **' ({count} ceiling)'**
  String ceilingCount(Object count);

  /// No description provided for @floorCount.
  ///
  /// In en, this message translates to:
  /// **' ({count} floor)'**
  String floorCount(Object count);

  /// No description provided for @unchangedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unchanged'**
  String unchangedCount(Object count);

  /// No description provided for @netFlow.
  ///
  /// In en, this message translates to:
  /// **'Net {value}'**
  String netFlow(Object value);

  /// No description provided for @kindIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get kindIndustry;

  /// No description provided for @kindTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get kindTheme;

  /// No description provided for @chartNoData.
  ///
  /// In en, this message translates to:
  /// **'No candle data'**
  String get chartNoData;

  /// No description provided for @sortValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get sortValue;

  /// No description provided for @sortChange.
  ///
  /// In en, this message translates to:
  /// **'% Chg'**
  String get sortChange;

  /// No description provided for @sortCode.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get sortCode;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @presetBreakout.
  ///
  /// In en, this message translates to:
  /// **'Up > 3%'**
  String get presetBreakout;

  /// No description provided for @presetLiquidity.
  ///
  /// In en, this message translates to:
  /// **'Vol > 1M'**
  String get presetLiquidity;

  /// No description provided for @screenerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stocks match the filters.'**
  String get screenerEmpty;

  /// No description provided for @screenerAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get screenerAdvanced;

  /// No description provided for @screenerMinRsi.
  ///
  /// In en, this message translates to:
  /// **'Min RSI (e.g. 30)'**
  String get screenerMinRsi;

  /// No description provided for @screenerMaxRsi.
  ///
  /// In en, this message translates to:
  /// **'Max RSI (e.g. 70)'**
  String get screenerMaxRsi;

  /// No description provided for @screenerMinChange.
  ///
  /// In en, this message translates to:
  /// **'Min % change (e.g. 2)'**
  String get screenerMinChange;

  /// No description provided for @screenerMinVolume.
  ///
  /// In en, this message translates to:
  /// **'Min volume (e.g. 500000)'**
  String get screenerMinVolume;

  /// No description provided for @screenerApply.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get screenerApply;

  /// No description provided for @volumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volumeLabel;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @searchNotFound.
  ///
  /// In en, this message translates to:
  /// **'No symbol found for \"{query}\"'**
  String searchNotFound(Object query);

  /// No description provided for @symbolCount.
  ///
  /// In en, this message translates to:
  /// **'{count} symbols'**
  String symbolCount(Object count);

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultCount(Object count);

  /// No description provided for @constituents.
  ///
  /// In en, this message translates to:
  /// **'Constituents ({count})'**
  String constituents(Object count);

  /// No description provided for @groupTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String groupTitle(Object name, Object count);

  /// No description provided for @updatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated: {date}'**
  String updatedOn(Object date);

  /// No description provided for @watchlistNone.
  ///
  /// In en, this message translates to:
  /// **'No watchlists yet.'**
  String get watchlistNone;

  /// No description provided for @watchlistAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add symbol (e.g. FPT)'**
  String get watchlistAddHint;

  /// No description provided for @watchlistEmptyList.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" has no symbols yet.'**
  String watchlistEmptyList(Object name);

  /// No description provided for @watchlistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"'**
  String watchlistDelete(Object name);

  /// No description provided for @alertsNone.
  ///
  /// In en, this message translates to:
  /// **'No price alerts yet.'**
  String get alertsNone;

  /// No description provided for @actualValue.
  ///
  /// In en, this message translates to:
  /// **'actual'**
  String get actualValue;

  /// No description provided for @pickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {code} to a list'**
  String pickerTitle(Object code);

  /// No description provided for @pickerNewList.
  ///
  /// In en, this message translates to:
  /// **'Or create a new list...'**
  String get pickerNewList;

  /// No description provided for @pickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create & add {code}'**
  String pickerCreate(Object code);

  /// No description provided for @alertSymbolHint.
  ///
  /// In en, this message translates to:
  /// **'Stock symbol (e.g. FPT)'**
  String get alertSymbolHint;

  /// No description provided for @alertThresholdHint.
  ///
  /// In en, this message translates to:
  /// **'Trigger threshold'**
  String get alertThresholdHint;

  /// No description provided for @alertNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get alertNoteHint;

  /// No description provided for @cryptoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for price…'**
  String get cryptoWaiting;

  /// No description provided for @chartLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the chart'**
  String get chartLoadFailed;

  /// No description provided for @cryptoUtc.
  ///
  /// In en, this message translates to:
  /// **'Days follow UTC (a new candle starts at 7:00 Vietnam time).'**
  String get cryptoUtc;

  /// No description provided for @cryptoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load crypto prices'**
  String get cryptoLoadFailed;

  /// No description provided for @cryptoNote.
  ///
  /// In en, this message translates to:
  /// **'USDT prices from Binance, change against the previous close (UTC).'**
  String get cryptoNote;

  /// No description provided for @unitDay.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get unitDay;

  /// No description provided for @unitSession.
  ///
  /// In en, this message translates to:
  /// **'sess.'**
  String get unitSession;

  /// No description provided for @forecastRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load the forecast. Retry'**
  String get forecastRetry;

  /// No description provided for @forecastNone.
  ///
  /// In en, this message translates to:
  /// **'No forecast for this symbol yet.'**
  String get forecastNone;

  /// No description provided for @forecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Price forecast'**
  String get forecastTitle;

  /// No description provided for @forecastStale.
  ///
  /// In en, this message translates to:
  /// **'Old forecast: newer prices exist.'**
  String get forecastStale;

  /// No description provided for @forecastMeta.
  ///
  /// In en, this message translates to:
  /// **'{model} · from the close of {base} · made {created}'**
  String forecastMeta(Object model, Object base, Object created);

  /// No description provided for @forecastDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'For reference only, not investment advice. The price estimate is no more accurate than assuming the price stays put.'**
  String get forecastDisclaimer;

  /// No description provided for @forecastHistory.
  ///
  /// In en, this message translates to:
  /// **'Track record'**
  String get forecastHistory;

  /// No description provided for @forecastUp.
  ///
  /// In en, this message translates to:
  /// **'▲ Up'**
  String get forecastUp;

  /// No description provided for @forecastDown.
  ///
  /// In en, this message translates to:
  /// **'▼ Down'**
  String get forecastDown;

  /// No description provided for @forecastFlat.
  ///
  /// In en, this message translates to:
  /// **'Sideways'**
  String get forecastFlat;

  /// No description provided for @forecastEstimate.
  ///
  /// In en, this message translates to:
  /// **'estimate {price} '**
  String forecastEstimate(Object price);

  /// No description provided for @forecastConfidence.
  ///
  /// In en, this message translates to:
  /// **'confidence {value}%'**
  String forecastConfidence(Object value);

  /// No description provided for @forecastRange.
  ///
  /// In en, this message translates to:
  /// **'range {low} – {high}'**
  String forecastRange(Object low, Object high);

  /// No description provided for @methodModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get methodModel;

  /// No description provided for @methodNaive.
  ///
  /// In en, this message translates to:
  /// **'Naive guess'**
  String get methodNaive;

  /// No description provided for @methodMa.
  ///
  /// In en, this message translates to:
  /// **'20 average'**
  String get methodMa;

  /// No description provided for @accuracyTitle.
  ///
  /// In en, this message translates to:
  /// **'How often is the AI right'**
  String get accuracyTitle;

  /// No description provided for @accuracyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the figures'**
  String get accuracyLoadFailed;

  /// No description provided for @accuracyIntro.
  ///
  /// In en, this message translates to:
  /// **'Tested on 2021–2025 data. Higher \"direction hit\" and lower \"price error\" are better. Guessing among three directions gets about 33%.'**
  String get accuracyIntro;

  /// No description provided for @accuracyPublished.
  ///
  /// In en, this message translates to:
  /// **'Published forecasts'**
  String get accuracyPublished;

  /// No description provided for @accuracyNone.
  ///
  /// In en, this message translates to:
  /// **'No forecast has come due yet.'**
  String get accuracyNone;

  /// No description provided for @accuracyLine.
  ///
  /// In en, this message translates to:
  /// **'{horizon} {unit}: {rate}% right of {rows} forecasts'**
  String accuracyLine(Object horizon, Object unit, Object rate, Object rows);

  /// No description provided for @accuracyInRange.
  ///
  /// In en, this message translates to:
  /// **'Price within range'**
  String get accuracyInRange;

  /// No description provided for @accuracyHit.
  ///
  /// In en, this message translates to:
  /// **'Direction hit'**
  String get accuracyHit;

  /// No description provided for @accuracyError.
  ///
  /// In en, this message translates to:
  /// **'Price error'**
  String get accuracyError;

  /// No description provided for @accuracyTarget.
  ///
  /// In en, this message translates to:
  /// **'The price range aims for 80%.'**
  String get accuracyTarget;

  /// No description provided for @finIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get finIncome;

  /// No description provided for @finBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet'**
  String get finBalance;

  /// No description provided for @finCashflow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get finCashflow;

  /// No description provided for @finNone.
  ///
  /// In en, this message translates to:
  /// **'No such statement yet.'**
  String get finNone;

  /// No description provided for @finUnit.
  ///
  /// In en, this message translates to:
  /// **'VND billion'**
  String get finUnit;

  /// No description provided for @priceCeiling.
  ///
  /// In en, this message translates to:
  /// **'Ceiling'**
  String get priceCeiling;

  /// No description provided for @priceReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get priceReference;

  /// No description provided for @priceFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get priceFloor;

  /// No description provided for @totalVolume.
  ///
  /// In en, this message translates to:
  /// **'Total volume'**
  String get totalVolume;

  /// No description provided for @indicatorFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load {name}.'**
  String indicatorFailed(Object name);

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'What the indicators mean'**
  String get guideTitle;

  /// No description provided for @replayOff.
  ///
  /// In en, this message translates to:
  /// **'Stop replay'**
  String get replayOff;

  /// No description provided for @technicalSignal.
  ///
  /// In en, this message translates to:
  /// **'Technical signal'**
  String get technicalSignal;

  /// No description provided for @valuationNone.
  ///
  /// In en, this message translates to:
  /// **'No valuation data yet.'**
  String get valuationNone;

  /// No description provided for @marketCap.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get marketCap;

  /// No description provided for @byQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get byQuarter;

  /// No description provided for @byYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get byYear;

  /// No description provided for @statementsNone.
  ///
  /// In en, this message translates to:
  /// **'No financial statements yet.'**
  String get statementsNone;

  /// No description provided for @eventsNone.
  ///
  /// In en, this message translates to:
  /// **'No corporate events yet.'**
  String get eventsNone;

  /// No description provided for @sharesHistory.
  ///
  /// In en, this message translates to:
  /// **'Outstanding share history'**
  String get sharesHistory;

  /// No description provided for @sessionsNone.
  ///
  /// In en, this message translates to:
  /// **'No session data yet.'**
  String get sessionsNone;

  /// No description provided for @signalBullish.
  ///
  /// In en, this message translates to:
  /// **'Bullish'**
  String get signalBullish;

  /// No description provided for @signalBearish.
  ///
  /// In en, this message translates to:
  /// **'Bearish'**
  String get signalBearish;

  /// No description provided for @signalOverbought.
  ///
  /// In en, this message translates to:
  /// **'Overbought'**
  String get signalOverbought;

  /// No description provided for @signalOversold.
  ///
  /// In en, this message translates to:
  /// **'Oversold'**
  String get signalOversold;

  /// No description provided for @signalNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get signalNeutral;

  /// No description provided for @btRsiRule.
  ///
  /// In en, this message translates to:
  /// **'Buy when RSI falls to {low} (oversold), sell when it rises to {high} (overbought).'**
  String btRsiRule(String low, String high);

  /// No description provided for @btCrossRule.
  ///
  /// In en, this message translates to:
  /// **'Buy when the short average ({fast} candles) crosses above the long one ({slow} candles), sell when it crosses below.'**
  String btCrossRule(Object fast, Object slow);

  /// No description provided for @btEmaNote.
  ///
  /// In en, this message translates to:
  /// **' EMA weighs recent prices more than SMA.'**
  String get btEmaNote;

  /// No description provided for @btIntro.
  ///
  /// In en, this message translates to:
  /// **'A backtest replays a trading rule on past prices: what you would have gained or lost by following it. No real order is placed, and past results do not guarantee future ones.'**
  String get btIntro;

  /// No description provided for @btSma.
  ///
  /// In en, this message translates to:
  /// **'SMA cross'**
  String get btSma;

  /// No description provided for @btEma.
  ///
  /// In en, this message translates to:
  /// **'EMA cross'**
  String get btEma;

  /// No description provided for @btRsi.
  ///
  /// In en, this message translates to:
  /// **'RSI reversal'**
  String get btRsi;

  /// No description provided for @btCapital.
  ///
  /// In en, this message translates to:
  /// **'Starting capital (VND)'**
  String get btCapital;

  /// No description provided for @btFast.
  ///
  /// In en, this message translates to:
  /// **'Short (10)'**
  String get btFast;

  /// No description provided for @btSlow.
  ///
  /// In en, this message translates to:
  /// **'Long (30)'**
  String get btSlow;

  /// No description provided for @btRun.
  ///
  /// In en, this message translates to:
  /// **'Run backtest'**
  String get btRun;

  /// No description provided for @btReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get btReturn;

  /// No description provided for @btHold.
  ///
  /// In en, this message translates to:
  /// **'Buy and hold'**
  String get btHold;

  /// No description provided for @btWinRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get btWinRate;

  /// No description provided for @btDrawdown.
  ///
  /// In en, this message translates to:
  /// **'Max drawdown'**
  String get btDrawdown;

  /// No description provided for @btTrades.
  ///
  /// In en, this message translates to:
  /// **'Trades'**
  String get btTrades;

  /// No description provided for @btResult.
  ///
  /// In en, this message translates to:
  /// **'Result ({count} trades)'**
  String btResult(Object count);

  /// No description provided for @guideSmaTitle.
  ///
  /// In en, this message translates to:
  /// **'SMA · Price average'**
  String get guideSmaTitle;

  /// No description provided for @guideSmaBody.
  ///
  /// In en, this message translates to:
  /// **'Average close of the last 14 candles, to see the trend with less noise. Price above the line usually means rising, below means falling.'**
  String get guideSmaBody;

  /// No description provided for @guideEmaTitle.
  ///
  /// In en, this message translates to:
  /// **'EMA · Weighted to recent prices'**
  String get guideEmaTitle;

  /// No description provided for @guideEmaBody.
  ///
  /// In en, this message translates to:
  /// **'Like SMA but recent sessions count more, so it turns sooner.'**
  String get guideEmaBody;

  /// No description provided for @guideBollingerTitle.
  ///
  /// In en, this message translates to:
  /// **'BOLLINGER · Range bands'**
  String get guideBollingerTitle;

  /// No description provided for @guideBollingerBody.
  ///
  /// In en, this message translates to:
  /// **'Three lines: the middle is the average price, the outer two mark its usual range. Wide bands mean big swings. Touching the upper edge is high for recent times, the lower edge is low.'**
  String get guideBollingerBody;

  /// No description provided for @guideVwapTitle.
  ///
  /// In en, this message translates to:
  /// **'VWAP · Average traded price'**
  String get guideVwapTitle;

  /// No description provided for @guideVwapBody.
  ///
  /// In en, this message translates to:
  /// **'Average price over 14 candles, weighted by how many shares traded. Price above it is dearer than what most buyers paid.'**
  String get guideVwapBody;

  /// No description provided for @guideRsiTitle.
  ///
  /// In en, this message translates to:
  /// **'RSI · Overbought or oversold'**
  String get guideRsiTitle;

  /// No description provided for @guideRsiBody.
  ///
  /// In en, this message translates to:
  /// **'Runs from 0 to 100. Above 70: rose fast, may pull back. Below 30: fell hard, may rebound.'**
  String get guideRsiBody;

  /// No description provided for @guideMacdTitle.
  ///
  /// In en, this message translates to:
  /// **'MACD · Trend momentum'**
  String get guideMacdTitle;

  /// No description provided for @guideMacdBody.
  ///
  /// In en, this message translates to:
  /// **'Gap between the short and long price averages. Above 0 and rising means a strengthening rise; below 0 and falling means a decline.'**
  String get guideMacdBody;

  /// No description provided for @guideStochasticTitle.
  ///
  /// In en, this message translates to:
  /// **'STOCHASTIC · Position in the recent range'**
  String get guideStochasticTitle;

  /// No description provided for @guideStochasticBody.
  ///
  /// In en, this message translates to:
  /// **'Runs from 0 to 100: whether the close is near the 14-candle high or low. Above 80 is near the high, below 20 near the low.'**
  String get guideStochasticBody;

  /// No description provided for @guideAtrTitle.
  ///
  /// In en, this message translates to:
  /// **'ATR · Range of movement'**
  String get guideAtrTitle;

  /// No description provided for @guideAtrBody.
  ///
  /// In en, this message translates to:
  /// **'How much price typically moves per candle. Higher means more risk. It does not say up or down.'**
  String get guideAtrBody;

  /// No description provided for @guideMomentumTitle.
  ///
  /// In en, this message translates to:
  /// **'MOMENTUM · Price momentum'**
  String get guideMomentumTitle;

  /// No description provided for @guideMomentumBody.
  ///
  /// In en, this message translates to:
  /// **'How far the price is above or below 14 candles ago. Above 0 means it is up since then.'**
  String get guideMomentumBody;

  /// No description provided for @guideOnPrice.
  ///
  /// In en, this message translates to:
  /// **'Drawn on the price chart (several at once)'**
  String get guideOnPrice;

  /// No description provided for @guideBelow.
  ///
  /// In en, this message translates to:
  /// **'Drawn in the lower pane (one at a time)'**
  String get guideBelow;

  /// No description provided for @guideFooter.
  ///
  /// In en, this message translates to:
  /// **'A candle is one period of the chosen frame: 1D is a day, 1W a week. No indicator predicts prices for certain.'**
  String get guideFooter;

  /// No description provided for @dateLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get dateLatest;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get pickDate;

  /// No description provided for @dateView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get dateView;

  /// No description provided for @holidayHint.
  ///
  /// In en, this message translates to:
  /// **'Non-trading days show the previous session.'**
  String get holidayHint;

  /// No description provided for @tfMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String tfMinutes(int n);

  /// No description provided for @tfHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get tfHour;

  /// No description provided for @tfDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get tfDay;

  /// No description provided for @tfWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get tfWeek;

  /// No description provided for @tfMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get tfMonth;

  /// No description provided for @btMacdRule.
  ///
  /// In en, this message translates to:
  /// **'Buy when the MACD line (12, 26) crosses above its signal line (9), sell when it crosses below.'**
  String get btMacdRule;

  /// No description provided for @btHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'What do these mean?'**
  String get btHelpTitle;

  /// No description provided for @btHelpSma.
  ///
  /// In en, this message translates to:
  /// **'Plain average of closing prices. The short line crossing above the long one means recent prices are strengthening.'**
  String get btHelpSma;

  /// No description provided for @btHelpEma.
  ///
  /// In en, this message translates to:
  /// **'Like SMA but weights recent sessions more, so it reacts faster and gives more false alarms.'**
  String get btHelpEma;

  /// No description provided for @btHelpRsi.
  ///
  /// In en, this message translates to:
  /// **'Momentum from 0 to 100. Low means heavily sold, high means heavily bought.'**
  String get btHelpRsi;

  /// No description provided for @btHelpMacd.
  ///
  /// In en, this message translates to:
  /// **'Gap between two EMAs, compared with its own average to catch momentum turning.'**
  String get btHelpMacd;

  /// No description provided for @btHelpReturn.
  ///
  /// In en, this message translates to:
  /// **'Profit or loss on your capital following the rule, after fees.'**
  String get btHelpReturn;

  /// No description provided for @btHelpHold.
  ///
  /// In en, this message translates to:
  /// **'Profit or loss from buying at the start and holding. A strategy should beat this to be worth it.'**
  String get btHelpHold;

  /// No description provided for @btHelpWinRate.
  ///
  /// In en, this message translates to:
  /// **'Share of trades that made money. A high rate can still lose if the losers are large.'**
  String get btHelpWinRate;

  /// No description provided for @btHelpDrawdown.
  ///
  /// In en, this message translates to:
  /// **'Deepest fall of your capital from a peak. The larger it is, the harder to sit through.'**
  String get btHelpDrawdown;

  /// No description provided for @btFee.
  ///
  /// In en, this message translates to:
  /// **'Trading fee'**
  String get btFee;

  /// No description provided for @btHelpFee.
  ///
  /// In en, this message translates to:
  /// **'Fee on each buy or sell, in %. Default 0.15%.'**
  String get btHelpFee;

  /// No description provided for @btFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Fee per side % (0.15)'**
  String get btFeeHint;

  /// No description provided for @btHelpTimeframe.
  ///
  /// In en, this message translates to:
  /// **'Each candle covers this period. The hourly frame only has a few recent months.'**
  String get btHelpTimeframe;

  /// No description provided for @btFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get btFrom;

  /// No description provided for @btTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get btTo;

  /// No description provided for @btDefaultStart.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get btDefaultStart;

  /// No description provided for @btPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Candles used for the short and long averages. Smaller reacts faster and trades more.'**
  String get btPeriodHint;

  /// No description provided for @btOversold.
  ///
  /// In en, this message translates to:
  /// **'Buy below (30)'**
  String get btOversold;

  /// No description provided for @btOverbought.
  ///
  /// In en, this message translates to:
  /// **'Sell above (70)'**
  String get btOverbought;

  /// No description provided for @btRsiHint.
  ///
  /// In en, this message translates to:
  /// **'Wider thresholds (20 and 80) mean fewer but stronger signals.'**
  String get btRsiHint;

  /// No description provided for @btResultHint.
  ///
  /// In en, this message translates to:
  /// **'Compare the return with buy and hold: only a higher one means the rule helped over this period.'**
  String get btResultHint;

  /// No description provided for @simTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice trade'**
  String get simTitle;

  /// No description provided for @simIntro.
  ///
  /// In en, this message translates to:
  /// **'Go back to a past date, \"buy\" at that day\'s close, then step forward session by session to see the profit or loss. Signals below only use data up to the buy date.'**
  String get simIntro;

  /// No description provided for @simBuyDate.
  ///
  /// In en, this message translates to:
  /// **'Buy date'**
  String get simBuyDate;

  /// No description provided for @simToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get simToday;

  /// No description provided for @simAgoWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week ago'**
  String get simAgoWeek;

  /// No description provided for @simAgoMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month ago'**
  String get simAgoMonth;

  /// No description provided for @simAgoQuarter.
  ///
  /// In en, this message translates to:
  /// **'3 months ago'**
  String get simAgoQuarter;

  /// No description provided for @simAgoYear.
  ///
  /// In en, this message translates to:
  /// **'1 year ago'**
  String get simAgoYear;

  /// No description provided for @simBought.
  ///
  /// In en, this message translates to:
  /// **'Bought {date} at {price}'**
  String simBought(String date, String price);

  /// No description provided for @simSoldAt.
  ///
  /// In en, this message translates to:
  /// **'After {n, plural, =1{1 session} other{{n} sessions}}, {date}, at {price}'**
  String simSoldAt(int n, String date, String price);

  /// No description provided for @simValueNow.
  ///
  /// In en, this message translates to:
  /// **'Worth {value}'**
  String simValueNow(String value);

  /// No description provided for @simNoFuture.
  ///
  /// In en, this message translates to:
  /// **'No session after the buy date yet. Choose an earlier date.'**
  String get simNoFuture;

  /// No description provided for @simPrev.
  ///
  /// In en, this message translates to:
  /// **'◀ Previous'**
  String get simPrev;

  /// No description provided for @simNext.
  ///
  /// In en, this message translates to:
  /// **'Next ▶'**
  String get simNext;

  /// No description provided for @simSessions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session} other{{n} sessions}}'**
  String simSessions(int n);

  /// No description provided for @simRules.
  ///
  /// In en, this message translates to:
  /// **'Adjusted prices, 0.15% fee per side, no lot rounding. In reality shares can only be sold about 2 sessions after buying.'**
  String get simRules;

  /// No description provided for @simSignals.
  ///
  /// In en, this message translates to:
  /// **'If you had followed the signals'**
  String get simSignals;

  /// No description provided for @simBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get simBuy;

  /// No description provided for @simStayOut.
  ///
  /// In en, this message translates to:
  /// **'Stay out'**
  String get simStayOut;

  /// No description provided for @simNoCall.
  ///
  /// In en, this message translates to:
  /// **'No call'**
  String get simNoCall;

  /// No description provided for @simRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get simRight;

  /// No description provided for @simWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get simWrong;

  /// No description provided for @simRank.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}/{total}, buy if in the top 10'**
  String simRank(int rank, int total);

  /// No description provided for @simForecast.
  ///
  /// In en, this message translates to:
  /// **'Forecasts {pct} after {n, plural, =1{1 session} other{{n} sessions}}'**
  String simForecast(String pct, int n);

  /// No description provided for @simAtSession.
  ///
  /// In en, this message translates to:
  /// **'at session {n}'**
  String simAtSession(int n);

  /// No description provided for @simNotDue.
  ///
  /// In en, this message translates to:
  /// **'Session {n} not reached'**
  String simNotDue(int n);

  /// No description provided for @simMlName.
  ///
  /// In en, this message translates to:
  /// **'{name} · ranking'**
  String simMlName(String name);

  /// No description provided for @simNoMl.
  ///
  /// In en, this message translates to:
  /// **'No ML/DL signal for this symbol on that date. Rankings start in 2021, price forecasts in 2026, and only liquid symbols are scored.'**
  String get simNoMl;

  /// No description provided for @simGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'What are these signals?'**
  String get simGuideTitle;

  /// No description provided for @simGuideSma.
  ///
  /// In en, this message translates to:
  /// **'Compares the 10-session average price with the 30-session one on the buy date. 10 above 30 means buy, otherwise stay out.'**
  String get simGuideSma;

  /// No description provided for @simGuideEma.
  ///
  /// In en, this message translates to:
  /// **'Like SMA but weighs recent sessions more, so it changes its mind sooner and is also wrong more easily.'**
  String get simGuideEma;

  /// No description provided for @simGuideMacd.
  ///
  /// In en, this message translates to:
  /// **'Measures momentum. MACD line above its signal line means buy, otherwise stay out.'**
  String get simGuideMacd;

  /// No description provided for @simGuideRsi.
  ///
  /// In en, this message translates to:
  /// **'From 0 to 100. 30 or below (oversold) means buy, 70 or above (overbought) means stay out, in between is no call.'**
  String get simGuideRsi;

  /// No description provided for @simGuideForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Price forecast (ML)'**
  String get simGuideForecastTitle;

  /// No description provided for @simGuideForecast.
  ///
  /// In en, this message translates to:
  /// **'A machine learning model predicts the price after 1, 3 and 7 sessions. Each is judged at its own session, not the one you are viewing. Available from 2026 only.'**
  String get simGuideForecast;

  /// No description provided for @simGuideRankTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranking (ML and DL)'**
  String get simGuideRankTitle;

  /// No description provided for @simGuideRank.
  ///
  /// In en, this message translates to:
  /// **'Models score the liquid symbols and rank them from 1. Top 10 means buy; outside it is no call, which does not mean bad.'**
  String get simGuideRank;

  /// No description provided for @simGuideModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'The models'**
  String get simGuideModelsTitle;

  /// No description provided for @simGuideModels.
  ///
  /// In en, this message translates to:
  /// **'LightGBM: decision trees on price and volume. \"Financial reports\": adds ROE, growth and leverage. DL: a neural network reading 20 sessions of prices. \"News\": also reads headlines.'**
  String get simGuideModels;

  /// No description provided for @simGuideReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading the result'**
  String get simGuideReadTitle;

  /// No description provided for @simGuideRead.
  ///
  /// In en, this message translates to:
  /// **'The amount is what you would gain or lose by following it; stay out or no call gives 0. \"Right\" means it said buy and you profited, or said stay out and the price did not rise. Being right once does not make a signal good.'**
  String get simGuideRead;

  /// No description provided for @portfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Virtual portfolio'**
  String get portfolioTitle;

  /// No description provided for @portfolioAdd.
  ///
  /// In en, this message translates to:
  /// **'Record a trade'**
  String get portfolioAdd;

  /// No description provided for @portfolioBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get portfolioBuy;

  /// No description provided for @portfolioSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get portfolioSell;

  /// No description provided for @portfolioValue.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get portfolioValue;

  /// No description provided for @portfolioPnl.
  ///
  /// In en, this message translates to:
  /// **'Open profit/loss'**
  String get portfolioPnl;

  /// No description provided for @portfolioRealized.
  ///
  /// In en, this message translates to:
  /// **'Realized'**
  String get portfolioRealized;

  /// No description provided for @portfolioEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trades yet. Record your first buy to track profit and loss.'**
  String get portfolioEmpty;

  /// No description provided for @portfolioQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Number of shares'**
  String get portfolioQuantityHint;

  /// No description provided for @portfolioPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Price (blank: market price that day)'**
  String get portfolioPriceHint;

  /// No description provided for @portfolioToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get portfolioToday;

  /// No description provided for @portfolioPositions.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get portfolioPositions;

  /// No description provided for @portfolioTrades.
  ///
  /// In en, this message translates to:
  /// **'Trade history'**
  String get portfolioTrades;

  /// No description provided for @portfolioHolding.
  ///
  /// In en, this message translates to:
  /// **'{quantity} shares · cost {cost}'**
  String portfolioHolding(String quantity, String cost);

  /// No description provided for @portfolioChart.
  ///
  /// In en, this message translates to:
  /// **'Profit/loss by day'**
  String get portfolioChart;

  /// No description provided for @portfolioLegend.
  ///
  /// In en, this message translates to:
  /// **'Colored line: portfolio. Gray line: same money in VNINDEX ({index}).'**
  String portfolioLegend(String index);

  /// No description provided for @portfolioNote.
  ///
  /// In en, this message translates to:
  /// **'Simulated only, no real orders. Includes a 0.15% fee each way and 0.1% sales tax. Dividends and splits are not included.'**
  String get portfolioNote;

  /// No description provided for @portfolioDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this trade?'**
  String get portfolioDeleteAsk;

  /// No description provided for @alertMetricPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get alertMetricPrice;

  /// No description provided for @alertMetricVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get alertMetricVolume;

  /// No description provided for @alertMetricChange.
  ///
  /// In en, this message translates to:
  /// **'% change'**
  String get alertMetricChange;

  /// No description provided for @alertMetricRsi.
  ///
  /// In en, this message translates to:
  /// **'RSI'**
  String get alertMetricRsi;

  /// No description provided for @alertMetricVolumeRatio.
  ///
  /// In en, this message translates to:
  /// **'Volume / 20-day avg'**
  String get alertMetricVolumeRatio;

  /// No description provided for @alertMetricMacdUp.
  ///
  /// In en, this message translates to:
  /// **'MACD crosses up'**
  String get alertMetricMacdUp;

  /// No description provided for @alertMetricMacdDown.
  ///
  /// In en, this message translates to:
  /// **'MACD crosses down'**
  String get alertMetricMacdDown;

  /// No description provided for @alertMetricNews.
  ///
  /// In en, this message translates to:
  /// **'New article'**
  String get alertMetricNews;

  /// No description provided for @alertAddCondition.
  ///
  /// In en, this message translates to:
  /// **'+ Add condition'**
  String get alertAddCondition;

  /// No description provided for @alertAllHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts only when every condition holds.'**
  String get alertAllHint;

  /// No description provided for @alertRatioHint.
  ///
  /// In en, this message translates to:
  /// **'Multiple (e.g. 2)'**
  String get alertRatioHint;

  /// No description provided for @newsRelated.
  ///
  /// In en, this message translates to:
  /// **'Related news'**
  String get newsRelated;

  /// No description provided for @newsSummary.
  ///
  /// In en, this message translates to:
  /// **'AI summary'**
  String get newsSummary;

  /// No description provided for @newsPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get newsPositive;

  /// No description provided for @newsNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get newsNegative;

  /// No description provided for @newsNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get newsNeutral;

  /// No description provided for @newsAiNote.
  ///
  /// In en, this message translates to:
  /// **'AI can be wrong. Read the full article before deciding.'**
  String get newsAiNote;

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get assistantTitle;

  /// No description provided for @assistantEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about stocks, the market and your virtual portfolio'**
  String get assistantEntrySubtitle;

  /// No description provided for @assistantHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about a stock or the market'**
  String get assistantHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @assistantIntro.
  ///
  /// In en, this message translates to:
  /// **'The assistant answers only from data in the app.'**
  String get assistantIntro;

  /// No description provided for @assistantThinking.
  ///
  /// In en, this message translates to:
  /// **'Checking the data…'**
  String get assistantThinking;

  /// No description provided for @assistantNote.
  ///
  /// In en, this message translates to:
  /// **'AI can be wrong. Check it against the source data under each answer. Not investment advice.'**
  String get assistantNote;

  /// No description provided for @assistantRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left today'**
  String assistantRemaining(int count);

  /// No description provided for @assistantRetry.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get assistantRetry;

  /// No description provided for @assistantSources.
  ///
  /// In en, this message translates to:
  /// **'Source data'**
  String get assistantSources;

  /// No description provided for @assistantSession.
  ///
  /// In en, this message translates to:
  /// **'Session {date}'**
  String assistantSession(String date);

  /// No description provided for @assistantRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get assistantRank;

  /// No description provided for @assistantBreadth.
  ///
  /// In en, this message translates to:
  /// **'{up} up, {down} down, {flat} unchanged'**
  String assistantBreadth(int up, int down, int flat);

  /// No description provided for @assistantAskMarket.
  ///
  /// In en, this message translates to:
  /// **'How is the market today?'**
  String get assistantAskMarket;

  /// No description provided for @assistantAskCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare FPT and HPG'**
  String get assistantAskCompare;

  /// No description provided for @assistantAskPortfolio.
  ///
  /// In en, this message translates to:
  /// **'How is my portfolio doing?'**
  String get assistantAskPortfolio;

  /// No description provided for @assistantAskOverview.
  ///
  /// In en, this message translates to:
  /// **'What stands out about {symbol}?'**
  String assistantAskOverview(String symbol);

  /// No description provided for @assistantAskRank.
  ///
  /// In en, this message translates to:
  /// **'Why does {symbol} have its current rank?'**
  String assistantAskRank(String symbol);

  /// No description provided for @assistantAskNews.
  ///
  /// In en, this message translates to:
  /// **'Recent news about {symbol}'**
  String assistantAskNews(String symbol);

  /// No description provided for @assistantAskScreen.
  ///
  /// In en, this message translates to:
  /// **'Which stocks have P/E under 10 and ROE above 15%?'**
  String get assistantAskScreen;

  /// No description provided for @assistantAskTest.
  ///
  /// In en, this message translates to:
  /// **'Is buying when RSI is below 30 profitable?'**
  String get assistantAskTest;

  /// No description provided for @assistantAskMonth.
  ///
  /// In en, this message translates to:
  /// **'Which months does VNINDEX usually rise?'**
  String get assistantAskMonth;

  /// No description provided for @assistantAskStreak.
  ///
  /// In en, this message translates to:
  /// **'What usually happens after {symbol} falls 5 sessions in a row?'**
  String assistantAskStreak(String symbol);

  /// No description provided for @assistantMoreRows.
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} rows are shown.'**
  String assistantMoreRows(int count);

  /// No description provided for @assistantPeriods.
  ///
  /// In en, this message translates to:
  /// **'P/E, ROE, EPS, revenue and profit use the last 4 quarters, or the latest annual report when quarters are missing.'**
  String get assistantPeriods;

  /// No description provided for @assistantSql.
  ///
  /// In en, this message translates to:
  /// **'Show the query'**
  String get assistantSql;

  /// No description provided for @assistantNoRows.
  ///
  /// In en, this message translates to:
  /// **'No matching rows.'**
  String get assistantNoRows;

  /// No description provided for @studyScope.
  ///
  /// In en, this message translates to:
  /// **'All liquid HOSE and HNX stocks'**
  String get studyScope;

  /// No description provided for @studyRule.
  ///
  /// In en, this message translates to:
  /// **'{conditions}. Buy the next session, hold {sessions} sessions.'**
  String studyRule(String conditions, int sessions);

  /// No description provided for @studyTrades.
  ///
  /// In en, this message translates to:
  /// **'Occurrences'**
  String get studyTrades;

  /// No description provided for @studyAverage.
  ///
  /// In en, this message translates to:
  /// **'Average return'**
  String get studyAverage;

  /// No description provided for @studyAfterCost.
  ///
  /// In en, this message translates to:
  /// **'After fees and tax'**
  String get studyAfterCost;

  /// No description provided for @studyWinRate.
  ///
  /// In en, this message translates to:
  /// **'Share with a gain'**
  String get studyWinRate;

  /// No description provided for @studyBaseline.
  ///
  /// In en, this message translates to:
  /// **'Buying on any day'**
  String get studyBaseline;

  /// No description provided for @studyIndex.
  ///
  /// In en, this message translates to:
  /// **'VNINDEX, same periods'**
  String get studyIndex;

  /// No description provided for @studyRange.
  ///
  /// In en, this message translates to:
  /// **'Best / worst'**
  String get studyRange;

  /// No description provided for @studyYears.
  ///
  /// In en, this message translates to:
  /// **'Average by year'**
  String get studyYears;

  /// No description provided for @studyVerdictFew.
  ///
  /// In en, this message translates to:
  /// **'Too few cases to conclude'**
  String get studyVerdictFew;

  /// No description provided for @studyVerdictNone.
  ///
  /// In en, this message translates to:
  /// **'No clear difference'**
  String get studyVerdictNone;

  /// No description provided for @studyVerdictBetter.
  ///
  /// In en, this message translates to:
  /// **'Better than any day'**
  String get studyVerdictBetter;

  /// No description provided for @studyVerdictWorse.
  ///
  /// In en, this message translates to:
  /// **'Worse than any day'**
  String get studyVerdictWorse;

  /// No description provided for @studyNote.
  ///
  /// In en, this message translates to:
  /// **'Data since 2016, excluding cash dividends and cases that cross a split date. The past does not guarantee the future.'**
  String get studyNote;

  /// No description provided for @studyMonth.
  ///
  /// In en, this message translates to:
  /// **'Month {month}'**
  String studyMonth(int month);

  /// No description provided for @studyMonthUp.
  ///
  /// In en, this message translates to:
  /// **'up {up}/{years} years'**
  String studyMonthUp(int up, int years);

  /// No description provided for @handbookTitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner’s guide'**
  String get handbookTitle;

  /// No description provided for @handbookShort.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get handbookShort;

  /// No description provided for @handbookIntro.
  ///
  /// In en, this message translates to:
  /// **'Never bought a stock? Start with the Basics, about 3 minutes. On other screens, tap (?) for an explanation.'**
  String get handbookIntro;

  /// No description provided for @handbookBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get handbookBasics;

  /// No description provided for @handbookPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices and charts'**
  String get handbookPrices;

  /// No description provided for @handbookValue.
  ///
  /// In en, this message translates to:
  /// **'Is a company expensive?'**
  String get handbookValue;

  /// No description provided for @handbookTools.
  ///
  /// In en, this message translates to:
  /// **'Tools in this app'**
  String get handbookTools;

  /// No description provided for @hintOpen.
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get hintOpen;

  /// No description provided for @hintMore.
  ///
  /// In en, this message translates to:
  /// **'Open the full guide'**
  String get hintMore;

  /// No description provided for @rankingShort.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get rankingShort;

  /// No description provided for @backtestShort.
  ///
  /// In en, this message translates to:
  /// **'Backtest'**
  String get backtestShort;

  /// No description provided for @chartIndicators.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get chartIndicators;

  /// No description provided for @candleOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get candleOpen;

  /// No description provided for @candleHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get candleHigh;

  /// No description provided for @candleLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get candleLow;

  /// No description provided for @candleClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get candleClose;

  /// No description provided for @candleChange.
  ///
  /// In en, this message translates to:
  /// **'Vs previous'**
  String get candleChange;

  /// No description provided for @candleVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get candleVolume;

  /// No description provided for @candlePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous candle'**
  String get candlePrevious;

  /// No description provided for @candleNext.
  ///
  /// In en, this message translates to:
  /// **'Next candle'**
  String get candleNext;

  /// No description provided for @chartZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get chartZoomIn;

  /// No description provided for @chartZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get chartZoomOut;

  /// No description provided for @chartPrice.
  ///
  /// In en, this message translates to:
  /// **'Price chart'**
  String get chartPrice;

  /// No description provided for @foreignShares.
  ///
  /// In en, this message translates to:
  /// **'Foreign {value} shares'**
  String foreignShares(String value);

  /// No description provided for @termStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stocks and codes'**
  String get termStockTitle;

  /// No description provided for @termStockBody.
  ///
  /// In en, this message translates to:
  /// **'Buying a stock means owning a small part of a company. Each company has a code, such as FPT or VNM. You gain when the price rises and you sell, or when the company pays dividends. The price can also fall, and you lose money.'**
  String get termStockBody;

  /// No description provided for @termExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'HOSE, HNX, UPCOM'**
  String get termExchangeTitle;

  /// No description provided for @termExchangeBody.
  ///
  /// In en, this message translates to:
  /// **'The three places stocks trade in Vietnam. HOSE has many large companies and the strictest listing rules. HNX is in the middle. UPCOM is easier to join, moves more, and many of its stocks trade rarely.'**
  String get termExchangeBody;

  /// No description provided for @termMarketIndexTitle.
  ///
  /// In en, this message translates to:
  /// **'VNINDEX and other indexes'**
  String get termMarketIndexTitle;

  /// No description provided for @termMarketIndexBody.
  ///
  /// In en, this message translates to:
  /// **'One number showing whether a group of stocks is rising or falling. VNINDEX covers all of HOSE, VN30 covers 30 large stocks. A rising VNINDEX does not mean your stock is rising.'**
  String get termMarketIndexBody;

  /// No description provided for @termSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Trading session'**
  String get termSessionTitle;

  /// No description provided for @termSessionBody.
  ///
  /// In en, this message translates to:
  /// **'One day the market is open, Monday to Friday, about 9:00 to 15:00 with a lunch break. \"5 sessions\" is 5 trading days, about a week. What you buy today can be sold about 2 sessions later.'**
  String get termSessionBody;

  /// No description provided for @termVolumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Volume and liquidity'**
  String get termVolumeTitle;

  /// No description provided for @termVolumeBody.
  ///
  /// In en, this message translates to:
  /// **'Volume is the number of shares traded, liquidity is the money involved. The larger, the easier to buy and sell. Stocks with very low volume can be hard to sell and their price is easy to push around.'**
  String get termVolumeBody;

  /// No description provided for @termRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Before buying for real'**
  String get termRiskTitle;

  /// No description provided for @termRiskBody.
  ///
  /// In en, this message translates to:
  /// **'Use only spare money and never borrow to buy. Do not put everything in one stock. Decide in advance how much loss you can take, and stick to it. Be wary of groups promising sure gains: nobody knows tomorrow’s price.'**
  String get termRiskBody;

  /// No description provided for @termPriceLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ceiling, floor, reference'**
  String get termPriceLimitsTitle;

  /// No description provided for @termPriceLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'The reference is the base price of the day, usually the previous close. The ceiling and floor are the highest and lowest prices allowed that day: about 7% on HOSE, 10% on HNX, 15% on UPCOM. Purple is ceiling, blue is floor, yellow is unchanged, green is up, red is down.'**
  String get termPriceLimitsBody;

  /// No description provided for @termCandleTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading a candle chart'**
  String get termCandleTitle;

  /// No description provided for @termCandleBody.
  ///
  /// In en, this message translates to:
  /// **'Each candle is a period, such as one day. The body joins the opening and closing price: green closed higher, red closed lower. The thin lines are the highest and lowest prices. The bars below are volume. Tap a candle to see its numbers, tap again to clear.'**
  String get termCandleBody;

  /// No description provided for @termBreadthTitle.
  ///
  /// In en, this message translates to:
  /// **'Market breadth'**
  String get termBreadthTitle;

  /// No description provided for @termBreadthBody.
  ///
  /// In en, this message translates to:
  /// **'Counts how many stocks rose, stayed flat and fell. If the index rises while most stocks fall, a few large stocks are usually lifting it and the rest are weaker than it looks.'**
  String get termBreadthBody;

  /// No description provided for @termForeignTitle.
  ///
  /// In en, this message translates to:
  /// **'Foreign investors'**
  String get termForeignTitle;

  /// No description provided for @termForeignBody.
  ///
  /// In en, this message translates to:
  /// **'\"Net\" is what they bought minus what they sold: positive means they bought more, negative means they sold more. Many people watch it, but foreign buying does not guarantee a rise.'**
  String get termForeignBody;

  /// No description provided for @termHeatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Industries and themes'**
  String get termHeatmapTitle;

  /// No description provided for @termHeatmapBody.
  ///
  /// In en, this message translates to:
  /// **'An industry groups companies in the same business. A theme groups stocks that share one story and may span several industries. The % is the overall move, with heavily traded stocks counting more. The last line shows money traded, then rising and falling stocks. Top gains and Top losses skip groups with almost no trading. Tap a tile to see its stocks.'**
  String get termHeatmapBody;

  /// No description provided for @termPeTitle.
  ///
  /// In en, this message translates to:
  /// **'P/E'**
  String get termPeTitle;

  /// No description provided for @termPeBody.
  ///
  /// In en, this message translates to:
  /// **'How many times yearly profit the price is. A P/E of 10 means you pay 10 for every 1 of yearly profit. Low often means cheap, but the company may be in trouble. Compare within the same industry.'**
  String get termPeBody;

  /// No description provided for @termPbTitle.
  ///
  /// In en, this message translates to:
  /// **'P/B'**
  String get termPbTitle;

  /// No description provided for @termPbBody.
  ///
  /// In en, this message translates to:
  /// **'How many times net assets per share (assets minus debt) the price is. Below 1 means the price is under book value. Often used for banks.'**
  String get termPbBody;

  /// No description provided for @termRoeTitle.
  ///
  /// In en, this message translates to:
  /// **'ROE'**
  String get termRoeTitle;

  /// No description provided for @termRoeBody.
  ///
  /// In en, this message translates to:
  /// **'How much yearly profit each 100 of shareholder money earns. ROE of 20% means a profit of 20. Higher is better, but heavy borrowing can also raise it.'**
  String get termRoeBody;

  /// No description provided for @termEpsTitle.
  ///
  /// In en, this message translates to:
  /// **'EPS'**
  String get termEpsTitle;

  /// No description provided for @termEpsBody.
  ///
  /// In en, this message translates to:
  /// **'Yearly profit per share, in dong. EPS rising steadily over the years suggests the business is improving.'**
  String get termEpsBody;

  /// No description provided for @termBvpsTitle.
  ///
  /// In en, this message translates to:
  /// **'BVPS'**
  String get termBvpsTitle;

  /// No description provided for @termBvpsBody.
  ///
  /// In en, this message translates to:
  /// **'The company’s net assets per share, its book value. Price divided by BVPS gives P/B.'**
  String get termBvpsBody;

  /// No description provided for @termMarketCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get termMarketCapTitle;

  /// No description provided for @termMarketCapBody.
  ///
  /// In en, this message translates to:
  /// **'Price times the number of shares: what the whole company is worth on the market. Larger companies usually move less. A high share price does not mean a larger company.'**
  String get termMarketCapBody;

  /// No description provided for @termDividendTitle.
  ///
  /// In en, this message translates to:
  /// **'Dividends and splits'**
  String get termDividendTitle;

  /// No description provided for @termDividendBody.
  ///
  /// In en, this message translates to:
  /// **'A dividend is profit paid to shareholders, in cash or extra shares. On the ex-date the price is usually lowered to match, so a drop that day is not necessarily bad news.'**
  String get termDividendBody;

  /// No description provided for @termSignalTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical signal'**
  String get termSignalTitle;

  /// No description provided for @termSignalBody.
  ///
  /// In en, this message translates to:
  /// **'An automatic reading of recent prices. RSI of 70 or more is overbought, 30 or less is oversold. A price above its 20-session average with rising momentum is an uptrend, the opposite is a downtrend. It describes the past and is not advice.'**
  String get termSignalBody;

  /// No description provided for @termForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Price forecast'**
  String get termForecastTitle;

  /// No description provided for @termForecastBody.
  ///
  /// In en, this message translates to:
  /// **'A model learns from past prices to guess the next few sessions. \"Confidence\" is its own score: 45% means even the model is unsure. Its error is about the same as guessing no change, so do not trade on this number alone.'**
  String get termForecastBody;

  /// No description provided for @termRankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Model ranking'**
  String get termRankingTitle;

  /// No description provided for @termRankingBody.
  ///
  /// In en, this message translates to:
  /// **'A model scores easily traded stocks and sorts them. ▲ raised the score, ▼ lowered it. DL is a neural network and LightGBM uses decision trees: two ways of scoring. A high rank can still lose money.'**
  String get termRankingBody;

  /// No description provided for @termPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Return, Sharpe, deepest drop'**
  String get termPerformanceTitle;

  /// No description provided for @termPerformanceBody.
  ///
  /// In en, this message translates to:
  /// **'Return is the average gain per year. Deepest drop is the largest fall from a peak: −52% means 100 million once became 48 million. Sharpe compares gain with risk: above 1 is decent, near 0 or negative is not worth it.'**
  String get termPerformanceBody;

  /// No description provided for @termPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice before real money'**
  String get termPracticeTitle;

  /// No description provided for @termPracticeBody.
  ///
  /// In en, this message translates to:
  /// **'Practice trade: go back to a past day, pretend to buy and see the result. Virtual portfolio: log pretend trades and follow them at current prices. Backtest: try a trading rule on past prices. None of them use real money.'**
  String get termPracticeBody;

  /// No description provided for @marketLive.
  ///
  /// In en, this message translates to:
  /// **'Trading'**
  String get marketLive;

  /// No description provided for @marketClosed.
  ///
  /// In en, this message translates to:
  /// **'Market closed'**
  String get marketClosed;

  /// No description provided for @marketDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get marketDisconnected;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// No description provided for @watchlistLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get watchlistLists;

  /// No description provided for @loginSkip.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get loginSkip;

  /// No description provided for @sessionEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended'**
  String get sessionEndedTitle;

  /// No description provided for @sessionEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use all features.'**
  String get sessionEndedMessage;

  /// No description provided for @alertStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get alertStatusActive;

  /// No description provided for @alertStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get alertStatusPaused;

  /// No description provided for @alertStatusTriggered.
  ///
  /// In en, this message translates to:
  /// **'Triggered'**
  String get alertStatusTriggered;

  /// No description provided for @digestTitle.
  ///
  /// In en, this message translates to:
  /// **'Closing brief'**
  String get digestTitle;

  /// No description provided for @digestTerms.
  ///
  /// In en, this message translates to:
  /// **'What do these terms mean?'**
  String get digestTerms;

  /// No description provided for @digestMine.
  ///
  /// In en, this message translates to:
  /// **'Your stocks'**
  String get digestMine;

  /// No description provided for @digestMineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow a stock or add a trade to the virtual portfolio and it will show here.'**
  String get digestMineEmpty;

  /// No description provided for @digestTelegram.
  ///
  /// In en, this message translates to:
  /// **'Send to Telegram every session'**
  String get digestTelegram;

  /// No description provided for @digestTelegramNote.
  ///
  /// In en, this message translates to:
  /// **'On trading afternoons you get this brief with your own stocks.'**
  String get digestTelegramNote;

  /// No description provided for @digestTelegramUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Turned on, but no Telegram is linked yet, so nothing can be sent. After linking, pull down to refresh.'**
  String get digestTelegramUnlinked;

  /// No description provided for @digestLink.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram'**
  String get digestLink;

  /// No description provided for @digestGuest.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your own stocks and get this brief on Telegram.'**
  String get digestGuest;

  /// No description provided for @digestAiNote.
  ///
  /// In en, this message translates to:
  /// **'Written by AI from session data and may be wrong. Not investment advice.'**
  String get digestAiNote;

  /// No description provided for @digestDataNote.
  ///
  /// In en, this message translates to:
  /// **'Built automatically from session data. Not investment advice.'**
  String get digestDataNote;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'AI portfolio review'**
  String get reviewTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In en, this message translates to:
  /// **'See where your money is concentrated, what drags it down, and how it compares with VNINDEX.'**
  String get reviewIntro;

  /// No description provided for @reviewAsk.
  ///
  /// In en, this message translates to:
  /// **'Review my portfolio'**
  String get reviewAsk;

  /// No description provided for @reviewNoComment.
  ///
  /// In en, this message translates to:
  /// **'AI could not write an explanation right now. The points above are computed by the app and still hold.'**
  String get reviewNoComment;

  /// No description provided for @reviewNote.
  ///
  /// In en, this message translates to:
  /// **'The comment is written by AI and may be wrong. Not investment advice.'**
  String get reviewNote;

  /// No description provided for @reviewSingleStock.
  ///
  /// In en, this message translates to:
  /// **'{symbol} makes up {pct}% of the portfolio'**
  String reviewSingleStock(String symbol, String pct);

  /// No description provided for @reviewIndustry.
  ///
  /// In en, this message translates to:
  /// **'{name} makes up {pct}% of the portfolio'**
  String reviewIndustry(String name, String pct);

  /// No description provided for @reviewFewStocks.
  ///
  /// In en, this message translates to:
  /// **'Only {count} stocks, so one falling hits the whole portfolio'**
  String reviewFewStocks(int count);

  /// No description provided for @reviewSpreadOut.
  ///
  /// In en, this message translates to:
  /// **'Money is spread over {count} industries'**
  String reviewSpreadOut(int count);

  /// No description provided for @reviewBiggestLoss.
  ///
  /// In en, this message translates to:
  /// **'{symbol} is the biggest loss: −{pct}%, {amount}'**
  String reviewBiggestLoss(String symbol, String pct, String amount);

  /// No description provided for @reviewBiggestGain.
  ///
  /// In en, this message translates to:
  /// **'{symbol} is the biggest gain: +{pct}%, {amount}'**
  String reviewBiggestGain(String symbol, String pct, String amount);

  /// No description provided for @reviewBeatsIndex.
  ///
  /// In en, this message translates to:
  /// **'{amount} better than the same money in VNINDEX'**
  String reviewBeatsIndex(String amount);

  /// No description provided for @reviewTrailsIndex.
  ///
  /// In en, this message translates to:
  /// **'{amount} worse than the same money in VNINDEX'**
  String reviewTrailsIndex(String amount);

  /// No description provided for @reviewThinTrading.
  ///
  /// In en, this message translates to:
  /// **'{symbol} trades very little and may be hard to sell'**
  String reviewThinTrading(String symbol);

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner path'**
  String get learnTitle;

  /// No description provided for @learnShort.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get learnShort;

  /// No description provided for @learnIntro.
  ///
  /// In en, this message translates to:
  /// **'Six short lessons: read, answer two questions, then try it in the app. No real money.'**
  String get learnIntro;

  /// No description provided for @learnAllDone.
  ///
  /// In en, this message translates to:
  /// **'You finished all six lessons. Keep practising with the virtual portfolio before using real money.'**
  String get learnAllDone;

  /// No description provided for @learnProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons done'**
  String learnProgress(int done, int total);

  /// No description provided for @learnLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String learnLesson(int number);

  /// No description provided for @learnHandbook.
  ///
  /// In en, this message translates to:
  /// **'Open the glossary'**
  String get learnHandbook;

  /// No description provided for @learnDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get learnDone;

  /// No description provided for @learnTaskLeft.
  ///
  /// In en, this message translates to:
  /// **'Task left'**
  String get learnTaskLeft;

  /// No description provided for @learnMinutes.
  ///
  /// In en, this message translates to:
  /// **'About 3 minutes'**
  String get learnMinutes;

  /// No description provided for @learnRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get learnRead;

  /// No description provided for @learnQuiz.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get learnQuiz;

  /// No description provided for @learnTask.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get learnTask;

  /// No description provided for @learnTaskGo.
  ///
  /// In en, this message translates to:
  /// **'Do it now'**
  String get learnTaskGo;

  /// No description provided for @learnTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not quite, try again.'**
  String get learnTryAgain;

  /// No description provided for @learnNext.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get learnNext;

  /// No description provided for @learnFinish.
  ///
  /// In en, this message translates to:
  /// **'Back to lessons'**
  String get learnFinish;

  /// No description provided for @lessonBasicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stocks and the market'**
  String get lessonBasicsTitle;

  /// No description provided for @lessonBasicsTask.
  ///
  /// In en, this message translates to:
  /// **'Open VNINDEX to see whether the HOSE exchange went up or down.'**
  String get lessonBasicsTask;

  /// No description provided for @lessonBasicsQ1.
  ///
  /// In en, this message translates to:
  /// **'What does buying 100 FPT shares mean?'**
  String get lessonBasicsQ1;

  /// No description provided for @lessonBasicsQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. You are one of the owners: you share the gains, and the losses when the price falls.'**
  String get lessonBasicsQ1Why;

  /// No description provided for @lessonBasicsQ1A.
  ///
  /// In en, this message translates to:
  /// **'Lending money to FPT'**
  String get lessonBasicsQ1A;

  /// No description provided for @lessonBasicsQ1B.
  ///
  /// In en, this message translates to:
  /// **'Owning a small part of FPT'**
  String get lessonBasicsQ1B;

  /// No description provided for @lessonBasicsQ1C.
  ///
  /// In en, this message translates to:
  /// **'Ordering FPT products'**
  String get lessonBasicsQ1C;

  /// No description provided for @lessonBasicsQ2.
  ///
  /// In en, this message translates to:
  /// **'VNINDEX is up 1%. Which is true?'**
  String get lessonBasicsQ2;

  /// No description provided for @lessonBasicsQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. The index is an overall figure; the stock you hold can still fall.'**
  String get lessonBasicsQ2Why;

  /// No description provided for @lessonBasicsQ2A.
  ///
  /// In en, this message translates to:
  /// **'Every stock is up 1%'**
  String get lessonBasicsQ2A;

  /// No description provided for @lessonBasicsQ2B.
  ///
  /// In en, this message translates to:
  /// **'It will rise again tomorrow'**
  String get lessonBasicsQ2B;

  /// No description provided for @lessonBasicsQ2C.
  ///
  /// In en, this message translates to:
  /// **'HOSE rose overall, single stocks may differ'**
  String get lessonBasicsQ2C;

  /// No description provided for @lessonPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading prices'**
  String get lessonPricesTitle;

  /// No description provided for @lessonPricesTask.
  ///
  /// In en, this message translates to:
  /// **'Open FPT and find its ceiling, floor and volume.'**
  String get lessonPricesTask;

  /// No description provided for @lessonPricesQ1.
  ///
  /// In en, this message translates to:
  /// **'A HOSE stock has a reference price of 50,000 VND. About how high can it go today?'**
  String get lessonPricesQ1;

  /// No description provided for @lessonPricesQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. HOSE allows up to 7%: 50,000 + 3,500.'**
  String get lessonPricesQ1Why;

  /// No description provided for @lessonPricesQ1A.
  ///
  /// In en, this message translates to:
  /// **'53,500 VND'**
  String get lessonPricesQ1A;

  /// No description provided for @lessonPricesQ1B.
  ///
  /// In en, this message translates to:
  /// **'55,000 VND'**
  String get lessonPricesQ1B;

  /// No description provided for @lessonPricesQ1C.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get lessonPricesQ1C;

  /// No description provided for @lessonPricesQ2.
  ///
  /// In en, this message translates to:
  /// **'The price jumped but only a few hundred shares traded. What does it tell you?'**
  String get lessonPricesQ2;

  /// No description provided for @lessonPricesQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. With few traders one small order moves the price, and you may not find a buyer later.'**
  String get lessonPricesQ2Why;

  /// No description provided for @lessonPricesQ2A.
  ///
  /// In en, this message translates to:
  /// **'Many people want to buy'**
  String get lessonPricesQ2A;

  /// No description provided for @lessonPricesQ2B.
  ///
  /// In en, this message translates to:
  /// **'Only a few people traded, so the price means little'**
  String get lessonPricesQ2B;

  /// No description provided for @lessonPricesQ2C.
  ///
  /// In en, this message translates to:
  /// **'The company just made a big profit'**
  String get lessonPricesQ2C;

  /// No description provided for @lessonChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading candles'**
  String get lessonChartTitle;

  /// No description provided for @lessonChartTask.
  ///
  /// In en, this message translates to:
  /// **'Open the VNM chart and tap a candle to see that day.'**
  String get lessonChartTask;

  /// No description provided for @lessonChartQ1.
  ///
  /// In en, this message translates to:
  /// **'What does a green daily candle tell you?'**
  String get lessonChartQ1;

  /// No description provided for @lessonChartQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. The colour describes that day only; it does not predict the next.'**
  String get lessonChartQ1Why;

  /// No description provided for @lessonChartQ1A.
  ///
  /// In en, this message translates to:
  /// **'It closed higher than it opened'**
  String get lessonChartQ1A;

  /// No description provided for @lessonChartQ1B.
  ///
  /// In en, this message translates to:
  /// **'The price will rise tomorrow'**
  String get lessonChartQ1B;

  /// No description provided for @lessonChartQ1C.
  ///
  /// In en, this message translates to:
  /// **'Volume was very high that day'**
  String get lessonChartQ1C;

  /// No description provided for @lessonChartQ2.
  ///
  /// In en, this message translates to:
  /// **'A candle has a very long thin line on top. What happened that day?'**
  String get lessonChartQ2;

  /// No description provided for @lessonChartQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. The tip is the day’s high, while the body stops at the lower close.'**
  String get lessonChartQ2Why;

  /// No description provided for @lessonChartQ2A.
  ///
  /// In en, this message translates to:
  /// **'The price rose until the close'**
  String get lessonChartQ2A;

  /// No description provided for @lessonChartQ2B.
  ///
  /// In en, this message translates to:
  /// **'Nobody traded'**
  String get lessonChartQ2B;

  /// No description provided for @lessonChartQ2C.
  ///
  /// In en, this message translates to:
  /// **'The price went high, then fell back before the close'**
  String get lessonChartQ2C;

  /// No description provided for @lessonValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Cheap or expensive'**
  String get lessonValueTitle;

  /// No description provided for @lessonValueTask.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI assistant: \"Is the P/E of FPT high or low?\"'**
  String get lessonValueTask;

  /// No description provided for @lessonValueQ1.
  ///
  /// In en, this message translates to:
  /// **'What does a P/E of 10 mean?'**
  String get lessonValueQ1;

  /// No description provided for @lessonValueQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. P/E compares price with profit, so stocks at different prices can be compared.'**
  String get lessonValueQ1Why;

  /// No description provided for @lessonValueQ1A.
  ///
  /// In en, this message translates to:
  /// **'The company earns 10% a year'**
  String get lessonValueQ1A;

  /// No description provided for @lessonValueQ1B.
  ///
  /// In en, this message translates to:
  /// **'You pay 10 for every 1 of yearly profit'**
  String get lessonValueQ1B;

  /// No description provided for @lessonValueQ1C.
  ///
  /// In en, this message translates to:
  /// **'The price will rise tenfold'**
  String get lessonValueQ1C;

  /// No description provided for @lessonValueQ2.
  ///
  /// In en, this message translates to:
  /// **'A stock has a much lower P/E than its industry. So?'**
  String get lessonValueQ2;

  /// No description provided for @lessonValueQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. A low figure is a reason to look closer, not a conclusion.'**
  String get lessonValueQ2Why;

  /// No description provided for @lessonValueQ2A.
  ///
  /// In en, this message translates to:
  /// **'It may be cheap, or the company may be in trouble'**
  String get lessonValueQ2A;

  /// No description provided for @lessonValueQ2B.
  ///
  /// In en, this message translates to:
  /// **'It is surely a bargain'**
  String get lessonValueQ2B;

  /// No description provided for @lessonValueQ2C.
  ///
  /// In en, this message translates to:
  /// **'It will surely go bankrupt'**
  String get lessonValueQ2C;

  /// No description provided for @lessonRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your money first'**
  String get lessonRiskTitle;

  /// No description provided for @lessonRiskTask.
  ///
  /// In en, this message translates to:
  /// **'See how often the forecast is right, and why not to rely on it.'**
  String get lessonRiskTask;

  /// No description provided for @lessonRiskQ1.
  ///
  /// In en, this message translates to:
  /// **'Which one lowers your risk?'**
  String get lessonRiskQ1;

  /// No description provided for @lessonRiskQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. If one stock falls hard, the rest cushion you.'**
  String get lessonRiskQ1Why;

  /// No description provided for @lessonRiskQ1A.
  ///
  /// In en, this message translates to:
  /// **'Put everything in the safest stock'**
  String get lessonRiskQ1A;

  /// No description provided for @lessonRiskQ1B.
  ///
  /// In en, this message translates to:
  /// **'Borrow to buy more'**
  String get lessonRiskQ1B;

  /// No description provided for @lessonRiskQ1C.
  ///
  /// In en, this message translates to:
  /// **'Spread money over several stocks and industries'**
  String get lessonRiskQ1C;

  /// No description provided for @lessonRiskQ2.
  ///
  /// In en, this message translates to:
  /// **'A chat group promises a sure 30% a month. What do you think?'**
  String get lessonRiskQ2;

  /// No description provided for @lessonRiskQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. Higher returns always come with higher risk.'**
  String get lessonRiskQ2Why;

  /// No description provided for @lessonRiskQ2A.
  ///
  /// In en, this message translates to:
  /// **'A scam sign: nobody knows prices for sure'**
  String get lessonRiskQ2A;

  /// No description provided for @lessonRiskQ2B.
  ///
  /// In en, this message translates to:
  /// **'A rare chance, join early'**
  String get lessonRiskQ2B;

  /// No description provided for @lessonRiskQ2C.
  ///
  /// In en, this message translates to:
  /// **'Safe if many people joined'**
  String get lessonRiskQ2C;

  /// No description provided for @lessonPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practise trading'**
  String get lessonPracticeTitle;

  /// No description provided for @lessonPracticeTask.
  ///
  /// In en, this message translates to:
  /// **'Record your first purchase in the virtual portfolio. The lesson is done once it has a trade.'**
  String get lessonPracticeTask;

  /// No description provided for @lessonPracticeQ1.
  ///
  /// In en, this message translates to:
  /// **'How much real money does a virtual purchase cost?'**
  String get lessonPracticeQ1;

  /// No description provided for @lessonPracticeQ1Why.
  ///
  /// In en, this message translates to:
  /// **'Right. It is a simulation to practise and to see how you react to losses.'**
  String get lessonPracticeQ1Why;

  /// No description provided for @lessonPracticeQ1A.
  ///
  /// In en, this message translates to:
  /// **'The share price'**
  String get lessonPracticeQ1A;

  /// No description provided for @lessonPracticeQ1B.
  ///
  /// In en, this message translates to:
  /// **'Only the 0.15% fee'**
  String get lessonPracticeQ1B;

  /// No description provided for @lessonPracticeQ1C.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get lessonPracticeQ1C;

  /// No description provided for @lessonPracticeQ2.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio gained 5% while VNINDEX rose 12%. What does it mean?'**
  String get lessonPracticeQ2;

  /// No description provided for @lessonPracticeQ2Why.
  ///
  /// In en, this message translates to:
  /// **'Right. Comparing with VNINDEX shows whether you chose well or the whole market rose.'**
  String get lessonPracticeQ2Why;

  /// No description provided for @lessonPracticeQ2A.
  ///
  /// In en, this message translates to:
  /// **'You picked stocks very well'**
  String get lessonPracticeQ2A;

  /// No description provided for @lessonPracticeQ2B.
  ///
  /// In en, this message translates to:
  /// **'A gain, but below the market'**
  String get lessonPracticeQ2B;

  /// No description provided for @lessonPracticeQ2C.
  ///
  /// In en, this message translates to:
  /// **'VNINDEX is wrong'**
  String get lessonPracticeQ2C;

  /// No description provided for @calendarYearData.
  ///
  /// In en, this message translates to:
  /// **'Economic data for Q4 and full year {year}'**
  String calendarYearData(int year);

  /// No description provided for @calendarQuarterData.
  ///
  /// In en, this message translates to:
  /// **'Economic data for Q{quarter} {year}'**
  String calendarQuarterData(String quarter, int year);

  /// No description provided for @calendarMonthData.
  ///
  /// In en, this message translates to:
  /// **'Economic data for {month}/{year}'**
  String calendarMonthData(int month, int year);

  /// No description provided for @calendarIntro.
  ///
  /// In en, this message translates to:
  /// **'On this day the statistics office publishes the data below. Tap a group to see everything in it, then a line to see its figures.'**
  String get calendarIntro;

  /// No description provided for @calendarGrowth.
  ///
  /// In en, this message translates to:
  /// **'Economic growth'**
  String get calendarGrowth;

  /// No description provided for @calendarGrowthWhy.
  ///
  /// In en, this message translates to:
  /// **'How fast the economy is growing. Fast growth usually helps companies.'**
  String get calendarGrowthWhy;

  /// No description provided for @calendarPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices and exchange rate'**
  String get calendarPrices;

  /// No description provided for @calendarPricesWhy.
  ///
  /// In en, this message translates to:
  /// **'Fast-rising prices can push interest rates up, which usually makes stocks less attractive.'**
  String get calendarPricesWhy;

  /// No description provided for @calendarInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment and budget'**
  String get calendarInvestment;

  /// No description provided for @calendarInvestmentWhy.
  ///
  /// In en, this message translates to:
  /// **'Money spent on building and expanding. Matters for construction, materials and industrial parks.'**
  String get calendarInvestmentWhy;

  /// No description provided for @calendarJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs and population'**
  String get calendarJobs;

  /// No description provided for @calendarJobsWhy.
  ///
  /// In en, this message translates to:
  /// **'When more people have work and incomes rise, spending usually rises.'**
  String get calendarJobsWhy;

  /// No description provided for @calendarTrade.
  ///
  /// In en, this message translates to:
  /// **'Exports and imports'**
  String get calendarTrade;

  /// No description provided for @calendarTradeWhy.
  ///
  /// In en, this message translates to:
  /// **'Goods sold to and bought from abroad. Matters for seafood, textiles, wood and ports.'**
  String get calendarTradeWhy;

  /// No description provided for @calendarConsumption.
  ///
  /// In en, this message translates to:
  /// **'Shopping and travel'**
  String get calendarConsumption;

  /// No description provided for @calendarConsumptionWhy.
  ///
  /// In en, this message translates to:
  /// **'How much people spend. Matters for retail, tourism and airlines.'**
  String get calendarConsumptionWhy;

  /// No description provided for @calendarProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get calendarProduction;

  /// No description provided for @calendarProductionWhy.
  ///
  /// In en, this message translates to:
  /// **'How much factories and farms make. Matters for steel, power, chemicals and farm goods.'**
  String get calendarProductionWhy;

  /// No description provided for @calendarOther.
  ///
  /// In en, this message translates to:
  /// **'Other data'**
  String get calendarOther;

  /// No description provided for @calendarOtherWhy.
  ///
  /// In en, this message translates to:
  /// **'Everything else published on the same day.'**
  String get calendarOtherWhy;

  /// No description provided for @themeSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {name}'**
  String themeSource(String name);

  /// No description provided for @themesTitle.
  ///
  /// In en, this message translates to:
  /// **'Market themes'**
  String get themesTitle;

  /// No description provided for @themeNew.
  ///
  /// In en, this message translates to:
  /// **'Add theme'**
  String get themeNew;

  /// No description provided for @themeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit theme'**
  String get themeEdit;

  /// No description provided for @themeName.
  ///
  /// In en, this message translates to:
  /// **'Theme name'**
  String get themeName;

  /// No description provided for @themeNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Industrial parks'**
  String get themeNameHint;

  /// No description provided for @themeSourceName.
  ///
  /// In en, this message translates to:
  /// **'Source and date'**
  String get themeSourceName;

  /// No description provided for @themeSourceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mirae Asset, 7/2026'**
  String get themeSourceNameHint;

  /// No description provided for @themeSourceLink.
  ///
  /// In en, this message translates to:
  /// **'Link to the original'**
  String get themeSourceLink;

  /// No description provided for @themeSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols ({count}), tap one to remove it'**
  String themeSymbols(int count);

  /// No description provided for @themeSymbolsHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste symbols'**
  String get themeSymbolsHint;

  /// No description provided for @themeAddSymbol.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get themeAddSymbol;

  /// No description provided for @themeRemoveSymbol.
  ///
  /// In en, this message translates to:
  /// **'Remove {code}'**
  String themeRemoveSymbol(String code);

  /// No description provided for @themeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this theme'**
  String get themeDelete;

  /// No description provided for @themeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete theme \"{name}\"?'**
  String themeDeleteTitle(String name);

  /// No description provided for @themeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The theme disappears for every user. The stocks themselves are not affected. This cannot be undone.'**
  String get themeDeleteBody;

  /// No description provided for @economyTitle.
  ///
  /// In en, this message translates to:
  /// **'Key figures'**
  String get economyTitle;

  /// No description provided for @economyUnit.
  ///
  /// In en, this message translates to:
  /// **'Versus a year earlier'**
  String get economyUnit;

  /// No description provided for @economyThis.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get economyThis;

  /// No description provided for @economyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get economyPrevious;

  /// No description provided for @economyPending.
  ///
  /// In en, this message translates to:
  /// **'Not yet out'**
  String get economyPending;

  /// No description provided for @economyNote.
  ///
  /// In en, this message translates to:
  /// **'First figures from the National Statistics Office report; they may be revised later. Tap a row to see the original sentence.'**
  String get economyNote;

  /// No description provided for @economyQuote.
  ///
  /// In en, this message translates to:
  /// **'The report says: “{quote}”'**
  String economyQuote(String quote);

  /// No description provided for @economyName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, GDP{GDP growth (quarter)} CPI{Inflation (CPI)} INDUSTRY{Industrial output, year to date} RETAIL{Retail and services} EXPORT{Exports} TRADE_BALANCE{Trade balance} other{Other figure}}'**
  String economyName(String code);

  /// No description provided for @economySurplus.
  ///
  /// In en, this message translates to:
  /// **'Surplus \${value}bn'**
  String economySurplus(String value);

  /// No description provided for @economyDeficit.
  ///
  /// In en, this message translates to:
  /// **'Deficit \${value}bn'**
  String economyDeficit(String value);

  /// No description provided for @examIntro.
  ///
  /// In en, this message translates to:
  /// **'The AI learned only from data up to the end of 2025, then predicted each 2026 session it had never seen. Here is how it scored.'**
  String get examIntro;

  /// No description provided for @examHorizon.
  ///
  /// In en, this message translates to:
  /// **'After {count} sessions'**
  String examHorizon(int count);

  /// No description provided for @examHeadline.
  ///
  /// In en, this message translates to:
  /// **'Right direction {hits} times out of 100'**
  String examHeadline(int hits);

  /// No description provided for @examAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get examAi;

  /// No description provided for @examAlwaysFlat.
  ///
  /// In en, this message translates to:
  /// **'Always saying “flat”'**
  String get examAlwaysFlat;

  /// No description provided for @examRandom.
  ///
  /// In en, this message translates to:
  /// **'Random guess'**
  String get examRandom;

  /// No description provided for @examBasis.
  ///
  /// In en, this message translates to:
  /// **'Based on {count} predictions. These were scored afterwards; they were not published in advance.'**
  String examBasis(String count);

  /// No description provided for @examCallsTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened when the AI said…'**
  String get examCallsTitle;

  /// No description provided for @examCallsNote.
  ///
  /// In en, this message translates to:
  /// **'Each bar shows where the price really went.'**
  String get examCallsNote;

  /// No description provided for @examUp.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get examUp;

  /// No description provided for @examFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get examFlat;

  /// No description provided for @examDown.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get examDown;

  /// No description provided for @examCall.
  ///
  /// In en, this message translates to:
  /// **'AI said “{said}”: right {hits} times out of 100'**
  String examCall(String said, int hits);

  /// No description provided for @examCallDetail.
  ///
  /// In en, this message translates to:
  /// **'Actually up {up}%, flat {flat}%, down {down}%'**
  String examCallDetail(int up, int flat, int down);

  /// No description provided for @examPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Predicting the price'**
  String get examPriceTitle;

  /// No description provided for @examPrice.
  ///
  /// In en, this message translates to:
  /// **'The AI price is off by {ai}% on average. Simply using today’s price is off by {naive}%.'**
  String examPrice(String ai, String naive);

  /// No description provided for @examPriceSame.
  ///
  /// In en, this message translates to:
  /// **'The two are about equal: do not rely on the exact price the AI gives.'**
  String get examPriceSame;

  /// No description provided for @examPriceBetter.
  ///
  /// In en, this message translates to:
  /// **'The AI price is closer.'**
  String get examPriceBetter;

  /// No description provided for @examPriceWorse.
  ///
  /// In en, this message translates to:
  /// **'The AI price is worse; do not rely on it.'**
  String get examPriceWorse;

  /// No description provided for @examRankingTitle.
  ///
  /// In en, this message translates to:
  /// **'What if you bought the AI ranking'**
  String get examRankingTitle;

  /// No description provided for @examRanking.
  ///
  /// In en, this message translates to:
  /// **'Simulated since the start of 2026: AI portfolio {ai}, VNINDEX {index}.'**
  String examRanking(String ai, String index);

  /// No description provided for @examRankingNote.
  ///
  /// In en, this message translates to:
  /// **'This is a simulation, not real money. Past results do not guarantee the future.'**
  String get examRankingNote;

  /// No description provided for @examOpenRanking.
  ///
  /// In en, this message translates to:
  /// **'Open the ranking ▸'**
  String get examOpenRanking;

  /// No description provided for @accuracyBacktestTitle.
  ///
  /// In en, this message translates to:
  /// **'2021–2025 test results'**
  String get accuracyBacktestTitle;

  /// No description provided for @econItemScreen.
  ///
  /// In en, this message translates to:
  /// **'Figure details'**
  String get econItemScreen;

  /// No description provided for @econItemPending.
  ///
  /// In en, this message translates to:
  /// **'This period is not out yet; it is due on {date}. Below are the latest figures available, for {period}.'**
  String econItemPending(String date, String period);

  /// No description provided for @econItemReleased.
  ///
  /// In en, this message translates to:
  /// **'Figures for {period}, released on {date}'**
  String econItemReleased(String period, String date);

  /// No description provided for @econItemReport.
  ///
  /// In en, this message translates to:
  /// **'The report says'**
  String get econItemReport;

  /// No description provided for @econItemNote.
  ///
  /// In en, this message translates to:
  /// **'A + or − is the change against the period named in the column header. Preliminary and estimated figures may be revised later. Source: National Statistics Office.'**
  String get econItemNote;

  /// No description provided for @econItemNone.
  ///
  /// In en, this message translates to:
  /// **'The statistics office\'s regular report does not include this figure. It is published in a separate document the app cannot read yet.'**
  String get econItemNone;

  /// No description provided for @econItemOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the {period} report on the statistics office site'**
  String econItemOpen(String period);

  /// No description provided for @econPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'{month}/{year}'**
  String econPeriodMonth(int month, String year);

  /// No description provided for @econPeriodQuarter.
  ///
  /// In en, this message translates to:
  /// **'Q{quarter} {year}'**
  String econPeriodQuarter(String quarter, String year);

  /// No description provided for @devicesPlace.
  ///
  /// In en, this message translates to:
  /// **'Location: {place} (estimated from the network)'**
  String devicesPlace(String place);

  /// No description provided for @devicesNoPlace.
  ///
  /// In en, this message translates to:
  /// **'Location unknown'**
  String get devicesNoPlace;

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plansTitle;

  /// No description provided for @planYours.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planYours;

  /// No description provided for @planStaff.
  ///
  /// In en, this message translates to:
  /// **'Admin, no limits'**
  String get planStaff;

  /// No description provided for @planUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String planUntil(String date);

  /// No description provided for @planTrialUntil.
  ///
  /// In en, this message translates to:
  /// **'Trial until {date}'**
  String planTrialUntil(String date);

  /// No description provided for @planPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment: {plan}, {duration}'**
  String planPending(String plan, String duration);

  /// No description provided for @planInUse.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get planInUse;

  /// No description provided for @planSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get planSubscribe;

  /// No description provided for @planRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get planRenew;

  /// No description provided for @planTryDays.
  ///
  /// In en, this message translates to:
  /// **'Try for {days} days'**
  String planTryDays(int days);

  /// No description provided for @planTrialStarted.
  ///
  /// In en, this message translates to:
  /// **'Your {days}-day trial starts now.'**
  String planTrialStarted(int days);

  /// No description provided for @planRequested.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You will get an email once an admin approves it, and the plan starts right away.'**
  String get planRequested;

  /// No description provided for @planCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get planCancelled;

  /// No description provided for @planPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Pay by bank transfer and the plan starts as soon as the money arrives. Renewing early adds to the days you have left.'**
  String get planPaymentNote;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payTitle;

  /// No description provided for @payOpen.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payOpen(String amount);

  /// No description provided for @payHint.
  ///
  /// In en, this message translates to:
  /// **'Scan with your banking app. If it is on this phone, take a screenshot and pick it there, or copy the details below.'**
  String get payHint;

  /// No description provided for @payBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get payBank;

  /// No description provided for @payAccount.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get payAccount;

  /// No description provided for @payHolder.
  ///
  /// In en, this message translates to:
  /// **'Account holder'**
  String get payHolder;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payAmount;

  /// No description provided for @payContent.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get payContent;

  /// No description provided for @payCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy {field}'**
  String payCopy(String field);

  /// No description provided for @payWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the money. You can close this; the plan will still start.'**
  String get payWaiting;

  /// No description provided for @payShort.
  ///
  /// In en, this message translates to:
  /// **'Received {paid}, {left} to go.'**
  String payShort(String paid, String left);

  /// No description provided for @payDone.
  ///
  /// In en, this message translates to:
  /// **'Payment received. {plan} runs until {date}.'**
  String payDone(String plan, String date);

  /// No description provided for @payClosed.
  ///
  /// In en, this message translates to:
  /// **'This order is closed. If you already paid, please contact an admin.'**
  String get payClosed;

  /// No description provided for @payQrFailed.
  ///
  /// In en, this message translates to:
  /// **'The QR code did not load. Use the details below.'**
  String get payQrFailed;

  /// No description provided for @payCheck.
  ///
  /// In en, this message translates to:
  /// **'I have paid'**
  String get payCheck;

  /// No description provided for @payCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Available in {time}'**
  String payCheckIn(String time);

  /// No description provided for @payCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get payCheckAgain;

  /// No description provided for @payReported.
  ///
  /// In en, this message translates to:
  /// **'No money seen yet. An admin has been told to check; do not pay again.'**
  String get payReported;

  /// No description provided for @planSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get planSeeAll;

  /// No description provided for @planLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade needed'**
  String get planLimitTitle;

  /// No description provided for @planSeeDetail.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get planSeeDetail;

  /// No description provided for @planSeeTerms.
  ///
  /// In en, this message translates to:
  /// **'See durations'**
  String get planSeeTerms;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// No description provided for @planFromPerDay.
  ///
  /// In en, this message translates to:
  /// **'From {price}/day'**
  String planFromPerDay(String price);

  /// No description provided for @planPerDay.
  ///
  /// In en, this message translates to:
  /// **'{price}/day'**
  String planPerDay(String price);

  /// No description provided for @planChooseTerm.
  ///
  /// In en, this message translates to:
  /// **'Choose a duration'**
  String get planChooseTerm;

  /// No description provided for @planSaving.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less per day'**
  String planSaving(int percent);

  /// No description provided for @planNotSold.
  ///
  /// In en, this message translates to:
  /// **'This plan is not on sale right now'**
  String get planNotSold;

  /// No description provided for @planMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String planMonths(int count);

  /// No description provided for @planYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String planYears(int count);

  /// No description provided for @planDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String planDays(int count);

  /// No description provided for @planUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get planUnlimited;

  /// No description provided for @planHistoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get planHistoryAll;

  /// No description provided for @planLimitHistory.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get planLimitHistory;

  /// No description provided for @planLimitIndicators.
  ///
  /// In en, this message translates to:
  /// **'Indicators at once'**
  String get planLimitIndicators;

  /// No description provided for @planLimitWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watched symbols'**
  String get planLimitWatchlist;

  /// No description provided for @planLimitAlerts.
  ///
  /// In en, this message translates to:
  /// **'Active alerts'**
  String get planLimitAlerts;

  /// No description provided for @planLimitRepeat.
  ///
  /// In en, this message translates to:
  /// **'Alerts repeat after'**
  String get planLimitRepeat;

  /// No description provided for @planLimitAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI questions a day'**
  String get planLimitAssistant;

  /// No description provided for @planFeatureRanking.
  ///
  /// In en, this message translates to:
  /// **'Stock ranking'**
  String get planFeatureRanking;

  /// No description provided for @planFeatureForecast.
  ///
  /// In en, this message translates to:
  /// **'Price forecast'**
  String get planFeatureForecast;

  /// No description provided for @planFeatureBacktest.
  ///
  /// In en, this message translates to:
  /// **'Backtesting'**
  String get planFeatureBacktest;

  /// No description provided for @alertRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat while the conditions still hold'**
  String get alertRepeat;

  /// No description provided for @alertRepeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get alertRepeatOnce;

  /// No description provided for @alertRepeatHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String alertRepeatHours(int hours);

  /// No description provided for @alertRepeatsEvery.
  ///
  /// In en, this message translates to:
  /// **'repeats after {hours, plural, =1{1 hour} other{{hours} hours}}'**
  String alertRepeatsEvery(int hours);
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
