import 'dart:async';

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Ô nhập mã có gợi ý: chờ người dùng ngừng gõ 800ms rồi mới gọi API tìm kiếm.
class SymbolSearchField extends StatefulWidget {
  const SymbolSearchField({
    super.key,
    required this.controller,
    required this.search,
    required this.placeholder,
    required this.icon,
    this.onSelected,
    this.onCodeChanged,
  });

  static const debounce = Duration(milliseconds: 800);
  static const maxResults = 6;

  final TextEditingController controller;
  final Future<List<SymbolView>> Function(String query) search;
  final String placeholder;
  final IconData icon;

  /// Nếu có, bấm gợi ý là dùng mã ngay và ô được xoá trống cho lần nhập sau.
  final ValueChanged<String>? onSelected;

  /// Nếu có, ô hiện tên đầy đủ của công ty thay vì mã, và mã được báo qua đây.
  /// Chạm vào ô đã chọn sẽ bôi đen toàn bộ, gõ là thay bằng từ khoá mới.
  final ValueChanged<String>? onCodeChanged;

  @override
  State<SymbolSearchField> createState() => _SymbolSearchFieldState();
}

class _SymbolSearchFieldState extends State<SymbolSearchField> {
  Timer? _timer;

  /// `null` là chưa có gì để hiện; rỗng là không tìm thấy.
  List<SymbolView>? _results;
  bool _loading = false;

  /// Tăng mỗi lần gõ để bỏ câu trả lời đến muộn.
  int _request = 0;

  /// Ô đang hiện một mã đã chọn (không phải chữ người dùng đang gõ).
  bool _picked = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextCleared);
    final initial = widget.controller.text.trim();
    if (widget.onCodeChanged != null && initial.isNotEmpty) {
      _picked = true;
      _showNameOf(initial.toUpperCase());
    }
  }

  // Mở sheet từ màn chi tiết thì mới có mã, phải tra tên.
  Future<void> _showNameOf(String code) async {
    final request = _request;
    try {
      final found = await widget.search(code);
      if (!mounted || request != _request) return;
      for (final s in found) {
        if (s.code == code && s.name.isNotEmpty) {
          widget.controller.text = MarketFormat.companyName(s.name);
          return;
        }
      }
    } catch (_) {
      // Không tra được tên thì cứ để mã.
    }
  }

  void _onTap() {
    if (!_picked) return;
    final controller = widget.controller;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_onTextCleared);
    super.dispose();
  }

  // Nơi dùng xoá ô sau khi thêm mã thì gợi ý cũng phải đóng theo.
  void _onTextCleared() {
    if (widget.controller.text.isEmpty) _reset();
  }

  void _reset() {
    _timer?.cancel();
    _request++;
    if (_results != null || _loading) {
      setState(() {
        _results = null;
        _loading = false;
      });
    }
  }

  void _onChanged(String text) {
    _reset();
    _picked = false;
    final query = text.trim();
    widget.onCodeChanged?.call(query.toUpperCase());
    if (query.isEmpty) return;
    final request = _request;
    _timer = Timer(SymbolSearchField.debounce, () async {
      setState(() => _loading = true);
      var found = const <SymbolView>[];
      var failed = false;
      try {
        found = await widget.search(query);
      } catch (_) {
        failed = true;
      }
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _results = failed
            ? null
            : found.take(SymbolSearchField.maxResults).toList();
      });
    });
  }

  void _select(SymbolView symbol) {
    final onSelected = widget.onSelected;
    final onCodeChanged = widget.onCodeChanged;
    final shown = onCodeChanged != null && symbol.name.isNotEmpty
        ? MarketFormat.companyName(symbol.name)
        : symbol.code;
    widget.controller.text = onSelected == null ? shown : '';
    _picked = onSelected == null;
    onCodeChanged?.call(symbol.code);
    _reset();
    FocusScope.of(context).unfocus();
    onSelected?.call(symbol.code);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final results = _results;
    final secondary = AppTextStyles.label.copyWith(
      color: palette.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputField(
          controller: widget.controller,
          placeholder: widget.placeholder,
          icon: widget.icon,
          onChanged: _onChanged,
          onTap: widget.onCodeChanged == null ? null : _onTap,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: CupertinoActivityIndicator(),
          )
        else if (results != null && results.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(l10n.symbolSearchEmpty, style: secondary),
          )
        else if (results != null)
          for (final s in results)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _select(s),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        s.code,
                        style: AppTextStyles.body.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        MarketFormat.companyName(s.name),
                        style: secondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      s.exchange,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
