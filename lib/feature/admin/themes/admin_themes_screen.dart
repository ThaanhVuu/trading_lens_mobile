import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/state_views.dart';
import 'package:byte_trading_mobile/feature/admin/themes/theme_editor_screen.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Các chủ đề đang có; bấm để sửa, dấu cộng để thêm.
class AdminThemesScreen extends StatefulWidget {
  const AdminThemesScreen({super.key, required this.repository});

  final MarketRepository repository;

  @override
  State<AdminThemesScreen> createState() => _AdminThemesScreenState();
}

class _AdminThemesScreenState extends State<AdminThemesScreen> {
  List<GroupSummary>? _themes;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final groups = await widget.repository.fetchGroups();
      if (!mounted) return;
      setState(() => _themes = groups.where((g) => g.kind == 'THEME').toList());
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  Future<void> _edit(GroupSummary? theme) async {
    try {
      final group = theme == null
          ? null
          : await widget.repository.fetchGroupSymbols(theme.slug);
      if (!mounted) return;
      final result = await openThemeEditor(context, group: group);
      if (result != null && mounted) await _load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorKey = e.l10nKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final themes = _themes;
    final user = context.watch<AuthSessionCubit>().state.user;
    final canOpen =
        user != null && (user.canUpdateThemes || user.canDeleteThemes);
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        border: null,
        middle: Text(l10n.themesTitle),
        trailing: user?.canCreateThemes ?? false
            ? NavIconButton(
                size: 24,
                onPressed: () => _edit(null),
                icon: CupertinoIcons.add,
                label: l10n.themeNew,
              )
            : null,
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            if (_errorKey != null)
              NeuErrorView(message: l10n.apiError(_errorKey!), onRetry: _load)
            else if (themes == null)
              const NeuSkeleton(height: 320)
            else
              NeuSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, theme) in themes.indexed)
                      _ThemeRow(
                        theme: theme,
                        showDivider: i > 0,
                        onTap: canOpen ? () => _edit(theme) : null,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.theme,
    required this.showDivider,
    required this.onTap,
  });

  final GroupSummary theme;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: showDivider ? context.rowDivider(inset: AppSpacing.md) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.groupTitle(theme.label, theme.symbolCount),
                    style: AppTextStyles.body.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (theme.sourceName case final name?) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.themeSource(name),
                      style: AppTextStyles.label.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: palette.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
