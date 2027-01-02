import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Thẻ giới thiệu một gói, vẽ theo kiểu và màu quản trị viên chọn. Màn sửa gói dùng
/// lại đúng thẻ này để xem trước.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    this.badge,
    this.onTap,
    this.showLimits = false,
  });

  final Plan plan;

  /// Nhãn cạnh tên gói, ví dụ "Đang dùng".
  final String? badge;

  /// Mở các thời hạn của gói.
  final VoidCallback? onTap;

  /// Hiện bảng hạn mức dù mẫu thẻ không có.
  final bool showLimits;

  @override
  Widget build(BuildContext context) {
    final design = plan.design;
    final style = design.style;
    final palette = context.palette;
    final ink = _Ink.of(context, design);
    final promo = design.template == 'promo';
    // Cả thẻ đã có màu thì đầu thẻ không tô riêng nữa.
    final header = promo && !style.filled ? ink.base : null;
    final onHeader = header == null
        ? null
        : _Ink.on(header, accent: ink.accent, custom: style.textColor);
    final radius = switch (style.corner) {
      'small' => AppRadius.md,
      'large' => 32.0,
      _ => AppRadius.lg,
    };
    final borderWidth = switch (style.border) {
      'thin' => 1.0,
      'bold' => 3.0,
      _ => 0.0,
    };
    final promoLine = design.promo;

    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        foregroundPainter: borderWidth == 0
            ? null
            : _BorderPainter(ink.accent, borderWidth, radius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.background == 'solid' ? ink.base : null,
            gradient: style.background == 'gradient'
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: switch (style.direction) {
                      'down' => Alignment.bottomLeft,
                      'right' => Alignment.topRight,
                      _ => Alignment.bottomRight,
                    },
                    colors: [ink.base, ink.end],
                  )
                : null,
          ),
          child: CustomPaint(
            painter: style.pattern == 'none'
                ? null
                : PlanPatternPainter(
                    style.pattern,
                    (style.filled ? ink.primary : ink.accent).withValues(
                      alpha: 0.1,
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (promoLine != null)
                  Container(
                    color: ink.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      promoLine,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.label.copyWith(
                        color: PlanDesign.textOn(ink.accent),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else if (!promo && !style.filled)
                  Container(height: 4, color: ink.accent),
                Container(
                  color: header?.withValues(alpha: 0.92),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _header(context, onHeader ?? ink),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    header == null ? 0 : AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (design.template == 'quota' || showLimits) ...[
                        _quotas(context, ink),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      for (final item in design.items) _benefit(item, ink),
                      if (onTap != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: style.align == 'center'
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [
                            Text(
                              plan.isDefault
                                  ? context.l10n.planSeeDetail
                                  : context.l10n.planSeeTerms,
                              style: AppTextStyles.label.copyWith(
                                color: ink.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              CupertinoIcons.chevron_right,
                              size: 14,
                              color: ink.accent,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Nền đặc thì không để lớp kính của thẻ thường lộ ra ở viền.
    card = NeuBox(
      depth: 4,
      radius: radius,
      color: style.filled ? ink.base : null,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: palette.textPrimary),
        child: card,
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      ),
    );
  }

  Widget _header(BuildContext context, _Ink ink) {
    final l10n = context.l10n;
    final style = plan.design.style;
    final center = style.align == 'center';
    final align = center ? TextAlign.center : TextAlign.start;
    final icon = planIcons[style.icon];
    final labels = [?plan.design.label, ?badge];
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (labels.isNotEmpty) ...[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final text in labels)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: ink.accent,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    text,
                    style: AppTextStyles.caption.copyWith(
                      color: PlanDesign.textOn(ink.accent),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 26, color: ink.accent),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                plan.name,
                textAlign: align,
                style: AppTextStyles.title.copyWith(
                  color: ink.primary,
                  fontSize: switch (style.nameSize) {
                    'large' => 26,
                    'huge' => 34,
                    _ => null,
                  },
                  fontWeight: style.nameSize == 'medium'
                      ? null
                      : FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        if (plan.design.intro.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            plan.design.intro,
            textAlign: align,
            style: AppTextStyles.body.copyWith(color: ink.secondary),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          plan.isDefault
              ? l10n.planFree
              : switch (plan.lowestPerDay) {
                  final price? => l10n.planFromPerDay(planPrice(price)),
                  null => l10n.planNotSold,
                },
          textAlign: align,
          style: AppTextStyles.headline.copyWith(
            color: ink.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _quotas(BuildContext context, _Ink ink) => Column(
    children: [
      for (final (label, value) in plan.limits.rows(context.l10n))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(color: ink.secondary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                value,
                style: AppTextStyles.bodyNumber.copyWith(
                  color: ink.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _benefit(PlanBenefit item, _Ink ink) {
    final missing = item.kind == 'cross';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.kind != 'none') ...[
            SizedBox(
              width: 20,
              height: 20,
              child: item.kind == 'dot'
                  ? Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: ink.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : Icon(
                      missing
                          ? CupertinoIcons.xmark
                          : CupertinoIcons.checkmark_alt,
                      size: missing ? 14 : 18,
                      color: missing ? ink.secondary : ink.accent,
                    ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              item.text,
              style: AppTextStyles.body.copyWith(
                color: missing ? ink.secondary : ink.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Màu chữ và màu nhấn đã chỉnh để đọc được trên nền của thẻ.
class _Ink {
  const _Ink({
    required this.base,
    required this.end,
    required this.accent,
    required this.primary,
    required this.secondary,
  });

  final Color base;
  final Color end;
  final Color accent;
  final Color primary;
  final Color secondary;

  factory _Ink.of(BuildContext context, PlanDesign design) {
    final palette = context.palette;
    final style = design.style;
    final accent = PlanDesign.color(design.accent) ?? palette.accent;
    final base = PlanDesign.color(design.base) ?? accent;
    if (style.filled) {
      final end = style.background == 'gradient'
          ? PlanDesign.color(style.baseEnd) ?? base
          : base;
      return _Ink.on(base, end: end, accent: accent, custom: style.textColor);
    }
    return _Ink(
      base: base,
      end: base,
      accent: accent,
      primary: palette.textPrimary,
      secondary: palette.textSecondary,
    );
  }

  /// Màu chữ tự chọn mà khó đọc trên nền thì bỏ qua; màu nhấn chìm vào nền thì
  /// dùng luôn màu chữ.
  factory _Ink.on(
    Color base, {
    Color? end,
    required Color accent,
    String? custom,
  }) {
    final last = end ?? base;
    double worst(Color c) =>
        math.min(PlanDesign.contrast(c, base), PlanDesign.contrast(c, last));
    final wanted = PlanDesign.color(custom);
    const black = Color(0xFF111111);
    const white = Color(0xFFFFFFFF);
    final primary = wanted != null && worst(wanted) >= 4.5
        ? wanted
        : worst(black) > worst(white)
        ? black
        : white;
    return _Ink(
      base: base,
      end: last,
      accent: worst(accent) >= 3 ? accent : primary,
      primary: primary,
      secondary: primary.withValues(alpha: 0.85),
    );
  }
}

/// Biểu tượng chọn được cho thẻ gói; tên trùng với máy chủ.
const planIcons = <String, IconData>{
  'star': CupertinoIcons.star_fill,
  'sparkles': CupertinoIcons.sparkles,
  'rocket': CupertinoIcons.rocket_fill,
  'bolt': CupertinoIcons.bolt_fill,
  'flame': CupertinoIcons.flame_fill,
  'gift': CupertinoIcons.gift_fill,
  'shield': CupertinoIcons.shield_fill,
  'chart': CupertinoIcons.chart_bar_alt_fill,
  'heart': CupertinoIcons.heart_fill,
  'medal': CupertinoIcons.rosette,
  'seal': CupertinoIcons.checkmark_seal_fill,
  'idea': CupertinoIcons.lightbulb_fill,
  'moon': CupertinoIcons.moon_stars_fill,
};

class _BorderPainter extends CustomPainter {
  const _BorderPainter(this.color, this.width, this.radius);

  final Color color;
  final double width;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(width / 2),
      Radius.circular(radius - width / 2),
    ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color,
  );

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.color != color || old.width != width || old.radius != radius;
}

/// Hoạ tiết mờ phủ nền thẻ: dots, grid, rings hoặc waves.
class PlanPatternPainter extends CustomPainter {
  const PlanPatternPainter(this.pattern, this.color);

  final String pattern;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    switch (pattern) {
      case 'dots':
        final dot = Paint()..color = color;
        for (var y = 10.0; y < size.height; y += 20) {
          for (var x = 10.0; x < size.width; x += 20) {
            canvas.drawCircle(Offset(x, y), 2, dot);
          }
        }
      case 'grid':
        for (var x = 24.0; x < size.width; x += 24) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
        }
        for (var y = 24.0; y < size.height; y += 24) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
        }
      case 'rings':
        for (var r = 40.0; r <= 200; r += 32) {
          canvas.drawCircle(Offset(size.width, 0), r, line);
        }
      case 'waves':
        for (var y = 20.0; y < size.height + 20; y += 28) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x < size.width; x += 40) {
            path
              ..quadraticBezierTo(x + 10, y - 10, x + 20, y)
              ..quadraticBezierTo(x + 30, y + 10, x + 40, y);
          }
          canvas.drawPath(path, line);
        }
    }
  }

  @override
  bool shouldRepaint(PlanPatternPainter old) =>
      old.pattern != pattern || old.color != color;
}
