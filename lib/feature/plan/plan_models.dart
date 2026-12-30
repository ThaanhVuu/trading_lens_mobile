import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Tính năng bật tắt theo gói; tên trùng với máy chủ.
enum PlanFeature {
  ranking,
  forecast,
  backtest;

  String get code => name.toUpperCase();

  static PlanFeature? parse(Object? code) {
    for (final f in values) {
      if (f.code == code) return f;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
    ranking => l10n.planFeatureRanking,
    forecast => l10n.planFeatureForecast,
    backtest => l10n.planFeatureBacktest,
  };
}

int? _int(Object? v) => (v as num?)?.toInt();
DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// Trống là không giới hạn; riêng [alertRepeatHours] trống là chỉ báo một lần.
class PlanLimits {
  const PlanLimits({
    this.historyYears,
    this.indicators,
    this.watchlistSymbols,
    this.alerts,
    this.alertRepeatHours,
    this.assistantPerDay,
  });

  final int? historyYears;
  final int? indicators;
  final int? watchlistSymbols;
  final int? alerts;
  final int? alertRepeatHours;
  final int? assistantPerDay;

  factory PlanLimits.fromJson(Map<String, dynamic> json) => PlanLimits(
    historyYears: _int(json['historyYears']),
    indicators: _int(json['indicators']),
    watchlistSymbols: _int(json['watchlistSymbols']),
    alerts: _int(json['alerts']),
    alertRepeatHours: _int(json['alertRepeatHours']),
    assistantPerDay: _int(json['assistantPerDay']),
  );

  Map<String, dynamic> toJson() => {
    'historyYears': historyYears,
    'indicators': indicators,
    'watchlistSymbols': watchlistSymbols,
    'alerts': alerts,
    'alertRepeatHours': alertRepeatHours,
    'assistantPerDay': assistantPerDay,
  };

  /// Từng hạn mức viết thành (tên, giá trị), theo thứ tự hiện trên thẻ gói.
  List<(String, String)> rows(AppLocalizations l10n) {
    String count(int? v) => v == null ? l10n.planUnlimited : '$v';
    return [
      (
        l10n.planLimitHistory,
        historyYears == null
            ? l10n.planHistoryAll
            : l10n.planYears(historyYears!),
      ),
      (l10n.planLimitIndicators, count(indicators)),
      (l10n.planLimitWatchlist, count(watchlistSymbols)),
      (l10n.planLimitAlerts, count(alerts)),
      (
        l10n.planLimitRepeat,
        alertRepeatHours == null
            ? l10n.alertRepeatOnce
            : l10n.alertRepeatHours(alertRepeatHours!),
      ),
      (l10n.planLimitAssistant, count(assistantPerDay)),
    ];
  }
}

class PlanBenefit {
  const PlanBenefit(this.text, this.kind);

  final String text;

  /// check, cross, dot hoặc none.
  final String kind;
}

class PlanDesign {
  const PlanDesign({
    this.template = 'minimal',
    this.accent = '#3b82f6',
    this.base,
    this.intro = '',
    this.promo,
    this.items = const [],
  });

  final String template;
  final String accent;
  final String? base;
  final String intro;
  final String? promo;
  final List<PlanBenefit> items;

  static final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  static bool isHex(String value) => _hex.hasMatch(value);

  /// Null khi không phải `#rrggbb`.
  static Color? color(String? hex) => hex == null || !isHex(hex)
      ? null
      : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

  /// Chữ đen hay trắng thì đọc rõ hơn trên nền này.
  static Color textOn(Color background) => background.computeLuminance() > 0.179
      ? const Color(0xFF111111)
      : const Color(0xFFFFFFFF);

  factory PlanDesign.fromJson(Map<String, dynamic> json) => PlanDesign(
    template: json['template']?.toString() ?? 'minimal',
    accent: json['accent']?.toString() ?? '#3b82f6',
    base: json['base']?.toString(),
    intro: json['intro']?.toString() ?? '',
    promo: json['promo']?.toString(),
    items: [
      for (final item in json['items'] as List? ?? const [])
        if (item is Map)
          PlanBenefit(
            item['text']?.toString() ?? '',
            item['kind']?.toString() ?? 'check',
          ),
    ],
  );

