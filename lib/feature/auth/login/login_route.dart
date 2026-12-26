import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/password_screen.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_cubit.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_screen.dart';
import 'package:byte_trading_mobile/feature/auth/register/register_screen.dart';
import 'package:byte_trading_mobile/feature/auth/select_account/select_account_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final List<RouteBase> loginRoute = [
  GoRoute(
    path: AppRouter.login,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<LoginCubit>(),
      child: const LoginScreen(),
    ),
  ),
  GoRoute(
    path: AppRouter.register,
    builder: (context, state) => const RegisterScreen(),
  ),
  GoRoute(
    path: AppRouter.forgotPassword,
    builder: (context, state) =>
        PasswordScreen(repository: getIt<AuthRepository>()),
  ),
  GoRoute(
    path: AppRouter.changePassword,
    builder: (context, state) =>
        PasswordScreen(repository: getIt<AuthRepository>(), change: true),
  ),
  GoRoute(
    path: AppRouter.selectAccount,
    builder: (context, state) {
      final extra =
          state.extra
              as ({
                LoginAccountSelectionRequired challenge,
                Future<LoginOutcome> Function() relogin,
              });
      return SelectAccountScreen(
        challenge: extra.challenge,
        relogin: extra.relogin,
      );
    },
  ),
];
