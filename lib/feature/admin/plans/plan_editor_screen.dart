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
  const PlanEditorScreen({
    super.key,
    this.plan,
    required this.repository,
    this.canSave = true,
    this.canDelete = true,
    this.canDesign = true,
  });

  final Plan? plan;
  final PlanRepository repository;
  final bool canSave;
  final bool canDelete;

  /// Được nhờ AI thiết kế thẻ.
  final bool canDesign;

  @override
  State<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _Item {
  _Item(String text, this.kind) : text = TextEditingController(text: text);

  final TextEditingController text;
  String kind;
}

/// Một kỳ hạn đang bán: số ngày tự đặt và giá.
class _Term {
  _Term([PlanVariant? v])
    : days = TextEditingController(text: v?.durationDays.toString() ?? ''),
      price = TextEditingController(text: v?.price.toString() ?? '');

  final TextEditingController days;
  final TextEditingController price;

  void dispose() {
    days.dispose();
    price.dispose();
  }
}

class _PlanEditorScreenState extends State<PlanEditorScreen> {
  static const _maxTerms = 12;
  static const _maxDays = 3650;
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
  static const _backgrounds = {
    'plain': 'Theo app',
    'solid': 'Một màu',
    'gradient': 'Chuyển màu',
  };
  static const _directions = {
    'diagonal': 'Chéo',
    'down': 'Dọc',
    'right': 'Ngang',
  };
  static const _patterns = {
    'none': 'Không',
    'dots': 'Chấm',
    'grid': 'Ô lưới',
    'rings': 'Vòng tròn',
    'waves': 'Sóng',
  };
  static const _aligns = {'left': 'Trái', 'center': 'Giữa'};
  static const _corners = {'small': 'Ít', 'medium': 'Vừa', 'large': 'Nhiều'};
  static const _borders = {'none': 'Không', 'thin': 'Mảnh', 'bold': 'Đậm'};
  static const _nameSizes = {
    'medium': 'Vừa',
    'large': 'Lớn',
    'huge': 'Rất lớn',
  };

  late final Plan _source = widget.plan ?? const Plan();
  late final _name = _text(_source.name);
  late final _rank = _text('${_source.rank}');
  late final _intro = _text(_source.design.intro);
  late final _promo = _text(_source.design.promo);
  late final _accent = _text(_source.design.accent);
  late final _base = _text(_source.design.base);
  late final _labelText = _text(_source.design.label);
  late final _baseEnd = _text(_source.design.style.baseEnd);
  late final _textColor = _text(_source.design.style.textColor);
  final _prompt = TextEditingController();
  late final _trial = _text(_source.trialDays);
  late final _history = _text(_source.limits.historyYears);
  late final _indicators = _text(_source.limits.indicators);
  late final _watchlist = _text(_source.limits.watchlistSymbols);
  late final _alerts = _text(_source.limits.alerts);
  late final _repeat = _text(_source.limits.alertRepeatHours);
  late final _assistant = _text(_source.limits.assistantPerDay);
  late final _terms = [
    for (final v in _source.variants)
      if (v.active) _Term(v),
  ];
  late final _items = [
    for (final i in _source.design.items) _Item(i.text, i.kind),
  ];
  late String _template = _source.design.template;

  /// Các lựa chọn của thẻ. Màu lấy từ ô nhập, không lấy ở đây.
  late PlanStyle _style = _source.design.style;

