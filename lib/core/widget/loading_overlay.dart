import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Đang tải lại thì giữ nội dung cũ, làm mờ và hiện vòng xoay, để màn không giật.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      IgnorePointer(
        ignoring: loading,
        child: AnimatedOpacity(
          opacity: loading ? 0.4 : 1,
          duration: const Duration(milliseconds: 150),
          child: child,
        ),
      ),
      if (loading)
        const Positioned.fill(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: CupertinoActivityIndicator(radius: 14),
            ),
          ),
        ),
    ],
  );
}
