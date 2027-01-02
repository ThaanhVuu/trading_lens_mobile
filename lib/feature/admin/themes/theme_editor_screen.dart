import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ThemeEditResult { saved, deleted }

/// Mở màn tạo chủ đề, hoặc sửa [group]. Trả về `null` khi không đổi gì.
Future<ThemeEditResult?> openThemeEditor(
  BuildContext context, {
  GroupMembers? group,
}) {
  final user = context.read<AuthSessionCubit>().state.user;
  return Navigator.of(context, rootNavigator: true).push<ThemeEditResult>(
    CupertinoPageRoute(
      builder: (_) => ThemeEditorScreen(
        group: group,
        repository: getIt<MarketRepository>(),
        canSave:
            (group == null ? user?.canCreateThemes : user?.canUpdateThemes) ??
            false,
        canDelete: user?.canDeleteThemes ?? false,
      ),
    ),
  );
}

class ThemeEditorScreen extends StatefulWidget {
  const ThemeEditorScreen({
    super.key,
    this.group,
    required this.repository,
    this.canSave = true,
    this.canDelete = true,
  });

  final GroupMembers? group;
  final MarketRepository repository;
  final bool canSave;
  final bool canDelete;

  @override
  State<ThemeEditorScreen> createState() => _ThemeEditorScreenState();
}

class _ThemeEditorScreenState extends State<ThemeEditorScreen> {
  late final _label = TextEditingController(text: widget.group?.label);
  late final _sourceName = TextEditingController(
    text: widget.group?.sourceName,
  );
  late final _source = TextEditingController(text: widget.group?.source);
  final _symbol = TextEditingController();
  late final _symbols = <String>{...?widget.group?.symbols};
  String _typed = '';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _sourceName.dispose();
    _source.dispose();
    _symbol.dispose();
    super.dispose();
  }

  /// Nhận cả một mã lẫn danh sách dán vào, cách nhau bằng dấu phẩy hoặc khoảng trắng.
  void _addTyped() {
    final codes = _typed
        .toUpperCase()
        .split(RegExp(r'[^A-Z0-9]+'))
        .where((c) => c.isNotEmpty);
    if (codes.isEmpty) return;
    setState(() {
      _symbols.addAll(codes);
      _typed = '';
      _error = null;
    });
    _symbol.clear();
  }

  Future<void> _run(
    Future<void> Function() action,
    ThemeEditResult result,
  ) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        // Câu của máy chủ kể rõ mã nào sai, câu chung của app thì không.
        _error =
            e.code == 'market.theme_symbols_unknown' && e.messages.isNotEmpty
            ? e.messages.first
            : context.l10n.apiError(e.l10nKey);
      });
    }
  }

  void _save() {
    _addTyped();
    if (_label.text.trim().isEmpty ||
        _sourceName.text.trim().isEmpty ||
        _source.text.trim().isEmpty ||
        _symbols.isEmpty) {
      setState(() => _error = context.l10n.apiError('common_required'));
      return;
    }
    _run(
      () => widget.repository.saveTheme(
        slug: widget.group?.code,
        label: _label.text.trim(),
        symbols: _symbols.toList(),
        source: _source.text.trim(),
        sourceName: _sourceName.text.trim(),
      ),
      ThemeEditResult.saved,
    );
  }

  Future<void> _delete() async {
    final group = widget.group!;
    final l10n = context.l10n;
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.themeDeleteTitle(group.label)),
        content: Text(l10n.themeDeleteBody),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => widget.repository.deleteTheme(group.code),
      ThemeEditResult.deleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final label = AppTextStyles.label.copyWith(color: palette.textSecondary);
    final codes = _symbols.toList()..sort();

    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(widget.group == null ? l10n.themeNew : l10n.themeEdit),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Text(l10n.themeName, style: label),
            const SizedBox(height: AppSpacing.xs),
            InputField(
              controller: _label,
              placeholder: l10n.themeNameHint,
              icon: CupertinoIcons.tag,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.themeSourceName, style: label),
            const SizedBox(height: AppSpacing.xs),
            InputField(
              controller: _sourceName,
              placeholder: l10n.themeSourceNameHint,
              icon: CupertinoIcons.building_2_fill,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.themeSourceLink, style: label),
            const SizedBox(height: AppSpacing.xs),
            InputField(
              controller: _source,
              placeholder: 'https://',
              icon: CupertinoIcons.link,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.themeSymbols(codes.length), style: label),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SymbolSearchField(
                    controller: _symbol,
                    search: (q) => widget.repository.searchSymbols(q),
                    placeholder: l10n.themeSymbolsHint,
                    icon: CupertinoIcons.search,
                    onCodeChanged: (v) => _typed = v,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                NeuPressable(
                  height: AppSizes.inputHeight,
                  radius: AppRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  onPressed: _addTyped,
                  child: Text(
                    l10n.themeAddSymbol,
                    style: AppTextStyles.label.copyWith(color: palette.accent),
                  ),
                ),
              ],
            ),
            if (codes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              NeuSectionCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Wrap(
                  spacing: AppSpacing.lg,
                  children: [
                    for (final code in codes)
                      Semantics(
                        button: true,
                        label: l10n.themeRemoveSymbol(code),
                        excludeSemantics: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _busy
                              ? null
                              : () => setState(() => _symbols.remove(code)),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSizes.minTouch,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  code,
                                  style: AppTextStyles.label.copyWith(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  CupertinoIcons.xmark,
                                  size: 13,
                                  color: palette.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: AppTextStyles.label.copyWith(color: palette.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (widget.canSave)
              NeuPressable(
                fill: palette.accent,
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: _busy ? null : _save,
                child: Text(
                  l10n.commonSave,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.onAccent,
                    fontSize: 15,
                  ),
                ),
              ),
            if (widget.group != null && widget.canDelete)
              CupertinoButton(
                onPressed: _busy ? null : _delete,
                child: Text(
                  l10n.themeDelete,
                  style: AppTextStyles.label.copyWith(color: palette.danger),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
