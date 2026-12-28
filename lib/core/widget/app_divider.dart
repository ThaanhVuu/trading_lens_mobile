import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Vạch chia ngang một điểm ảnh. Hàng trong danh sách thì dùng `context.rowDivider`.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    width: double.infinity,
    child: DecoratedBox(
      decoration: BoxDecoration(border: context.rowDivider()),
    ),
  );
}
