import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_cubit.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final onboardingRoute = <RouteBase>[
  GoRoute(
    path: AppRouter.onboarding,
    builder: (context, state) => BlocProvider(
      create: (_) => getIt<OnboardingCubit>(),
      child: const OnboardingScreen(),
    ),
  ),
];
