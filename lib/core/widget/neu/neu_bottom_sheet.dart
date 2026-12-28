import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';

import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_divider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

Future<T?> showNeuBottomSheet<T>({
  required BuildContext context,
  String? title,
  required WidgetBuilder builder,
  double maxHeightFactor = 0.85,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      final media = MediaQuery.of(sheetContext);
      // Nền sheet kéo tới mép dưới màn hình, chỉ nội dung né thanh cử chỉ.
      return MediaQuery.removePadding(
        context: sheetContext,
        removeTop: true,
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: GlassBlur(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: Container(
              constraints: BoxConstraints(
                // Bàn phím mở thì sheet vẫn phải nằm dưới thanh trạng thái.
                maxHeight: math.min(
                  media.size.height * maxHeightFactor,
                  media.size.height -
                      media.viewInsets.bottom -
                      media.viewPadding.top -
                      AppSpacing.sm,
                ),
              ),
              decoration: BoxDecoration(
                // Khối nổi, khối lõm cùng màu nền thì bóng mới liền mạch.
                color: sheetContext.hasBackdrop
                    ? palette.surfaceElevated
                    : palette.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
                border: Border(
                  top: BorderSide(
                    color: sheetContext.isFrost
                        ? palette.shadowLight
                        : palette.outline,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.outline,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                  if (title != null) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppTextStyles.headline.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          CupertinoButton(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            child: Icon(
                              CupertinoIcons.xmark_circle_fill,
                              size: 22,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppDivider(),
                  ] else
                    const SizedBox(height: AppSpacing.sm),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg + media.padding.bottom,
                      ),
                      child: builder(sheetContext),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
