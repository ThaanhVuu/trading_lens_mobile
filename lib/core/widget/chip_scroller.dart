import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Các chip trên đúng một dòng, dài quá thì cuộn ngang.
class ChipScroller extends StatelessWidget {
  const ChipScroller({super.key, required this.children, this.clip = true});

  final List<Widget> children;

  /// Nằm trong thẻ thì cắt ở mép thẻ; nằm thẳng trên nền thì để tràn ra lề.
  final bool clip;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: clip ? Clip.hardEdge : Clip.none,
    // Chừa chỗ cho bóng của chip đầu và cuối.
    padding: EdgeInsets.symmetric(horizontal: clip ? AppSpacing.xs : 0),
    child: Row(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          child,
        ],
      ],
    ),
  );
}
