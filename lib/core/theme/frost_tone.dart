import 'package:cupertino_ui/cupertino_ui.dart';

/// Màu của một tấm kính mờ dày: mặt trên, gờ lộ ra ở dưới, viền sáng và bóng đổ.
@immutable
class FrostTone {
  const FrostTone({
    required this.face,
    required this.faceDeep,
    required this.faceEdge,
    required this.side,
    required this.lipTop,
    required this.lipBottom,
    required this.shadow,
    required this.rim,
    required this.rimTop,
  });

  /// Kính pha màu [color], vd. ô tăng/giảm. Chữ bên trên dùng chính [color].
  factory FrostTone.tinted(Color color, {required bool dark}) {
    final hsl = HSLColor.fromColor(color);
    final vivid = hsl
        .withLightness(0.5)
        .withSaturation(hsl.saturation.clamp(0.0, 0.62))
        .toColor();
    Color mix(int base, double t) => Color.lerp(Color(base), vivid, t)!;
    return dark
        ? FrostTone(
            face: mix(0xFF333438, 0.16),
            faceDeep: mix(0xFF2D2E32, 0.15),
            faceEdge: mix(0xFF36373B, 0.15),
            side: mix(0xFF404146, 0.26),
            lipTop: mix(0xFF4A4B50, 0.34),
            lipBottom: mix(0xFF333438, 0.24),
            shadow: const Color(0x80000000),
            rim: const Color(0x47FFFFFF),
            rimTop: mix(0xFF5A5B60, 0.28).withValues(alpha: 0.5),
          )
        : FrostTone(
            face: mix(0xFFE9E8E7, 0.14),
            faceDeep: mix(0xFFE4E3E2, 0.15),
            faceEdge: mix(0xFFEEEDEC, 0.12),
            side: mix(0xFFF0F0EF, 0.10),
            lipTop: mix(0xFFF1F1F0, 0.09),
            lipBottom: mix(0xFFDEDDDC, 0.16),
            shadow: Color.lerp(
              vivid,
              const Color(0xFF000000),
              0.3,
            )!.withValues(alpha: 0.32),
            rim: const Color(0xB8FFFFFF),
            rimTop: mix(0xFFE4E3E2, 0.14).withValues(alpha: 0.75),
          );
  }

  /// Nút tô đặc một màu cho sẵn, chữ trên nút do nơi gọi chọn theo màu đó.
  factory FrostTone.solid(Color color) {
    Color toWhite(double t) => Color.lerp(color, const Color(0xFFFFFFFF), t)!;
    return FrostTone(
      face: color,
      faceDeep: Color.lerp(color, const Color(0xFF000000), 0.08)!,
      faceEdge: toWhite(0.08),
      side: toWhite(0.18),
      lipTop: toWhite(0.5),
      lipBottom: toWhite(0.28),
      shadow: Color.lerp(
        color,
        const Color(0xFF000000),
        0.3,
      )!.withValues(alpha: 0.5),
      rim: const Color(0x99FFFFFF),
      rimTop: toWhite(0.25).withValues(alpha: 0.85),
    );
  }

  final Color face;
  final Color faceDeep;
  final Color faceEdge;

  /// Mép trái sáng hơn mặt.
  final Color side;
  final Color lipTop;
  final Color lipBottom;
  final Color shadow;
  final Color rim;
  final Color rimTop;

  @override
  bool operator ==(Object other) =>
      other is FrostTone &&
      other.face == face &&
      other.faceDeep == faceDeep &&
      other.shadow == shadow &&
      other.lipTop == lipTop;

  @override
  int get hashCode => Object.hash(face, faceDeep, shadow, lipTop);
}

/// Bộ màu chất liệu của kiểu kính mờ, đi kèm `AppPalette.frostLight`/`frostDark`.
@immutable
class FrostMaterial {
  const FrostMaterial._({
    required this.dark,
    required this.ground,
    required this.glow,
    required this.haze,
    required this.neutral,
    required this.primary,
    required this.groove,
    required this.grooveActive,
    required this.grooveGlow,
    required this.clear,
    required this.thumb,
    required this.thumbOn,
    required this.ring,
    required this.engraveDark,
    required this.engraveLight,
    required this.textShadow,
  });