  Map<String, dynamic> toJson() => {
    'template': template,
    'accent': accent,
    'base': base,
    'intro': intro,
    'promo': promo,
    'items': [
      for (final item in items) {'text': item.text, 'kind': item.kind},
    ],
  };
}

class PlanVariant {
  const PlanVariant(this.durationDays, this.price, {this.active = true});

  final int durationDays;
  final int price;
  final bool active;

  int get months => switch (durationDays) {
    365 => 12,
    _ => durationDays ~/ 30,
  };

  static String label(AppLocalizations l10n, int days) => switch (days) {
    30 || 90 || 180 => l10n.planMonths(days ~/ 30),
    365 => l10n.planYears(1),
    _ => l10n.planDays(days),
  };
}

class Plan {
  const Plan({
    this.id = '',
    this.name = '',
    this.rank = 1,
    this.isDefault = false,
    this.active = true,
    this.design = const PlanDesign(),
    this.features = const {},
    this.limits = const PlanLimits(),
    this.trialDays,
    this.variants = const [],
    this.version,
  });

  final String id;
  final String name;
  final int rank;
  final bool isDefault;
  final bool active;
  final PlanDesign design;
  final Set<PlanFeature> features;
  final PlanLimits limits;
  final int? trialDays;
  final List<PlanVariant> variants;
  final int? version;

  PlanVariant? variant(int days) {
    for (final v in variants) {
      if (v.durationDays == days && v.active) return v;
    }
    return null;
  }

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    rank: _int(json['rank']) ?? 0,
    isDefault: json['isDefault'] == true,
    active: json['active'] != false,
    design: PlanDesign.fromJson(
      Map<String, dynamic>.from(json['design'] as Map? ?? const {}),
    ),
    features: {
      for (final f in json['features'] as List? ?? const [])
        ?PlanFeature.parse(f),
    },
    limits: PlanLimits.fromJson(
      Map<String, dynamic>.from(json['limits'] as Map? ?? const {}),
    ),
    trialDays: _int(json['trialDays']),
    variants: [
      for (final v in json['variants'] as List? ?? const [])
        if (v is Map)
          PlanVariant(
            _int(v['durationDays']) ?? 0,
            _int(v['price']) ?? 0,
            active: v['active'] != false,
          ),
    ],
    version: _int(json['version']),
  );

  /// Đúng những gì máy chủ nhận khi tạo hoặc sửa.
  Map<String, dynamic> toJson() => {
    'name': name,
    'rank': rank,
    'active': active,
    'design': design.toJson(),
    'features': [for (final f in features) f.code],
    'limits': limits.toJson(),
    'trialDays': trialDays,
    'variants': [
      for (final v in variants)
        {'durationDays': v.durationDays, 'price': v.price, 'active': v.active},
    ],
    'version': version,
  };
}

class PlanSubscription {
  const PlanSubscription({
    required this.id,
    required this.username,
    required this.planName,
    required this.durationDays,
    required this.price,
    required this.kind,
    required this.status,
    this.paid = 0,
    this.reportedAt,
    this.requestedAt,
    this.startsAt,
    this.endsAt,
  });

  final String id;
  final String username;
  final String planName;
  final int durationDays;
  final int price;

  /// PURCHASE, TRIAL hoặc GRANT.
  final String kind;
  final String status;

  /// Tiền đã nhận qua chuyển khoản.
  final int paid;

  /// Lúc khách báo đã chuyển tiền.
  final DateTime? reportedAt;
  final DateTime? requestedAt;
  final DateTime? startsAt;
  final DateTime? endsAt;

  factory PlanSubscription.fromJson(Map<String, dynamic> json) =>
      PlanSubscription(
        id: json['id']?.toString() ?? '',
        username: json['username']?.toString() ?? '',
        planName: json['planName']?.toString() ?? '',
        durationDays: _int(json['durationDays']) ?? 0,
        price: _int(json['price']) ?? 0,
        kind: json['kind']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        paid: _int(json['paid']) ?? 0,
        reportedAt: _date(json['reportedAt']),
        requestedAt: _date(json['requestedAt']),
        startsAt: _date(json['startsAt']),
        endsAt: _date(json['endsAt']),
      );
}

