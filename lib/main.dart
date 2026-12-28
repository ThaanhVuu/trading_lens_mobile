import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/session_ended_notice.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/settings/app_settings_cubit.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(MyApp(router: createRouter()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppSettingsCubit>.value(value: getIt<AppSettingsCubit>()),
        BlocProvider<AuthSessionCubit>.value(value: getIt<AuthSessionCubit>()),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, settings) {
          MarketFormat.english = settings.locale.languageCode == 'en';
          return CupertinoApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Byte Trading',
            theme: AppTheme.theme(
              brightness: settings.brightness,
              style: settings.style,
            ),
            // Bọc cả Navigator để hộp thoại và bottom sheet cũng theo kiểu đã chọn.
            builder: (context, child) => AppStyleScope(
              style: settings.style,
              child: SessionEndedNotice(router: router, child: child!),
            ),
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
