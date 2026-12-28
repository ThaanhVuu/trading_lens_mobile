import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/personal/alert_text.dart';
import 'package:byte_trading_mobile/feature/personal/watchlist_alert_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Future<void> showAddToWatchlistSheet(
  BuildContext context,
  String symbolCode,
) async {
  final l10n = AppLocalizations.of(context);
  final isAuthed = context.read<AuthSessionCubit>().state.isAuthenticated;
  if (!isAuthed) {
    await showNeuBottomSheet<void>(
      context: context,
      title: l10n.watchlistTitle,
      builder: (ctx) => NeuEmptyView(
        icon: CupertinoIcons.star,
        message: l10n.authGuestPrompt,
        actionLabel: l10n.loginTextButton,
        onAction: () {
          Navigator.of(ctx).pop();
          context.push(AppRouter.login);
        },
      ),
    );
    return;
  }

  final repo = getIt<WatchlistAlertRepository>();
  List<Watchlist> lists = const [];
  try {
    lists = await repo.listWatchlists();
  } catch (_) {}
  if (!context.mounted) return;

  String newName = '';
  await showNeuBottomSheet<void>(
    context: context,
    title: context.l10n.pickerTitle(symbolCode),
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in lists) ...[
          NeuPressable(
            height: AppSizes.buttonHeight,
            radius: AppRadius.md,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            onPressed: () => _submit(
              ctx,
              () => w.contains(symbolCode)
                  ? repo.removeSymbol(w.id, symbolCode)
                  : repo.addSymbol(w.id, symbolCode),
            ),
            child: Row(
              children: [
                Icon(
                  w.contains(symbolCode)
                      ? CupertinoIcons.star_fill
                      : CupertinoIcons.star,
                  size: 18,
                  color: ctx.palette.accent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    w.name,
                    style: AppTextStyles.body.copyWith(
                      color: ctx.palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  w.contains(symbolCode)
                      ? context.l10n.pickerAdded
                      : context.l10n.symbolCount(w.symbolCount),
                  style: AppTextStyles.caption.copyWith(
                    color: ctx.palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        InputField(
          placeholder: context.l10n.pickerNewList,
          icon: CupertinoIcons.add,
          onChanged: (v) => newName = v,
        ),
        const SizedBox(height: AppSpacing.sm),
        NeuPressable(
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: () {
            if (newName.trim().isEmpty) return;
            _submit(ctx, () async {
              final created = await repo.createWatchlist(newName.trim());
              await repo.addSymbol(created.id, symbolCode);
            });
          },
          child: Text(
            context.l10n.pickerCreate(symbolCode),
            style: AppTextStyles.headline.copyWith(
              color: ctx.palette.accent,
              fontSize: 15,
            ),
          ),
        ),
      ],
    ),
  );
}

Future<void> showCreateAlertSheet(
  BuildContext context, {
  String? initialSymbol,
  Future<void> Function({
    required String symbol,
    required String metric,
    required String operator,
    required double threshold,
    String? note,
    List<AlertCondition> extra,
    int? repeatHours,
  })?
  onSubmit,
}) async {
  final l10n = AppLocalizations.of(context);
  final isAuthed = context.read<AuthSessionCubit>().state.isAuthenticated;
  if (!isAuthed) {
    await showNeuBottomSheet<void>(
      context: context,
      title: l10n.alertCreate,
      builder: (ctx) => NeuEmptyView(
        icon: CupertinoIcons.bell,
        message: l10n.authGuestAlert,
        actionLabel: l10n.loginTextButton,
        onAction: () {
          Navigator.of(ctx).pop();
          context.push(AppRouter.login);
        },
      ),
    );
    return;
  }

  // Không dispose: sheet còn vẽ ô này trong lúc chạy hiệu ứng đóng.
  final symbol = TextEditingController(text: initialSymbol);
  String code = initialSymbol ?? '';
  final conditions = [_ConditionDraft()];
  String note = '';
  int? repeatHours;

  await showNeuBottomSheet<void>(
    context: context,
    title: l10n.alertCreate,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final palette = ctx.palette;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SymbolSearchField(
              controller: symbol,
              search: getIt<MarketRepository>().searchSymbols,
              placeholder: context.l10n.alertSymbolHint,
              icon: CupertinoIcons.tag,
              onCodeChanged: (v) => code = v,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final draft in conditions) ...[
              _ConditionEditor(
                key: ObjectKey(draft),
                draft: draft,
                onChanged: () => setState(() {}),
                onRemove: conditions.length > 1
                    ? () => setState(() => conditions.remove(draft))
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (conditions.length > 1)
              Text(
                l10n.alertAllHint,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            if (conditions.length < 5)
              CupertinoButton(
                onPressed: () =>
                    setState(() => conditions.add(_ConditionDraft())),
                child: Text(
                  l10n.alertAddCondition,
                  style: AppTextStyles.label.copyWith(color: palette.accent),
                ),
              ),
            InputField(
              placeholder: context.l10n.alertNoteHint,
              icon: CupertinoIcons.text_alignleft,
              onChanged: (v) => note = v,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.alertRepeat,
              style: AppTextStyles.label.copyWith(color: palette.textSecondary),
            ),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final hours in const [null, 1, 4, 24])
                  NeuChip(
                    label: hours == null
                        ? l10n.alertRepeatOnce
                        : l10n.alertRepeatHours(hours),
                    selected: repeatHours == hours,
                    onTap: () {
                      final plan = PlanCubit.instance?.state;
                      if (hours != null &&
                          plan != null &&
                          !plan.canRepeatEvery(hours)) {
                        showApiErrorDialog(
                          ctx,
                          title: l10n.alertCreate,
                          errorKey: 'market_plan_alert_repeat',
                        );
                        return;
                      }
                      setState(() => repeatHours = hours);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            NeuPressable(
              fill: palette.accent,
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              onPressed: () async {
                final ready = [for (final d in conditions) ?d.build()];
                if (code.trim().isEmpty || ready.length < conditions.length) {
                  return;
                }
                final submit =
                    onSubmit ?? getIt<WatchlistAlertRepository>().createAlert;
                await _submit(
                  ctx,
                  () => submit(
                    symbol: code.trim().toUpperCase(),
                    metric: ready.first.metric,
                    operator: ready.first.operator,
                    threshold: ready.first.threshold,
                    note: note.trim().isEmpty ? null : note.trim(),
                    extra: ready.sublist(1),
                    repeatHours: repeatHours,
                  ),
                );
              },
              child: Text(
                l10n.commonSave,
                style: AppTextStyles.headline.copyWith(
                  color: palette.onAccent,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _ConditionDraft {
  String metric = 'PRICE';
  String operator = 'GTE';
  String threshold = '';

  /// Null khi chưa nhập ngưỡng hợp lệ.
  AlertCondition? build() {
    if (AlertCondition.isEvent(metric)) return AlertCondition(metric, 'GTE', 1);
    final value = double.tryParse(threshold.trim().replaceAll(',', '.'));
    return value == null ? null : AlertCondition(metric, operator, value);
  }
}

class _ConditionEditor extends StatelessWidget {
  const _ConditionEditor({
    super.key,
    required this.draft,
    required this.onChanged,
    this.onRemove,
  });

  final _ConditionDraft draft;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final m in alertMetrics) ...[
                      NeuChip(
                        label: alertMetricLabel(l10n, m),
                        selected: draft.metric == m,
                        onTap: () {
                          draft.metric = m;
                          onChanged();
                        },
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
            if (onRemove != null)
              CupertinoButton(
                padding: const EdgeInsets.all(AppSpacing.xs),
                onPressed: onRemove,
                child: Icon(
                  CupertinoIcons.minus_circle_fill,
                  size: 20,
                  color: context.palette.danger,
                ),
              ),
          ],
        ),
        if (!AlertCondition.isEvent(draft.metric)) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final op in const ['GTE', 'GT', 'LTE', 'LT'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: NeuChip(
                      label: alertOperatorSymbol(op),
                      selected: draft.operator == op,
                      onTap: () {
                        draft.operator = op;
                        onChanged();
                      },
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InputField(
            placeholder: draft.metric == 'VOLUME_RATIO'
                ? l10n.alertRatioHint
                : l10n.alertThresholdHint,
            icon: CupertinoIcons.slider_horizontal_3,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: (v) => draft.threshold = v,
          ),
        ],
      ],
    );
  }
}

/// Gửi rồi đóng sheet; lỗi thì báo và giữ sheet để sửa.
Future<void> _submit(BuildContext sheet, Future<void> Function() action) async {
  final l10n = AppLocalizations.of(sheet);
  try {
    await action();
    if (sheet.mounted) Navigator.of(sheet).pop();
  } on ApiException catch (e) {
    if (!sheet.mounted) return;
    await showApiErrorDialog(
      sheet,
      title: l10n.watchlistTitle,
      errorKey: e.l10nKey,
    );
  }
}
