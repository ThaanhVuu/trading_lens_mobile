import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_item.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class OnboardingSlide extends StatelessWidget {
  final OnboardingItem onboardingItem;

  const OnboardingSlide({super.key, required this.onboardingItem});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Nền theo theme sáng/tối nên màu chữ cũng theo theme.
    final text = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest.shortestSide;
              return Stack(
                alignment: Alignment.center,
                children: [
                  _Circle(
                    diameter: size * 0.9,
                    color: onboardingItem.outerCircle,
                  ),
                  _Circle(
                    diameter: size * 0.64,
                    color: onboardingItem.innerCircle,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Image.asset(
                      onboardingItem.image,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                onboardingItem.title(l10n),
                style: AppTextStyles.title.copyWith(
                  color: text.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Luôn chừa hai dòng để tiêu đề các trang thẳng hàng.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.textScalerOf(context).scale(48),
                ),
                child: Text(
                  onboardingItem.description(l10n),
                  style: AppTextStyles.body.copyWith(color: text.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
