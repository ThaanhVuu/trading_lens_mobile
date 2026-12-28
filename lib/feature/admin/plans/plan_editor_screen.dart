import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/plan/plan_card.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Tạo hoặc sửa một gói, thẻ xem trước cập nhật ngay khi gõ. Trả về `true` khi có
/// thay đổi.
class PlanEditorScreen extends StatefulWidget {
  const PlanEditorScreen({super.key, this.plan, required this.repository});

  final Plan? plan;
  final PlanRepository repository;

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _Item {
  _Item(String text, this.kind) : text = TextEditingController(text: text);

  final TextEditingController text;
  String kind;
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  static const _durations = [30, 90, 180, 365];
  static const _maxItems = 12;
  static const _swatches = [
    '#3b82f6',
    '#0f9d7a',
    '#6d4aff',
    '#d9480f',
    '#c2255c',
    '#b8860b',
    '#1f2937',
  ];
  static const _kinds = {'check': '✓', 'cross': '×', 'dot': '•', 'none': 'Aa'};
  static const _templates = {
    'minimal': 'Tinh gọn',
    'promo': 'Ưu đãi',
    'quota': 'Hạn mức',
  };

  late final Plan _source = widget.plan ?? const Plan();
  late final _name = _text(_source.name);
  late final _rank = _text('${_source.rank}');
  late final _intro = _text(_source.design.intro);
  late final _promo = _text(_source.design.promo);
  late final _accent = _text(_source.design.accent);
  late final _base = _text(_source.design.base);
  late final _trial = _text(_source.trialDays);
  late final _history = _text(_source.limits.historyYears);
  late final _indicators = _text(_source.limits.indicators);
  late final _watchlist = _text(_source.limits.watchlistSymbols);
  late final _alerts = _text(_source.limits.alerts);
  late final _repeat = _text(_source.limits.alertRepeatHours);
  late final _assistant = _text(_source.limits.assistantPerDay);
  late final _prices = {
    for (final d in _durations) d: _text(_source.variant(d)?.price),
  };
  late final _items = [
    for (final i in _source.design.items) _Item(i.text, i.kind),
  ];
  late String _template = _source.design.template;
  late bool _active = _source.active;
  late final _features = {..._source.features};

  int _previewDays = 30;
  bool _busy = false;
  String? _error;

  TextEditingController _text(Object? value) =>
      TextEditingController(text: value?.toString() ?? '');

  Iterable<TextEditingController> get _controllers => [
    _name,
    _rank,
    _intro,
    _promo,
    _accent,
    _base,
    _trial,
    _history,
    _indicators,
    _watchlist,
    _alerts,
    _repeat,
    _assistant,
    ..._prices.values,
    for (final i in _items) i.text,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _number(TextEditingController c) => int.tryParse(c.text.trim());

  Plan _build() => Plan(
    id: _source.id,
    name: _name.text.trim(),
    rank: _number(_rank) ?? 0,
    isDefault: _source.isDefault,
    active: _active,
    design: PlanDesign(
      template: _template,
      accent: _accent.text.trim(),
      base: _template == 'promo' && _base.text.trim().isNotEmpty
          ? _base.text.trim()
          : null,
      intro: _intro.text.trim(),
      promo: _template == 'promo' && _promo.text.trim().isNotEmpty
          ? _promo.text.trim()
          : null,
      items: [
        for (final i in _items)
          if (i.text.text.trim().isNotEmpty)
            PlanBenefit(i.text.text.trim(), i.kind),
      ],
    ),
    features: _features,
    limits: PlanLimits(
      historyYears: _number(_history),
      indicators: _number(_indicators),
      watchlistSymbols: _number(_watchlist),
      alerts: _number(_alerts),
      alertRepeatHours: _number(_repeat),
      assistantPerDay: _number(_assistant),
    ),
    trialDays: _number(_trial),
    variants: [
      for (final MapEntry(key: days, value: c) in _prices.entries)
        if (_number(c) case final price?) PlanVariant(days, price),
    ],
    version: _source.version,
  );

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.apiErrorText(e.l10nKey);
      });
    }
  }

  void _save() {
    final plan = _build();
    final problem = plan.name.isEmpty
        ? 'Chưa đặt tên gói.'
        : !PlanDesign.isHex(plan.design.accent)
        ? 'Màu chính phải có dạng #3b82f6.'
        : plan.design.base != null && !PlanDesign.isHex(plan.design.base!)
        ? 'Màu nền phải có dạng #3b82f6.'
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    _run(() => widget.repository.save(plan));
  }

  Future<void> _delete() async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text('Xoá gói ${_source.name}?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.devicesCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (ok == true) await _run(() => widget.repository.delete(_source.id));
  }

  void _changed([String? _]) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        middle: Text(widget.plan == null ? 'Thêm gói' : 'Sửa gói'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _busy ? null : _save,
          child: Text(context.l10n.commonSave),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            if (_error != null) ...[
              Text(
                _error!,
                style: AppTextStyles.label.copyWith(color: palette.danger),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            PlanCard(
              plan: _build(),
              durationDays: _previewDays,
              badge: 'Xem trước',
            ),
            const SizedBox(height: AppSpacing.lg),
            _section('Thông tin', [
              _field('Tên gói', _name, max: 60),
              _field(
                'Thứ hạng (gói cao hơn được ưu tiên khi có nhiều gói)',
                _rank,
                number: true,
              ),
              if (!_source.isDefault)
                _choices('Trạng thái', [
                  ('Đang bán', _active, () => _active = true),
                  ('Ngừng bán', !_active, () => _active = false),
                ]),
            ]),
            _section('Trình bày', [
              _choices('Mẫu thẻ', [
                for (final MapEntry(:key, :value) in _templates.entries)
                  (value, _template == key, () => _template = key),
              ]),
              _color('Màu chính', _accent),
              if (_template == 'promo') ...[
                _color('Màu nền đầu thẻ (trống là màu chính)', _base),
                _field('Dòng ưu đãi', _promo, max: 70),
              ],
              _field('Giới thiệu', _intro, max: 140, lines: 3),
              _label('Quyền lợi'),
              for (final item in _items) _itemRow(item),
              if (_items.length < _maxItems)
                CupertinoButton(
                  onPressed: () =>
                      setState(() => _items.add(_Item('', 'check'))),
                  child: const Text('Thêm quyền lợi'),
                ),
            ]),
            _section('Hạn mức (để trống là không giới hạn)', [
              _field('Số năm lịch sử giá', _history, number: true),
              _field('Chỉ báo bật cùng lúc', _indicators, number: true),
              _field('Số mã theo dõi', _watchlist, number: true),
              _field('Số cảnh báo đang bật', _alerts, number: true),
              _field(
                'Báo lại sớm nhất sau mấy giờ (trống là chỉ báo một lần)',
                _repeat,
                number: true,
              ),
              _field('Số câu hỏi AI mỗi ngày', _assistant, number: true),
              _choices('Được dùng', [
                for (final f in PlanFeature.values)
                  (
                    f.label(context.l10n),
                    _features.contains(f),
                    () {
                      if (!_features.remove(f)) _features.add(f);
                    },
                  ),
              ]),
            ]),
            if (!_source.isDefault)
              _section('Giá theo thời hạn (để trống là không bán)', [
                for (final MapEntry(key: days, value: c) in _prices.entries)
                  _field(
                    '${PlanVariant.label(context.l10n, days)} (đồng)',
                    c,
                    number: true,
                    onTap: () => setState(() => _previewDays = days),
                  ),
                _field(
                  'Dùng thử mấy ngày (trống là không có)',
                  _trial,
                  number: true,
                ),
                Text(
                  'Đổi giá không ảnh hưởng người đã mua.',
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ]),
            if (widget.plan != null && !_source.isDefault)
              CupertinoButton(
                onPressed: _busy ? null : _delete,
                child: Text(
                  'Xoá gói',
                  style: AppTextStyles.body.copyWith(color: palette.danger),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: NeuSectionCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.headline.copyWith(
              color: context.palette.textPrimary,
            ),
          ),
          ...children,
        ],
      ),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: Text(
      text,
      style: AppTextStyles.label.copyWith(color: context.palette.textSecondary),
    ),
  );

  Widget _box(
    TextEditingController controller, {
    bool number = false,
    int? max,
    int lines = 1,
    VoidCallback? onTap,
  }) => NeuInset(
    depth: 3,
    child: CupertinoTextField(
      controller: controller,
      decoration: null,
      minLines: 1,
      maxLines: lines,
      padding: const EdgeInsets.all(AppSpacing.md),
      keyboardType: number ? TextInputType.number : null,
      inputFormatters: [
        if (number) FilteringTextInputFormatter.digitsOnly,
        if (max != null) LengthLimitingTextInputFormatter(max),
      ],
      cursorColor: context.palette.accent,
      style: AppTextStyles.body.copyWith(color: context.palette.textPrimary),
      onTap: onTap,
      onChanged: _changed,
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    bool number = false,
    int? max,
    int lines = 1,
    VoidCallback? onTap,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label(label),
      _box(controller, number: number, max: max, lines: lines, onTap: onTap),
    ],
  );

  Widget _choices(String label, List<(String, bool, VoidCallback)> options) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final (text, selected, pick) in options)
                NeuChip(
                  label: text,
                  selected: selected,
                  onTap: () => setState(pick),
                ),
            ],
          ),
        ],
      );

  Widget _color(String label, TextEditingController controller) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label(label),
      Row(
        children: [
          for (final hex in _swatches)
            Expanded(
              child: Semantics(
                button: true,
                label: hex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => controller.text = hex),
                  child: SizedBox(
                    height: AppSizes.minTouch,
                    child: Center(
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: PlanDesign.color(hex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 3,
                            color: controller.text.toLowerCase() == hex
                                ? context.palette.textPrimary
                                : const Color(0x00000000),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      _box(controller, max: 7),
    ],
  );

  Widget _itemRow(_Item item) => Padding(
    key: ObjectKey(item),
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      children: [
        NeuPressable(
          width: AppSizes.minTouch,
          height: AppSizes.minTouch,
          depth: 3,
          semanticLabel: 'Đổi ký hiệu',
          onPressed: () => setState(() {
            final kinds = _kinds.keys.toList();
            item.kind = kinds[(kinds.indexOf(item.kind) + 1) % kinds.length];
          }),
          child: Text(
            _kinds[item.kind] ?? '✓',
            style: AppTextStyles.headline.copyWith(
              color: context.palette.accent,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _box(item.text, max: 80)),
        CupertinoButton(
          padding: const EdgeInsets.all(AppSpacing.sm),
          onPressed: () => setState(() => _items.remove(item)),
          child: Icon(
            CupertinoIcons.minus_circle,
            size: 20,
            color: context.palette.danger,
          ),
        ),
      ],
    ),
  );
}
