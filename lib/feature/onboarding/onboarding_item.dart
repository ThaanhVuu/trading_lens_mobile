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
  /// và nền nút. Nền màn hình KHÔNG lấy ở đây mà theo theme sáng/tối của app.
  final Color outerCircle;
  final Color innerCircle;
  final Color accent;
}

final onboardingItems = <OnboardingItem>[
  // Xanh dương
  OnboardingItem(
    image: 'assets/images/onboarding/analytics_dashboard.png',
    title: (l10n) => l10n.onboardingMarketTitle,
    description: (l10n) => l10n.onboardingMarketDescription,
    outerCircle: const Color(0xFFE0EAFF),
    innerCircle: const Color(0xFFC7D8FF),
    accent: const Color(0xFF2563EB),
  ),
  // Cam
  OnboardingItem(
    image: 'assets/images/onboarding/handing_smartphone_with_dashboard.png',
    title: (l10n) => l10n.onboardingAlertTitle,
    description: (l10n) => l10n.onboardingAlertDescription,
    outerCircle: const Color(0xFFFFE6D6),
    innerCircle: const Color(0xFFFFD0B3),
    accent: const Color(0xFFC2410C),
  ),
  // Hồng
  OnboardingItem(
    image: 'assets/images/onboarding/piggy_bank.png',
    title: (l10n) => l10n.onboardingPracticeTitle,
    description: (l10n) => l10n.onboardingPracticeDescription,
    outerCircle: const Color(0xFFFDE3EC),
    innerCircle: const Color(0xFFFBC9DA),
    accent: const Color(0xFFDB2777),
  ),
];
