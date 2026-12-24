import 'package:cupertino_ui/cupertino_ui.dart';

import '../../l10n/app_localizations.dart';

class OnboardingItem {
  const OnboardingItem({
    required this.image,
    required this.title,
    required this.description,
    required this.outerCircle,
    required this.innerCircle,
    required this.accent,
  });

  final String image;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) description;

  /// Màu riêng của slide: 2 vòng tròn sau hình (ngoài -> trong), màu nhấn cho chấm trang
  /// và chữ trong nút. Nền màn hình KHÔNG lấy ở đây mà theo theme sáng/tối của app.
  final Color outerCircle;
  final Color innerCircle;
  final Color accent;
}

final onboardingItems = <OnboardingItem>[
  // Hồng
  OnboardingItem(
    image: 'assets/images/onboarding/piggy_bank.png',
    title: (l10n) => l10n.onboardingSavingsTitle,
    description: (l10n) => l10n.onboardingSavingsDescription,
    outerCircle: const Color(0xFFFDE3EC),
    innerCircle: const Color(0xFFFBC9DA),
    accent: const Color(0xFFF43F8E),
  ),
  // Xanh lá
  OnboardingItem(
    image: 'assets/images/onboarding/handing_golden_tree.png',
    title: (l10n) => l10n.onboardingGrowthTitle,
    description: (l10n) => l10n.onboardingGrowthDescription,
    outerCircle: const Color(0xFFDDF5E3),
    innerCircle: const Color(0xFFBDEBC9),
    accent: const Color(0xFF12B76A),
  ),
  // Xanh dương
  OnboardingItem(
    image: 'assets/images/onboarding/analytics_dashboard.png',
    title: (l10n) => l10n.onboardingInsightsTitle,
    description: (l10n) => l10n.onboardingInsightsDescription,
    outerCircle: const Color(0xFFE0EAFF),
    innerCircle: const Color(0xFFC7D8FF),
    accent: const Color(0xFF2563EB),
  ),
  // Cam
  OnboardingItem(
    image: 'assets/images/onboarding/handing_smartphone_with_dashboard.png',
    title: (l10n) => l10n.onboardingMobileTitle,
    description: (l10n) => l10n.onboardingMobileDescription,
    outerCircle: const Color(0xFFFFE6D6),
    innerCircle: const Color(0xFFFFD0B3),
    accent: const Color(0xFFF97316),
  ),
  // Tím
  OnboardingItem(
    image: 'assets/images/onboarding/magnific__background.png',
    title: (l10n) => l10n.onboardingRewardsTitle,
    description: (l10n) => l10n.onboardingRewardsDescription,
    outerCircle: const Color(0xFFE9E1FF),
    innerCircle: const Color(0xFFD4C5FF),
    accent: const Color(0xFF7C4DFF),
  ),
];
