import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:byte_trading_mobile/core/widget/market/as_of_date_chip.dart';
import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/feature/portfolio/portfolio_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Trả về true khi đã ghi được giao dịch. Chưa đăng nhập thì mở màn đăng nhập.
Future<bool> showTradeSheet(
  BuildContext context, {
  required PortfolioRepository repository,
  String? symbol,
}) async {
  if (!context.read<AuthSessionCubit>().state.isAuthenticated) {
    await context.push(AppRouter.login);
    return false;
  }
  final saved = await showNeuBottomSheet<bool>(
    context: context,
    title: context.l10n.portfolioAdd,
    builder: (_) => TradeForm(repository: repository, symbol: symbol),
  );
  return saved ?? false;
}

class TradeForm extends StatefulWidget {
  const TradeForm({super.key, required this.repository, this.symbol});

  final PortfolioRepository repository;
  final String? symbol;

  @override
  State<TradeForm> createState() => _TradeFormState();
}

class _TradeFormState extends State<TradeForm> {
  late final _symbol = TextEditingController(text: widget.symbol);
  late String _code = widget.symbol ?? '';
  bool _buy = true;
  bool _saving = false;
  String _quantity = '';
  String _price = '';
  DateTime? _date;
  String? _errorKey;

  @override
  void dispose() {
    _symbol.dispose();
    super.dispose();
  }

  /// Chấp nhận cả "1.000" lẫn "1,000".
  static int? _number(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[.,\s]'), ''));

  Future<void> _save() async {
    final quantity = _number(_quantity);
    final price = _number(_price);
    if (_code.trim().isEmpty ||
        quantity == null ||
        (price == null && _price.trim().isNotEmpty)) {
      setState(() => _errorKey = 'common_required');
      return;
    }
    setState(() {
      _saving = true;
      _errorKey = null;
    });
    try {
      await widget.repository.record(
        symbol: _code.trim().toUpperCase(),
        buy: _buy,
        quantity: quantity,
        price: price?.toDouble(),
        date: apiDate(_date),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorKey = e.l10nKey;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuSegmentedGroove<bool>(
          items: const [true, false],
          selected: _buy,
          onChanged: (v) => setState(() => _buy = v),
          labelBuilder: (v) => v ? l10n.portfolioBuy : l10n.portfolioSell,
        ),
        const SizedBox(height: AppSpacing.md),
        SymbolSearchField(
          controller: _symbol,
          search: (q) => getIt<MarketRepository>().searchSymbols(q),
          placeholder: l10n.alertSymbolHint,
          icon: CupertinoIcons.tag,
          onCodeChanged: (v) => _code = v,
        ),
        const SizedBox(height: AppSpacing.sm),
        InputField(
          placeholder: l10n.portfolioQuantityHint,
          icon: CupertinoIcons.number,
          keyboardType: TextInputType.number,
          onChanged: (v) => _quantity = v,
        ),
        const SizedBox(height: AppSpacing.sm),
        InputField(
          placeholder: l10n.portfolioPriceHint,
          icon: CupertinoIcons.money_dollar,
          keyboardType: TextInputType.number,
          onChanged: (v) => _price = v,
        ),
        const SizedBox(height: AppSpacing.sm),
        AsOfDateChip(
          date: _date,
          emptyLabel: l10n.portfolioToday,
          limitedByPlan: false,
          onChanged: (v) => setState(() => _date = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _errorKey == null ? l10n.portfolioNote : l10n.apiError(_errorKey!),
          style: AppTextStyles.caption.copyWith(
            color: _errorKey == null ? palette.textSecondary : palette.danger,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NeuPressable(
          fill: palette.accent,
          height: AppSizes.buttonHeight,
          radius: AppRadius.pill,
          onPressed: _saving ? null : _save,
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
  }
}
