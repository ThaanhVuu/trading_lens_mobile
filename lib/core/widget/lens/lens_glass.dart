import 'dart:ui' as ui;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/lens/lens_ground.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';

/// Mặt kính của kiểu Liquid Glass 2: mép bẻ cong nền phía sau, viền ngả theo màu nền.
///
/// Nằm ngoài [LensGround] (hộp thoại, bottom sheet) hoặc ảnh nền chưa dựng xong thì vẽ
/// bằng [GlassPainter].
class LensGlass extends StatefulWidget {
  const LensGlass({
    super.key,
    required this.radius,
    required this.child,
    this.color,
    this.lift = 0,
    this.depth = 4,
  });

  final double radius;

  /// Nhuộm kính, vd. nút chính.
  final Color? color;

  /// Sáng thêm bao nhiêu, 0 đến 1: nút sáng hơn thẻ, đang ấn thì sáng hơn nữa.
  final double lift;
  final double depth;
  final Widget child;

  @override
  State<LensGlass> createState() => _LensGlassState();
}

class _LensGlassState extends State<LensGlass> {
  /// Cuộn thì phần nền phía sau đổi, nên phải vẽ lại theo mọi vùng cuộn bao ngoài.
  Listenable? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final positions = <Listenable>[];
    var scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      positions.add(scrollable.position);
      scrollable = Scrollable.maybeOf(scrollable.context);
    }
    _scroll = positions.isEmpty ? null : Listenable.merge(positions);
  }

  @override
  Widget build(BuildContext context) {
    final scene = LensScene.of(context);
    return _LensBox(
      style: _LensStyle(
        // Góc tròn hơn thì viền sáng và chỗ bẻ cong mới chạy mượt.
        radius: switch (widget.radius) {
          AppRadius.md => 22,
          AppRadius.sm => 12,
          final radius => radius,
        },
        palette: context.palette,
        color: widget.color,
        lift: widget.lift,
        depth: widget.depth,
      ),
      images: scene?.images,
      ground: scene?.ground,
      scroll: _scroll,
      child: widget.child,
    );
  }
}

@immutable
class _LensStyle {
  const _LensStyle({
    required this.radius,
    required this.palette,
    required this.color,
    required this.lift,
    required this.depth,
  });

  final double radius;
  final AppPalette palette;
  final Color? color;
  final double lift;
  final double depth;

  @override
  bool operator ==(Object other) =>
      other is _LensStyle &&
      other.radius == radius &&
      other.palette == palette &&
      other.color == color &&
      other.lift == lift &&
      other.depth == depth;

  @override
  int get hashCode => Object.hash(radius, palette, color, lift, depth);
}

class _LensBox extends SingleChildRenderObjectWidget {
  const _LensBox({
    required this.style,
    required this.images,
    required this.ground,
    required this.scroll,
    required super.child,
  });

  final _LensStyle style;
  final LensImages? images;
  final GlobalKey? ground;
  final Listenable? scroll;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLens(style, images, ground, scroll);

  @override
  void updateRenderObject(BuildContext context, _RenderLens renderObject) =>
      renderObject.update(style, images, ground, scroll);
}

class _RenderLens extends RenderProxyBox {
  _RenderLens(this._style, this._images, this._ground, this._scroll);

  _LensStyle _style;
  LensImages? _images;
  GlobalKey? _ground;
  Listenable? _scroll;
  ui.FragmentShader? _shader;

  void update(
    _LensStyle style,
    LensImages? images,
    GlobalKey? ground,
    Listenable? scroll,
  ) {
    if (scroll != _scroll) {
      if (attached) _scroll?.removeListener(markNeedsPaint);
      _scroll = scroll;
      if (attached) _scroll?.addListener(markNeedsPaint);
    }
    if (style == _style && images == _images && ground == _ground) return;
    if (images != _images) {
      _shader?.dispose();
      _shader = null;
    }
    _style = style;
    _images = images;
    _ground = ground;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scroll?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _scroll?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    _paintGlass(canvas);
    canvas.restore();
    super.paint(context, offset);
  }

  void _paintGlass(Canvas canvas) {
    if (size.isEmpty) return;
    final palette = _style.palette;
    final images = _images;
    final ground = _ground?.currentContext?.findRenderObject();
    if (images == null || ground is! RenderBox || !ground.hasSize) {
      GlassPainter(
        radius: _style.radius,
        palette: palette,
        color: _style.color,
        pressed: _style.lift,
        depth: _style.depth,
      ).paint(canvas, size);
      return;
    }

    final radius = _style.radius.clamp(0.0, size.shortestSide / 2);
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(shape.outerRect.inflate(_style.depth * 6))
        ..addRRect(shape),
    );
    canvas.drawRRect(
      shape.shift(Offset(0, _style.depth * 0.8)),
      Paint()
        ..color = palette.shadowDark
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, _style.depth * 1.6),
    );
    canvas.restore();

    final origin = ground.globalToLocal(localToGlobal(Offset.zero));
    final tint = _style.color ?? palette.surface;
    final shader = _shader ??= images.program.fragmentShader()
      ..setImageSampler(0, images.sharp)
      ..setImageSampler(1, images.soft);
    final values = [
      size.width,
      size.height,
      origin.dx,
      origin.dy,
      ground.size.width,
      ground.size.height,
      tint.r,
      tint.g,
      tint.b,
      // Kính nhuộm màu vẫn để lộ một chút nền.
      _style.color == null ? tint.a : tint.a * 0.88,
      radius,
      palette.shadowLight.a,
      _style.lift,
    ];
    for (final (i, value) in values.indexed) {
      shader.setFloat(i, value);
    }
    canvas.drawRRect(shape, Paint()..shader = shader);
  }
}
