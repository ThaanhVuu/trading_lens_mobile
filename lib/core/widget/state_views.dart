import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class NeuSkeleton extends StatefulWidget {
  const NeuSkeleton({
    super.key,
    this.height = 48,
    this.width,
    this.radius = AppRadius.md,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  State<NeuSkeleton> createState() => _NeuSkeletonState();
}

class _NeuSkeletonState extends State<NeuSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.55, end: 1.0).animate(_controller),
      child: NeuInset(
        height: widget.height,
        width: widget.width,
        depth: 2,
        radius: widget.radius,
        child: const SizedBox.shrink(),
      ),
    );
  }
}

class NeuEmptyView extends StatelessWidget {
  const NeuEmptyView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuInset(
              width: 64,
              height: 64,
              depth: 3,
              radius: AppRadius.pill,
              child: Icon(icon, size: 28, color: palette.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                fill: palette.accent,
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.onAccent,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NeuErrorView extends StatelessWidget {
  const NeuErrorView({
    super.key,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuInset(
              width: 56,
              height: 56,
              depth: 3,
              radius: AppRadius.pill,
              child: Icon(
                CupertinoIcons.exclamationmark_circle,
                size: 26,
                color: palette.danger,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                onPressed: onRetry,
                child: Text(
                  retryLabel ?? l10n.commonRetry,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.accent,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DisclaimerFooter extends StatelessWidget {
  const DisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      l10n.disclaimerReferenceOnly,
      style: AppTextStyles.caption.copyWith(
        color: context.palette.textSecondary,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}