/// Thông tin chuyển khoản của một đơn; [amount] là số còn phải trả.
class PlanTransfer {
  const PlanTransfer({
    required this.bankCode,
    required this.accountNumber,
    required this.accountName,
    required this.amount,
    required this.content,
    required this.qrUrl,
  });

  final String bankCode;
  final String accountNumber;
  final String accountName;
  final int amount;
  final String content;
  final String qrUrl;

  factory PlanTransfer.fromJson(Map<String, dynamic> json) => PlanTransfer(
    bankCode: json['bankCode']?.toString() ?? '',
    accountNumber: json['accountNumber']?.toString() ?? '',
    accountName: json['accountName']?.toString() ?? '',
    amount: _int(json['amount']) ?? 0,
    content: json['content']?.toString() ?? '',
    qrUrl: json['qrUrl']?.toString() ?? '',
  );
}

/// Tiền đã về nhưng quản trị viên phải tự xử lý.
class PlanPayment {
  const PlanPayment({
    required this.transactionId,
    required this.amount,
    required this.surplus,
    this.content = '',
    this.reference = '',
    this.receivedAt,
    this.username,
    this.planName,
    this.orderStatus,
  });

  final int transactionId;
  final int amount;

  /// Phần chưa dùng cho đơn nào.
  final int surplus;
  final String content;
  final String reference;
  final DateTime? receivedAt;
  final String? username;
  final String? planName;

  /// Null khi không khớp đơn nào.
  final String? orderStatus;

  /// Đã dùng một phần cho đơn cũ thì chỉ hoàn được, không gán sang đơn khác.
  bool get assignable => surplus == amount;

  factory PlanPayment.fromJson(Map<String, dynamic> json) => PlanPayment(
    transactionId: _int(json['transactionId']) ?? 0,
    amount: _int(json['amount']) ?? 0,
    surplus: _int(json['surplus']) ?? 0,
    content: json['content']?.toString() ?? '',
    reference: json['reference']?.toString() ?? '',
    receivedAt: _date(json['receivedAt']),
    username: json['username']?.toString(),
    planName: json['planName']?.toString(),
    orderStatus: json['orderStatus']?.toString(),
  );
}

class PlanOrder {
  const PlanOrder({required this.subscription, this.transfer});

  final PlanSubscription subscription;

  /// Null khi đơn đã đóng hoặc chỉ quản trị viên duyệt được.
  final PlanTransfer? transfer;

  factory PlanOrder.fromJson(Map<String, dynamic> json) => PlanOrder(
    subscription: PlanSubscription.fromJson(
      Map<String, dynamic>.from(json['subscription'] as Map? ?? const {}),
    ),
    transfer: json['transfer'] is Map
        ? PlanTransfer.fromJson(
            Map<String, dynamic>.from(json['transfer'] as Map),
          )
        : null,
  );
}

class MyPlan {
  const MyPlan({
    required this.plan,
    this.unlimited = false,
    this.endsAt,
    this.trial = false,
    this.pending,
    this.trialAvailable = false,
  });

  final Plan plan;

  /// Người quản trị, không bị gói giới hạn.
  final bool unlimited;
  final DateTime? endsAt;
  final bool trial;
  final PlanSubscription? pending;
  final bool trialAvailable;

  factory MyPlan.fromJson(Map<String, dynamic> json) => MyPlan(
    plan: Plan.fromJson(
      Map<String, dynamic>.from(json['plan'] as Map? ?? const {}),
    ),
    unlimited: json['unlimited'] == true,
    endsAt: _date(json['endsAt']),
    trial: json['trial'] == true,
    pending: json['pending'] is Map
        ? PlanSubscription.fromJson(
            Map<String, dynamic>.from(json['pending'] as Map),
          )
        : null,
    trialAvailable: json['trialAvailable'] == true,
  );
}

class PlanUsage {
  const PlanUsage(this.watchlistSymbols, this.alerts, this.assistantToday);

  final int watchlistSymbols;
  final int alerts;
  final int assistantToday;

  factory PlanUsage.fromJson(Map<String, dynamic> json) => PlanUsage(
    _int(json['watchlistSymbols']) ?? 0,
    _int(json['alerts']) ?? 0,
    _int(json['assistantToday']) ?? 0,
  );
}

String planPrice(num amount) => '${MarketFormat.price(amount)}đ';
