import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Thẻ giới thiệu một gói, vẽ theo mẫu và màu quản trị viên chọn. Màn sửa gói dùng
/// lại đúng thẻ này để xem trước.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    required this.durationDays,
    this.badge,
    this.actions = const [],
  });

  final Plan plan;
  final int durationDays;

  /// Nhãn cạnh tên gói, ví dụ "Đang dùng".
  final String? badge;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final design = plan.design;
    final accent = PlanDesign.color(design.accent) ?? context.palette.accent;
    final promo = design.template == 'promo';
    final fill = promo ? PlanDesign.color(design.base) ?? accent : null;
    final onFill = fill == null ? null : PlanDesign.textOn(fill);

    return NeuBox(
      depth: 4,
      radius: AppRadius.lg,
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (promo && design.promo != null)
              Container(
                color: accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  design.promo!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(
                    color: PlanDesign.textOn(accent),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else if (!promo)
              Container(height: 4, color: accent),
            Container(
              color: fill?.withValues(alpha: 0.92),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _header(context, accent, onFill),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                promo ? AppSpacing.lg : 0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (design.template == 'quota') ...[
                    _quotas(context, accent),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  for (final item in design.items)
                    _benefit(context, item, accent),
                  if (actions.isNotEmpty) const SizedBox(height: AppSpacing.md),
                  ...actions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, Color accent, Color? onFill) {
    final l10n = context.l10n;
    final palette = context.palette;
    final primary = onFill ?? palette.textPrimary;
    final secondary = onFill?.withValues(alpha: 0.85) ?? palette.textSecondary;
    final variant = plan.variant(durationDays);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                plan.name,
                style: AppTextStyles.title.copyWith(color: primary),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: onFill ?? accent,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  badge!,
                  style: AppTextStyles.caption.copyWith(
                    color: PlanDesign.textOn(onFill ?? accent),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        if (plan.design.intro.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            plan.design.intro,
            style: AppTextStyles.body.copyWith(color: secondary),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (plan.isDefault)
          Text(
            planPrice(0),
            style: AppTextStyles.title.copyWith(color: primary),
          )
        else if (variant == null)
          Text(
            l10n.planNoVariant,
            style: AppTextStyles.body.copyWith(color: secondary),
          )
        else
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              Text(
                planPrice(variant.price),
                style: AppTextStyles.title.copyWith(
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                variant.months > 1
                    ? l10n.planPerMonth(
                        planPrice(variant.price / variant.months),
                      )
                    : '/ ${PlanVariant.label(l10n, durationDays)}',
                style: AppTextStyles.label.copyWith(color: secondary),
              ),
            ],
          ),
      ],
    );
  }

  Widget _quotas(BuildContext context, Color accent) => Column(
    children: [
      for (final (label, value) in plan.limits.rows(context.l10n))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                value,
                style: AppTextStyles.bodyNumber.copyWith(
                  color: context.palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _benefit(BuildContext context, PlanBenefit item, Color accent) {
    final palette = context.palette;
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
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : Icon(
                      missing
                          ? CupertinoIcons.xmark
                          : CupertinoIcons.checkmark_alt,
                      size: missing ? 14 : 18,
                      color: missing ? palette.textSecondary : accent,
                    ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              item.text,
              style: AppTextStyles.body.copyWith(
                color: missing ? palette.textSecondary : palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
