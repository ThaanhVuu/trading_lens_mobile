import 'package:cupertino_ui/cupertino_ui.dart';

/// Gọi [onLoadMore] khi danh sách dọc bên trong còn cách đáy dưới [extent].
class LoadMoreOnScroll extends StatelessWidget {
  const LoadMoreOnScroll({
    super.key,
    required this.onLoadMore,
    required this.child,
  });

  static const extent = 400.0;

  /// Null khi không có gì để tải, hoặc lần trước lỗi và chờ người dùng bấm lại.
  final VoidCallback? onLoadMore;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.axis == Axis.vertical &&
              n.metrics.extentAfter < extent) {
            onLoadMore?.call();
          }
          return false;
        },
        child: child,
      );
}