  static FrostMaterial of(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;

  final bool dark;

  /// Nền màn hình từ trên xuống, kèm hai vệt sáng mềm.
  final List<Color> ground;
  final Color glow;
  final Color haze;

  /// Nút thường, nút chính, rãnh thanh chọn.
  final FrostTone neutral;
  final FrostTone primary;
  final FrostTone groove;

  /// Ô đang chọn trong thanh chọn: màu phủ từ trên xuống và bóng của nó.
  final List<Color> grooveActive;
  final Color grooveGlow;

  final ClearTone clear;

  /// Núm công tắc lúc tắt, lúc bật, và nửa vòng quanh núm lúc bật.
  final List<Color> thumb;
  final List<Color> thumbOn;
  final Color ring;

  /// Vạch chia khắc vào kính: đường sẫm rồi đường sáng ngay dưới.
  final Color engraveDark;
  final Color engraveLight;

  /// Chữ trên nút in bóng mờ xuống mặt kính.
  final List<Shadow> textShadow;

  static const day = FrostMaterial._(
    dark: false,
    ground: [Color(0xFFD2D2D3), Color(0xFFCECECE), Color(0xFFC8C8C8)],
    glow: Color(0x47FFFFFF),
    haze: Color(0x80CCCED6),
    neutral: FrostTone(
      face: Color(0xFFDCDBDA),
      faceDeep: Color(0xFFCDCBCA),
      faceEdge: Color(0xFFDEDDDC),
      side: Color(0xFFE6E5E5),
      lipTop: Color(0xFFE6E4E4),
      lipBottom: Color(0xFFD6D2D1),
      shadow: Color(0x576C5E5C),
      rim: Color(0xB8FFFFFF),
      rimTop: Color(0xBFDEDCDC),
    ),
    primary: FrostTone(
      face: Color(0xFF8BA8D0),
      faceDeep: Color(0xFF7B98C1),
      faceEdge: Color(0xFF9AB2D3),
      side: Color(0xFFA3BBDD),
      lipTop: Color(0xFFBCCCE3),
      lipBottom: Color(0xFF93ACD2),
      shadow: Color(0x9E3E609E),
      rim: Color(0xCCD2E1F7),
      rimTop: Color(0xD986A1C9),
    ),
    groove: FrostTone(
      face: Color(0xFFE0E0E0),
      faceDeep: Color(0xFFD9D9D9),
      faceEdge: Color(0xFFE6E6E6),
      side: Color(0xFFE0E0E0),
      lipTop: Color(0xFFE3E3E5),
      lipBottom: Color(0xFFD2D2D5),
      shadow: Color(0x45606270),
      rim: Color(0xB8FFFFFF),
      rimTop: Color(0xBFDEDCDC),
    ),
    grooveActive: [Color(0xC796B0D3), Color(0x9E8CA8D0), Color(0x9EA3BBDB)],
    grooveGlow: Color(0x6B627EB2),
    clear: ClearTone(
      fill: [
        Color(0x0F000000),
        Color(0x06000000),
        Color(0x0AFFFFFF),
        Color(0x1FFFFFFF),
      ],
      inner: Color(0x29000000),
      lip: Color(0x75FFFFFF),
      lipSoft: Color(0x66FFFFFF),
      shadow: Color(0x26000000),
      ambient: Color(0x0D000000),
      rimLeft: Color(0x99D0D0D2),
      hairline: Color(0x807C8092),
      rimTop: Color(0xD9FFFFFF),
      rimMid: Color(0x59FFFFFF),
      rimLow: Color(0x8CFFFFFF),
      rimBottom: Color(0xFFFFFFFF),
      innerRight: Color(0x4A606066),
    ),
    thumb: [Color(0xFFEBEBEB), Color(0xFFE0E0E0)],
    thumbOn: [Color(0xFF789DDB), Color(0xFF6B93D4)],
    ring: Color(0xFF7FA2DE),
    engraveDark: Color(0x21000000),
    engraveLight: Color(0x8CFFFFFF),
    textShadow: [
      Shadow(color: Color(0x21000000), offset: Offset(0, 6), blurRadius: 7),
    ],
  );

  static const night = FrostMaterial._(
    dark: true,
    ground: [Color(0xFF2C2D30), Color(0xFF27282B), Color(0xFF212225)],
    glow: Color(0x0FFFFFFF),
    haze: Color(0x33363A48),
    neutral: FrostTone(
      face: Color(0xFF3D3E43),
      faceDeep: Color(0xFF343539),
      faceEdge: Color(0xFF44454A),
      side: Color(0xFF494A50),
      lipTop: Color(0xFF55565C),
      lipBottom: Color(0xFF393A3E),
      shadow: Color(0x99000000),
      rim: Color(0x4DFFFFFF),
      rimTop: Color(0x8064656B),
    ),
    primary: FrostTone(
      face: Color(0xFF486CA3),
      faceDeep: Color(0xFF3E6196),
      faceEdge: Color(0xFF5276AC),
      side: Color(0xFF5E82B8),
      lipTop: Color(0xFF7C9ECF),
      lipBottom: Color(0xFF4A6A9B),
      shadow: Color(0xB30E1E3C),
      rim: Color(0x80BED4F5),
      rimTop: Color(0xB36E91C4),
    ),
    groove: FrostTone(
      face: Color(0xFF37383C),
      faceDeep: Color(0xFF323337),
      faceEdge: Color(0xFF3D3E42),
      side: Color(0xFF3E3F44),
      lipTop: Color(0xFF4C4D52),
      lipBottom: Color(0xFF35363A),
      shadow: Color(0x80000000),
      rim: Color(0x47FFFFFF),
      rimTop: Color(0x8055565C),
    ),
    grooveActive: [Color(0xE6466AA0), Color(0xD93E6196), Color(0xD94A6DA3)],
    grooveGlow: Color(0x8014284E),
    clear: ClearTone(
      fill: [
        Color(0x33000000),
        Color(0x14000000),
        Color(0x08FFFFFF),
        Color(0x0FFFFFFF),
      ],
      inner: Color(0x73000000),
      lip: Color(0x1FFFFFFF),
      lipSoft: Color(0x12FFFFFF),
      shadow: Color(0x59000000),
      ambient: Color(0x26000000),
      rimLeft: Color(0x4D96969C),
      hairline: Color(0xA6000000),
      rimTop: Color(0x4DFFFFFF),
      rimMid: Color(0x1FFFFFFF),
      rimLow: Color(0x33FFFFFF),
      rimBottom: Color(0x99FFFFFF),
      innerRight: Color(0x59000000),
    ),
    thumb: [Color(0xFF8B8C92), Color(0xFF75767C)],
    thumbOn: [Color(0xFF7FA5E6), Color(0xFF6A92D6)],
    ring: Color(0xFF6F96D8),
    engraveDark: Color(0x59000000),
    engraveLight: Color(0x1FFFFFFF),
    textShadow: [
      Shadow(color: Color(0x73000000), offset: Offset(0, 5), blurRadius: 7),
    ],
  );
}

/// Màu của kính trong: gần như trùng nền, thấy được nhờ viền khúc xạ và bóng.
@immutable
class ClearTone {
  const ClearTone({
    required this.fill,
    required this.inner,
    required this.lip,
    required this.lipSoft,
    required this.shadow,
    required this.ambient,
    required this.rimLeft,
    required this.hairline,
    required this.rimTop,
    required this.rimMid,
    required this.rimLow,
    required this.rimBottom,
    required this.innerRight,
  });

  /// Bốn nấc từ mép trên xuống mép dưới.
  final List<Color> fill;

  /// Bóng đổ vào trong ở mép trên và phải.
  final Color inner;
  final Color lip;
  final Color lipSoft;
  final Color shadow;
  final Color ambient;

  final Color rimLeft;
  final Color hairline;
  final Color rimTop;
  final Color rimMid;
  final Color rimLow;
  final Color rimBottom;
  final Color innerRight;
}