  /// Thiết kế trước khi thử gợi ý của AI, để quay lại được.
  PlanDesign? _beforeAi;
  List<PlanLook> _looks = const [];
  PlanLook? _picked;
  bool _designing = false;
  String? _designError;
  late bool _active = _source.active;
  late final _features = {..._source.features};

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
    _labelText,
    _baseEnd,
    _textColor,
    _prompt,
    _trial,
    _history,
    _indicators,
    _watchlist,
    _alerts,
    _repeat,
    _assistant,
    for (final t in _terms) ...[t.days, t.price],
    for (final i in _items) i.text,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  static String? _optional(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  PlanStyle _styleWith({
    String? baseEnd,
    String? textColor,
    String? background,
    String? direction,
    String? pattern,
    String? icon,
    String? align,
    String? corner,
    String? border,
    String? nameSize,
  }) => PlanStyle(
    baseEnd: baseEnd,
    textColor: textColor,
    background: background ?? _style.background,
    direction: direction ?? _style.direction,
    pattern: pattern ?? _style.pattern,
    icon: icon ?? _style.icon,
    align: align ?? _style.align,
    corner: corner ?? _style.corner,
    border: border ?? _style.border,
    nameSize: nameSize ?? _style.nameSize,
  );

  /// Đưa một thiết kế vào các ô nhập; quyền lợi giữ nguyên.
  void _apply(PlanDesign design) {
    _template = design.template;
    _style = design.style;
    _accent.text = design.accent;
    _base.text = design.base ?? '';
    _baseEnd.text = design.style.baseEnd ?? '';
    _textColor.text = design.style.textColor ?? '';
    _intro.text = design.intro;
    _promo.text = design.promo ?? '';
    _labelText.text = design.label ?? '';
  }

  /// Điều có thật của gói, để AI viết lời giới thiệu không bịa.
  String _facts(Plan plan) {
    final l10n = context.l10n;
    return [
      for (final i in plan.design.items)
        '${i.kind == 'cross' ? 'Không có' : 'Có'}: ${i.text}',
      for (final f in plan.features) 'Tính năng: ${f.label(l10n)}',
      for (final (name, value) in plan.limits.rows(l10n)) '$name: $value',
      for (final t in plan.terms)
        '${PlanVariant.label(l10n, t.durationDays)}: ${planPrice(t.price)}',
      if (plan.trialDays case final days?) 'Dùng thử $days ngày',
    ].join('\n');
  }

  Future<void> _design() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _designing = true;
      _designError = null;
    });
    final plan = _build();
    try {
      final looks = await widget.repository.suggestLooks(
        plan,
        _prompt.text.trim(),
        _facts(plan),
      );
      if (!mounted) return;
      setState(() {
        _looks = looks;
        _beforeAi ??= plan.design;
        if (looks.firstOrNull case final first?) {
          _picked = first;
          _apply(first.design);
        }
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _designError = context.l10n.apiErrorText(e.l10nKey));
      }
    }
    if (mounted) setState(() => _designing = false);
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
      base: _optional(_base),
      intro: _intro.text.trim(),
      promo: _optional(_promo),
      label: _optional(_labelText),
      style: _styleWith(
        baseEnd: _optional(_baseEnd),
        textColor: _optional(_textColor),
      ),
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
      for (final t in _terms)
        if ((_number(t.days), _number(t.price)) case (
          final days?,
          final price?,
        ))
          PlanVariant(days, price),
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

  String? _termProblem() {
    final seen = <int>{};
    for (final t in _terms) {
      final days = _number(t.days);
      if (days == null || days < 1 || days > _maxDays) {
        return 'Số ngày của mỗi thời hạn phải từ 1 đến $_maxDays.';
      }
      if (!seen.add(days)) return 'Thời hạn $days ngày bị trùng.';
      if (_number(t.price) == null) return 'Chưa nhập giá cho $days ngày.';
    }
    return null;
  }

  void _save() {
    final plan = _build();
    final problem = plan.name.isEmpty
        ? 'Chưa đặt tên gói.'
        : !PlanDesign.isHex(plan.design.accent)
        ? 'Màu chính phải có dạng #3b82f6.'
        : [
            plan.design.base,
            plan.design.style.baseEnd,
            plan.design.style.textColor,
          ].nonNulls.any((c) => !PlanDesign.isHex(c))
        ? 'Màu nền và màu chữ phải có dạng #3b82f6.'
        : _style.background == 'gradient' && plan.design.style.baseEnd == null
        ? 'Nền chuyển màu cần thêm màu cuối.'
        : _termProblem();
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
        trailing: widget.canSave
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _busy ? null : _save,
                child: Text(context.l10n.commonSave),
              )
            : null,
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
            PlanCard(plan: _build(), onTap: () {}),
            const SizedBox(height: AppSpacing.lg),
            if (widget.canDesign) _aiSection(),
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
              _pick(
                'Nền thẻ',
                _backgrounds,
                _style.background,
                (v) => _style = _styleWith(background: v),
              ),
              if (_template == 'promo' || _style.filled)
                _color(
                  _style.filled
                      ? 'Màu nền (trống là màu chính)'
                      : 'Màu nền đầu thẻ (trống là màu chính)',
                  _base,
                ),
              if (_style.background == 'gradient') ...[
                _color('Màu cuối', _baseEnd),
                _pick(
                  'Hướng chuyển màu',
                  _directions,
                  _style.direction,
                  (v) => _style = _styleWith(direction: v),
                ),
              ],
              if (_template == 'promo' || _style.filled)
                _color(
                  'Màu chữ (trống hoặc khó đọc thì app tự chọn)',
                  _textColor,
                ),
              _pick(
                'Hoạ tiết',
                _patterns,
                _style.pattern,
                (v) => _style = _styleWith(pattern: v),
              ),
              _icons(),
              _pick(
                'Cỡ tên gói',
                _nameSizes,
                _style.nameSize,
                (v) => _style = _styleWith(nameSize: v),
              ),
              _pick(
                'Căn chữ',
                _aligns,
                _style.align,
                (v) => _style = _styleWith(align: v),
              ),
              _pick(
                'Bo góc',
                _corners,
                _style.corner,
                (v) => _style = _styleWith(corner: v),
              ),
              _pick(
                'Viền',
                _borders,
                _style.border,
                (v) => _style = _styleWith(border: v),
              ),
              _field('Nhãn, ví dụ Phổ biến nhất', _labelText, max: 24),
              _field('Dòng ưu đãi', _promo, max: 70),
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
              _section('Thời hạn và giá', [
                _label(
                  _terms.isEmpty
                      ? 'Chưa có thời hạn nào, khách chưa mua được gói này.'
                      : 'Số ngày và giá (đồng)',
                ),
                for (final term in _terms) _termRow(term),
                if (_terms.length < _maxTerms)
                  CupertinoButton(
                    onPressed: () => setState(() => _terms.add(_Term())),
                    child: const Text('Thêm thời hạn'),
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
            if (widget.plan != null && widget.canDelete && !_source.isDefault)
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

  Widget _pick(
    String label,
    Map<String, String> options,
    String selected,
    void Function(String value) pick,
  ) => _choices(label, [
    for (final MapEntry(:key, :value) in options.entries)
      (value, key == selected, () => pick(key)),
  ]);

  Widget _icons() {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Biểu tượng'),
        Wrap(
          children: [
            for (final name in ['none', ...planIcons.keys])
              Semantics(
                button: true,
                selected: name == _style.icon,
                label: name == 'none' ? 'Không có biểu tượng' : name,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _style = _styleWith(icon: name)),
                  child: SizedBox.square(
                    dimension: AppSizes.minTouch,
                    child: Icon(
                      planIcons[name] ?? CupertinoIcons.nosign,
                      size: name == _style.icon ? 28 : 22,
                      color: name == _style.icon
                          ? palette.accent
                          : palette.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _aiSection() {
    final palette = context.palette;
    return _section('Thiết kế bằng AI', [
      _field(
        'Mô tả thẻ bạn muốn, để trống thì AI tự chọn',
        _prompt,
        max: 500,
        lines: 4,
      ),
      const SizedBox(height: AppSpacing.md),
      NeuPressable(
        height: AppSizes.buttonHeight,
        radius: AppRadius.pill,
        onPressed: _designing || _busy ? null : _design,
        child: _designing
            ? const CupertinoActivityIndicator(radius: 9)
            : Text(
                _looks.isEmpty ? 'Gợi ý 3 mẫu' : 'Gợi ý mẫu khác',
                style: AppTextStyles.headline.copyWith(
                  color: palette.accent,
                  fontSize: 15,
                ),
              ),
      ),
      if (_designError case final error?) ...[
        const SizedBox(height: AppSpacing.sm),
        Text(error, style: AppTextStyles.label.copyWith(color: palette.danger)),
      ],
      if (_beforeAi case final before?)
        _choices('Bấm để xem trên thẻ', [
          for (final look in _looks)
            (
              look.title,
              look == _picked,
              () {
                _picked = look;
                _apply(look.design);
              },
            ),
          (
            'Bản của tôi',
            _picked == null,
            () {
              _picked = null;
              _apply(before);
            },
          ),
        ]),
      const SizedBox(height: AppSpacing.sm),
      Text(
        'AI đổi màu, kiểu thẻ và lời giới thiệu, không đổi quyền lợi hay giá. '
        'Bấm Lưu thì khách mới thấy.',
        style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
      ),
    ]);
  }

  Widget _termRow(_Term term) {
    return Padding(
      key: ObjectKey(term),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: _box(
              term.days,
              number: true,
              max: 4,
              placeholder: 'Số ngày',
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: _box(term.price, number: true, max: 11, placeholder: 'Giá'),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(AppSizes.minTouch),
            onPressed: () {
              setState(() => _terms.remove(term));
              // Ô nhập còn dùng bộ điều khiển đến hết khung hình này.
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => term.dispose(),
              );
            },
            child: Icon(
              CupertinoIcons.minus_circle,
              color: context.palette.danger,
              semanticLabel: 'Bỏ thời hạn',
            ),
          ),
        ],
      ),
    );
  }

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
    String? placeholder,
  }) => NeuInset(
    depth: 3,
    child: CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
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
      onChanged: _changed,
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    bool number = false,
    int? max,
    int lines = 1,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label(label),
      _box(controller, number: number, max: max, lines: lines),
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
