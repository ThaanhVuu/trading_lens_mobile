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
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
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
            onPressed: () =>
                _submit(ctx, () => repo.addSymbol(w.id, symbolCode)),
            child: Row(
              children: [
                Icon(CupertinoIcons.star, size: 18, color: ctx.palette.accent),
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
                  context.l10n.symbolCount(w.symbolCount),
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

  // Không dispose: sheet còn vẽ ô này trong lúc chạy hiệu ứng đóng.
  final symbol = TextEditingController(text: initialSymbol);
  String code = initialSymbol ?? '';
  String metric = 'PRICE';
  String operator = 'GTE';
  String threshold = '';
  String note = '';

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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (final m in const [
                    'PRICE',
                    'VOLUME',
                    'CHANGE_PCT',
                    'RSI',
                  ]) ...[
                    NeuChip(
                      label: m,
                      selected: metric == m,
                      onTap: () => setState(() => metric = m),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                for (final op in const ['GTE', 'GT', 'LTE', 'LT'])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: NeuChip(
                        label: alertOperatorSymbol(op),
                        selected: operator == op,
                        onTap: () => setState(() => operator = op),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            InputField(
              placeholder: context.l10n.alertThresholdHint,
              icon: CupertinoIcons.slider_horizontal_3,
              keyboardType: TextInputType.number,
              onChanged: (v) => threshold = v,
            ),
            const SizedBox(height: AppSpacing.sm),
            InputField(
              placeholder: context.l10n.alertNoteHint,
              icon: CupertinoIcons.text_alignleft,
              onChanged: (v) => note = v,
            ),
            const SizedBox(height: AppSpacing.lg),
            NeuPressable(
              height: AppSizes.buttonHeight,
              radius: AppRadius.pill,
              onPressed: () async {
                final th = double.tryParse(threshold.trim());
                if (code.trim().isEmpty || th == null) return;
                final submit =
                    onSubmit ?? getIt<WatchlistAlertRepository>().createAlert;
                await _submit(
                  ctx,
                  () => submit(
                    symbol: code.trim().toUpperCase(),
                    metric: metric,
                    operator: operator,
                    threshold: th,
                    note: note.trim().isEmpty ? null : note.trim(),
                  ),
                );
              },
              child: Text(
                l10n.commonSave,
                style: AppTextStyles.headline.copyWith(
                  color: palette.accent,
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

/// Gửi rồi đóng sheet; lỗi thì báo và giữ sheet để sửa.
Future<void> _submit(BuildContext sheet, Future<void> Function() action) async {
  final l10n = AppLocalizations.of(sheet);
  try {
    await action();
    if (sheet.mounted) Navigator.of(sheet).pop();
  } on ApiException catch (e) {
    if (!sheet.mounted) return;
    await showCupertinoDialog<void>(
      context: sheet,
      builder: (ctx) => NeuAlertDialog(
        title: l10n.watchlistTitle,
        message: l10n.apiError(e.l10nKey),
        buttonText: l10n.commonOk,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
