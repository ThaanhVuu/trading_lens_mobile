import 'package:byte_trading_mobile/core/theme/frost_tone.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Công tắc bật/tắt. Kiểu kính mờ vẽ núm kính riêng, các kiểu khác dùng công tắc của iOS.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;

  /// Null là vô hiệu.
  final ValueChanged<bool>? onChanged;

  static const _size = Size(68, 38);

  @override
  Widget build(BuildContext context) {
    if (!context.isFrost) {
      return CupertinoSwitch(
        value: value,
        activeTrackColor: context.palette.accent,
        onChanged: onChanged,
      );
    }
    final change = onChanged;
    return Semantics(
      toggled: value,
      enabled: change != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: change == null ? null : () => change(!value),
        onHorizontalDragEnd: change == null
            ? null
            : (details) {
                final right = (details.primaryVelocity ?? 0) > 0;
                if (right != value) change(right);
              },
        child: Opacity(
          opacity: change == null ? 0.4 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => CustomPaint(
                size: _size,
                painter: _SwitchPainter(t, context.frost),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  const _SwitchPainter(this.t, this.material);

  /// 0 là tắt, 1 là bật.
  final double t;
  final FrostMaterial material;

  @override
  void paint(Canvas canvas, Size size) {
    ClearPainter(
      radius: size.height / 2,
      tone: material.clear,
      scale: 0.5,
    ).paint(canvas, size);

    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    // Nửa vòng quanh núm, chỉ hiện khi bật.
    if (t > 0) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(size.width * 0.5, -1, size.width + 1, size.height + 1),
      );
      canvas.drawRRect(
        track.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = material.ring.withValues(alpha: t),
      );
      canvas.restore();
    }

    const gap = 3.5;
    final thumb = Size(size.width * 0.51, size.height - gap * 2);
    final rect =
        Offset(gap + (size.width - thumb.width - gap * 2) * t, gap) & thumb;
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(thumb.height / 2),
    );
    final shadow = Color.lerp(
      const Color(0x66423834),
      material.dark ? const Color(0x99101C36) : const Color(0x8C4A6CB2),
      t,
    )!;
    canvas.drawRRect(
      shape.shift(const Offset(0, 3)),
      Paint()
        ..color = shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
    canvas.drawRRect(
      shape.deflate(2).shift(const Offset(0, 8)),
      Paint()
        ..color = shadow.withValues(alpha: shadow.a * 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(material.thumb[0], material.thumbOn[0], t)!,
            Color.lerp(material.thumb[1], material.thumbOn[1], t)!,
          ],
        ).createShader(rect),
    );
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            Color.fromRGBO(255, 255, 255, material.dark ? 0.35 : 0.8),
            const Color(0x00FFFFFF),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.t != t || old.material != material;
}
