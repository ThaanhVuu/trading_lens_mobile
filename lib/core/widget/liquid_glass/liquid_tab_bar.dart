import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/widget/flat/flat_tab_bar.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_tab_bar.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/refraction_filter.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Một mục của [LiquidTabBar]: biểu tượng, [label] ở dưới.
class LiquidTabItem {
  const LiquidTabItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.avatarText,
  });

  final IconData icon;

  /// Biểu tượng khi đang chọn (bản tô đặc).
  final IconData? activeIcon;
  final String label;

  /// Có giá trị thì vẽ avatar tròn mang chữ này thay cho biểu tượng.
  final String? avatarText;
}

/// Tông của kính. iOS 26 đổi theo giao diện: sáng thì kính gần như trong suốt, chữ đen;
/// tối thì kính xám than, chữ trắng.
enum LiquidGlassTone { light, dark }

/// Thanh tab kiểu YouTube trên iOS 26: một viên thuốc kính trong, mỗi mục một biểu tượng,
/// mục đang chọn tô đặc màu `accent` và nằm trên nền bầu dục mờ cùng màu. Mép kính bẻ cong nội dung phía sau.
class LiquidTabBar extends StatelessWidget {
  const LiquidTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.tone,
  }) : assert(items.length >= 2),
       assert(currentIndex >= 0 && currentIndex < items.length);

  final List<LiquidTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Tông kính. `null` thì theo giao diện hiện tại của app (sáng hoặc tối).
  final LiquidGlassTone? tone;

  static const double _height = 62;
  static const double _inset = 5;

  /// Khoảng cách tới mép màn hình: kính thì lơ lửng, kiểu phẳng thì dính sát đáy.
  static EdgeInsets marginOf(BuildContext context) => context.isFlat
      ? EdgeInsets.zero
      : EdgeInsets.only(
          left: AppSpacing.screenH,
          right: AppSpacing.screenH,
          bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.sm,
        );

  @override
  Widget build(BuildContext context) {
    if (context.isFrost) {
      return FrostTabBar(
        labels: [for (final item in items) item.label],
        currentIndex: currentIndex,
        onTap: onTap,
      );
    }
    if (context.isFlat) {
      final palette = context.palette;
      return FlatTabBar(
        currentIndex: currentIndex,
        children: [
          for (final (i, item) in items.indexed)
            _TabButton(
              item: item,
              selected: i == currentIndex,
              color: i == currentIndex ? palette.accent : palette.textSecondary,
              onTap: () => onTap(i),
            ),
        ],
      );
    }
    final resolvedTone =
        tone ??
        (CupertinoTheme.brightnessOf(context) == Brightness.dark
            ? LiquidGlassTone.dark
            : LiquidGlassTone.light);
    final dark = resolvedTone == LiquidGlassTone.dark;
    final color = dark ? CupertinoColors.white : const Color(0xFF0F0F0F);
    final accent = context.palette.accent;

    return _GlassPanel(
      radius: _height / 2,
      tone: resolvedTone,
      child: SizedBox(
        height: _height,
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: Stack(
            children: [
              // Nền bầu dục của mục đang chọn, trượt theo `currentIndex`.
              AnimatedAlign(
                duration: Duration(milliseconds: context.isLens ? 420 : 250),
                // Liquid Glass 2: trượt quá một chút rồi về, như iOS.
                curve: context.isLens
                    ? const Cubic(0.3, 1.35, 0.5, 1)
                    : Curves.easeOutCubic,
                alignment: Alignment(
                  -1 + 2 * currentIndex / (items.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / items.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: accent.withValues(alpha: dark ? 0.2 : 0.14),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _TabButton(
                        item: items[i],
                        selected: i == currentIndex,
                        color: i == currentIndex ? accent : color,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final LiquidTabItem item;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = item.avatarText;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (avatar == null)
              Icon(
                selected ? item.activeIcon ?? item.icon : item.icon,
                size: 24,
                color: color,
              )
            else
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppPalette.dark.accent,
                  border: selected ? Border.all(color: color, width: 2) : null,
                ),
                child: Text(
                  avatar,
                  style: AppTextStyles.label.copyWith(
                    color: const Color(0xFF1A1400),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ),
            const SizedBox(height: 2),
            // Thanh cao cố định: chữ dài hoặc chữ to thì thu nhỏ lại.
            ExcludeSemantics(
              child: SizedBox(
                height: 14,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      style: AppTextStyles.caption.copyWith(
                        color: color,
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tấm kính: khúc xạ + mờ nhẹ nền phía sau, tint mỏng, viền sáng ở hai góc chéo, bóng nhẹ.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.radius,
    required this.tone,
    required this.child,
  });

  final double radius;
  final LiquidGlassTone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = tone == LiquidGlassTone.dark;
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      // Bóng nằm ngoài vùng cắt nên đặt ở lớp ngoài cùng.
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Color(dark ? 0x40000000 : 0x1F000000),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: RefractionFilter(
          child: CustomPaint(
            foregroundPainter: _RimPainter(borderRadius, dark: dark),
            child: ColoredBox(
              // Đủ đậm để biểu tượng vẫn rõ khi phía sau nhiều chữ.
              color: Color(dark ? 0x4D1C1C1E : 0x4DFFFFFF),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Viền kính: một dải sáng dày ở trong (mô phỏng mép dày của kính), đường sáng mảnh ở hai
/// góc chéo, và một sợi viền tối rất mảnh ở ngoài cùng cho mép nổi khỏi nền.
class _RimPainter extends CustomPainter {
  _RimPainter(this.radius, {required this.dark});

  final BorderRadius radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;

    // Dải sáng dày và mềm sát mép trong.
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
      ..color = Color(dark ? 0x1FFFFFFF : 0x66FFFFFF);
    canvas.drawRRect(radius.toRRect(full.deflate(3.5)), glow);

    // Đường sáng mảnh: đậm ở góc trên-trái và dưới-phải.
    final rect = full.deflate(1);
    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(dark ? 0xB3FFFFFF : 0xE6FFFFFF),
          const Color(0x1AFFFFFF),
          Color(dark ? 0x80FFFFFF : 0xB3FFFFFF),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(rect);
    canvas.drawRRect(radius.toRRect(rect), highlight);

    // Viền tối mảnh ngoài cùng.
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = Color(dark ? 0x33000000 : 0x1F000000);
    canvas.drawRRect(radius.toRRect(full.deflate(0.375)), edge);
  }

  @override
  bool shouldRepaint(_RimPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.dark != dark;
}
