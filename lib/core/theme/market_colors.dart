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
    this.fillColors,
  });

  final Color up;
  final Color down;
  final Color reference;
  final Color ceiling;
  final Color floor;

  /// Màu cho mảng đặc khi màu chữ quá sẫm để tô cả mảng.
  final MarketColors? fillColors;

  /// Dùng cho nến, thanh tỉ lệ; chữ thì dùng màu trực tiếp.
  MarketColors get fill => fillColors ?? this;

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

  /// Trên kính mờ tối: chữ như kính tối, mảng đặc bớt chói.
  static const frostDark = MarketColors(
    up: Color(0xFF34D27A),
    down: Color(0xFFFF9494),
    reference: Color(0xFFF5C542),
    ceiling: Color(0xFFDCA8FF),
    floor: Color(0xFF4FD1E8),
    fillColors: MarketColors(
      up: Color(0xFF2FB56B),
      down: Color(0xFFE0605C),
      reference: Color(0xFFD9AE42),
      ceiling: Color(0xFFB57BE0),
      floor: Color(0xFF3FAFC6),
    ),
  );

  static const light = MarketColors(
    up: Color(0xFF0F7A3D),
    down: Color(0xFFC62828),
    reference: Color(0xFF8A5300),
    ceiling: Color(0xFF7E22CE),
    floor: Color(0xFF0B6680),
  );

  /// Trên kính mờ sáng: nền xám sẫm hơn hai kiểu kia nên màu đậm hơn một nấc.
  static const frostLight = MarketColors(
    up: Color(0xFF0A552A),
    down: Color(0xFF951717),
    reference: Color(0xFF654600),
    ceiling: Color(0xFF6A1CAD),
    floor: Color(0xFF0A526B),
    fillColors: MarketColors(
      up: Color(0xFF3D8A5E),
      down: Color(0xFFBC4A45),
      reference: Color(0xFFC09C48),
      ceiling: Color(0xFF8B4FC4),
      floor: Color(0xFF2F7F9C),
    ),
  );

  /// TradingView: nến đúng xanh ngọc và đỏ của họ, chữ sáng hơn một nấc cho dễ đọc.
  static const tradingViewDark = MarketColors(
    up: Color(0xFF2BB89F),
    down: Color(0xFFFF6975),
    reference: Color(0xFFF5C542),
    ceiling: Color(0xFFD08BFF),
    floor: Color(0xFF4FD1E8),
    fillColors: MarketColors(
      up: Color(0xFF089981),
      down: Color(0xFFF23645),
      reference: Color(0xFFF5C542),
      ceiling: Color(0xFFAB47BC),
      floor: Color(0xFF00BCD4),
    ),
  );

  /// TradingView sáng: chữ sẫm hơn nến.
  static const tradingViewLight = MarketColors(
    up: Color(0xFF06705F),
    down: Color(0xFFC22E3B),
    reference: Color(0xFF8A5300),
    ceiling: Color(0xFF7E22CE),
    floor: Color(0xFF0B6680),
    fillColors: MarketColors(
      up: Color(0xFF089981),
      down: Color(0xFFF23645),
      reference: Color(0xFFE0A100),
      ceiling: Color(0xFFAB47BC),
      floor: Color(0xFF00A0B5),
    ),
  );

  /// SSI tối: màu rực như bảng giá.
  static const ssiDark = MarketColors(
    up: Color(0xFF2EDB76),
    down: Color(0xFFFF6468),
    reference: Color(0xFFFFD43B),
    ceiling: Color(0xFFE58CFF),
    floor: Color(0xFF35D6F2),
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
