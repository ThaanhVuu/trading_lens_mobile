import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Tên màn hình ở đầu mỗi tab, cao bằng nhau để chuyển tab không bị nhảy chữ.
class TabTitle extends StatelessWidget {
  const TabTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
    child: Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: FrostTextShadow(
        child: Text(
          text,
          style: AppTextStyles.title.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      ),
    ),
  );
}
