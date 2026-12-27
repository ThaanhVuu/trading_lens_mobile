import 'package:cupertino_ui/cupertino_ui.dart';

/// Trạng thái giá theo quy ước bảng giá Việt Nam.
enum MarketStatus {
  /// Giá cao hơn giá tham chiếu.
  up,

  /// Giá thấp hơn giá tham chiếu.
  down,

  /// Giá bằng giá tham chiếu.
  reference,

  /// Giá trần.
  ceiling,

  /// Giá sàn.
  floor;

  /// Xác định trạng thái từ giá hiện tại và giá tham chiếu.
  ///
  /// Trần và sàn chỉ xét khi truyền [ceilingPrice]/[floorPrice]; nếu giá chạm trần/sàn
  /// thì ưu tiên hơn up/down.
  static MarketStatus fromPrices({
    required num price,
    required num referencePrice,
    num? ceilingPrice,
    num? floorPrice,
  }) {
    if (ceilingPrice != null && price >= ceilingPrice) {
      return MarketStatus.ceiling;
    }
    if (floorPrice != null && price <= floorPrice) return MarketStatus.floor;
    if (price > referencePrice) return MarketStatus.up;
    if (price < referencePrice) return MarketStatus.down;
    return MarketStatus.reference;
  }

  /// Giá trị âm hay dương của thay đổi, dùng chọn mũi tên: 1 là ▲, -1 là ▼, 0 là không có.
  int get direction => switch (this) {
    MarketStatus.up || MarketStatus.ceiling => 1,
    MarketStatus.down || MarketStatus.floor => -1,
    MarketStatus.reference => 0,
  };
}

/// Màu thị trường (DESIGN.md mục 2.2). Lấy bằng `context.market` (xem `theme_context.dart`).
@immutable
class MarketColors {
  const MarketColors({
    required this.up,
    required this.down,
    required this.reference,
    required this.ceiling,
    required this.floor,
  });

  final Color up;
  final Color down;
  final Color reference;
  final Color ceiling;
  final Color floor;

  static const dark = MarketColors(
    up: Color(0xFF34D27A),
    down: Color(0xFFFF6161),
    reference: Color(0xFFF5C542),
    ceiling: Color(0xFFD08BFF),
    floor: Color(0xFF4FD1E8),
  );

  /// Trên kính tối: đỏ và tím sáng hơn một nấc, vì thẻ kính sáng hơn thẻ thường.
  static const glassDark = MarketColors(
    up: Color(0xFF34D27A),
    down: Color(0xFFFF8A8A),
    reference: Color(0xFFF5C542),
    ceiling: Color(0xFFDCA8FF),
    floor: Color(0xFF4FD1E8),
  );

  static const light = MarketColors(
    up: Color(0xFF0F7A3D),
    down: Color(0xFFC62828),
    reference: Color(0xFF8A5300),
    ceiling: Color(0xFF7E22CE),
    floor: Color(0xFF0B6680),
  );

  /// Màu tương ứng với [status].
  Color of(MarketStatus status) => switch (status) {
    MarketStatus.up => up,
    MarketStatus.down => down,
    MarketStatus.reference => reference,
    MarketStatus.ceiling => ceiling,
    MarketStatus.floor => floor,
  };
}
