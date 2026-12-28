import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Hộp thoại kiểu neumorphism (DESIGN.md mục 5.7): thẻ nổi, biểu tượng màu `danger`,
/// tiêu đề, một câu mô tả và một nút nổi.
///
/// Mở bằng `showCupertinoDialog` (nó lo nền mờ và hiệu ứng mở/đóng):
/// ```dart
/// showCupertinoDialog<void>(
///   context: context,
///   builder: (dialogContext) => NeuAlertDialog(
///     title: l10n.loginErrorTitle,
///     message: message,
///     buttonText: l10n.commonOk,
///     onPressed: () => Navigator.of(dialogContext).pop(),
///   ),
/// );
/// ```
class NeuAlertDialog extends StatelessWidget {
  const NeuAlertDialog({
    super.key,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onPressed,
    this.icon = CupertinoIcons.exclamationmark_circle,
    this.iconColor,
    this.secondaryText,
    this.onSecondary,
  });

  final String title;
  final String message;
  final String buttonText;

  /// Việc cần làm khi bấm nút. Người gọi quyết định (thường là đóng hộp thoại).
  final VoidCallback onPressed;

  final IconData icon;

  /// Bỏ trống là màu báo lỗi.
  final Color? iconColor;

  /// Nút phụ dạng chữ ở dưới, bỏ trống thì không có.
  final String? secondaryText;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: GlassBlur(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: context.isGlass ? palette.surfaceElevated : palette.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: palette.shadowDark.withValues(alpha: 0.6),
                offset: const Offset(0, 12),
                blurRadius: 32,
              ),
            ],
          ),
          child: Column(
            // Cột chỉ cao vừa nội dung; thiếu dòng này cột sẽ kéo cao hết màn hình.
            mainAxisSize: MainAxisSize.min,
            children: [
              NeuInset(
                width: 60,
                height: 60,
                radius: AppRadius.pill,
                child: Icon(icon, size: 26, color: iconColor ?? palette.danger),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headline.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Nút nổi rộng hết thẻ, giống nút Đăng nhập.
              SizedBox(
                width: double.infinity,
                child: NeuPressable(
                  fill: palette.accent,
                  width: double.infinity,
                  height: AppSizes.buttonHeight,
                  radius: AppRadius.pill,
                  onPressed: onPressed,
                  child: Text(
                    buttonText,
                    style: AppTextStyles.headline.copyWith(
                      fontWeight: FontWeight.w900,
                      color: palette.onAccent,
                    ),
                  ),
                ),
              ),
              if (secondaryText != null) ...[
                const SizedBox(height: AppSpacing.sm),
                CupertinoButton(
                  onPressed: onSecondary,
                  child: Text(
                    secondaryText!,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
