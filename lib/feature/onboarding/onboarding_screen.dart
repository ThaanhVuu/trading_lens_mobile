import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_cubit.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_item.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_slide.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_state.dart';
import 'package:byte_trading_mobile/feature/onboarding/page_dots.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OnboardingCubit>();

    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state.status == OnboardingStatus.completed) {
          context.go(AppRouter.home);
          return;
        }
        if (_controller.hasClients &&
            _controller.page?.round() != state.pageIndex) {
          _controller.animateToPage(
            state.pageIndex,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      },
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) {
          final item = onboardingItems[state.pageIndex];
          final isLast = state.pageIndex == onboardingItems.length - 1;
          final busy = state.status != OnboardingStatus.idle;
          final palette = context.palette;

          // Nền theo theme sáng/tối của app (đồng bộ với các màn khác).
          // Màu riêng của slide chỉ dùng cho 2 vòng tròn, chấm trang và nền nút.
          return AppScaffold(
            backgroundColor: palette.background,
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: onboardingItems.length,
                      onPageChanged: cubit.onPageChanged,
                      itemBuilder: (context, index) => OnboardingSlide(
                        onboardingItem: onboardingItems[index],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PageDots(
                    count: onboardingItems.length,
                    currentIndex: state.pageIndex,
                    activeColor: item.accent,
                    inactiveColor: item.accent.withValues(alpha: 0.25),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: NeuPressable(
                      width: double.infinity,
                      height: AppSizes.inputHeight,
                      radius: AppRadius.pill,
                      fill: item.accent,
                      onPressed: busy ? null : cubit.next,
                      child: Text(
                        isLast
                            ? l10n.onboardingGetStarted
                            : l10n.onboardingNext,
                        style: AppTextStyles.headline.copyWith(
                          fontWeight: FontWeight.w900,
                          color: CupertinoColors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: AppSizes.minTouch + AppSpacing.sm,
                    child: isLast
                        ? null
                        : CupertinoButton(
                            onPressed: busy ? null : cubit.complete,
                            child: Text(
                              l10n.onboardingSkip,
                              style: AppTextStyles.body.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
