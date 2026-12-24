import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class NeuSectionCard extends StatelessWidget {
  const NeuSectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.depth = 4,
    this.radius = AppRadius.md,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double depth;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return NeuBox(depth: depth, radius: radius, padding: padding, child: child);
  }
}
