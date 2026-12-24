import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lọc nền phía sau [child] qua shader khúc xạ. Máy không chạy được shader lọc
/// (không dùng Impeller) thì chỉ làm mờ.
class RefractionFilter extends StatefulWidget {
  const RefractionFilter({super.key, required this.child, this.blur = 3});

  final Widget child;
  final double blur;

  @override
  State<RefractionFilter> createState() => _RefractionFilterState();
}

class _RefractionFilterState extends State<RefractionFilter> {
  static Future<ui.FragmentProgram>? _program;
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    (_program ??= ui.FragmentProgram.fromAsset(
      'shaders/liquid_glass.frag',
    )).then((program) {
      if (mounted) setState(() => _shader = program.fragmentShader());
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null) {
      return BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: widget.child,
      );
    }
    // Làm mờ phải là một lớp lọc riêng: gộp bằng `ImageFilter.compose` với shader
    // thì trên Impeller phần mờ không có tác dụng.
    return BackdropFilter(
      filter: ui.ImageFilter.blur(
        sigmaX: widget.blur,
        sigmaY: widget.blur,
        tileMode: TileMode.mirror,
      ),
      child: _ShaderBackdrop(
        shader: shader,
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
        child: widget.child,
      ),
    );
  }
}

class _ShaderBackdrop extends SingleChildRenderObjectWidget {
  const _ShaderBackdrop({
    required this.shader,
    required this.pixelRatio,
    required super.child,
  });

  final ui.FragmentShader shader;
  final double pixelRatio;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShaderBackdrop(shader, pixelRatio);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShaderBackdrop renderObject,
  ) {
    renderObject
      ..shader = shader
      ..pixelRatio = pixelRatio
      ..markNeedsPaint();
  }
}

/// Shader cần vị trí thật của tấm kính trên màn hình, chỉ biết được lúc vẽ.
class _RenderShaderBackdrop extends RenderProxyBox {
  _RenderShaderBackdrop(this.shader, this.pixelRatio);

  ui.FragmentShader shader;
  double pixelRatio;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final origin = localToGlobal(Offset.zero) * pixelRatio;
    // Ô 0 và 1 là `u_size`, engine tự gán.
    shader
      ..setFloat(2, origin.dx)
      ..setFloat(3, origin.dy)
      ..setFloat(4, size.width * pixelRatio)
      ..setFloat(5, size.height * pixelRatio)
      ..setFloat(6, 22 * pixelRatio)
      ..setFloat(7, 18 * pixelRatio);
    final filter = ui.ImageFilter.shader(shader);
    final backdrop = (layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    backdrop.filter = filter;
    layer = backdrop;
    context.pushLayer(backdrop, super.paint, offset);
  }
}
