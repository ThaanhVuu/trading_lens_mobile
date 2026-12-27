import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

enum PriceDirection { ceiling, up, ref, down, floor }

abstract final class MarketFormat {
  static final _intVi = NumberFormat('#,##0', 'vi_VN');
  static final _dec2Vi = NumberFormat('#,##0.00', 'vi_VN');
  static final _dec1Vi = NumberFormat('#,##0.0', 'vi_VN');
  static final _dateVi = DateFormat('dd/MM/yyyy');
  static final _dateTimeVi = DateFormat('dd/MM HH:mm');
  static final _shortDateVi = DateFormat('dd/MM');
  static final _timeVi = DateFormat('HH:mm');

  static final _legalPrefix = RegExp(
    r'^(cổ phiếu\s+)?(công ty (cổ phần|cp|tnhh( mtv| một thành viên)?)|ctcp)\s+',
    caseSensitive: false,
    unicode: true,
  );
  static final _legalSuffix = RegExp(
    r'\s*[-–]\s*(công ty cổ phần|ctcp)$',
    caseSensitive: false,
    unicode: true,
  );
  static final _bank = RegExp(
    r'^ngân hàng (thương mại cổ phần|tmcp)\s+',
    caseSensitive: false,
    unicode: true,
  );

  /// Bỏ phần pháp lý mà công ty nào cũng có, để tên riêng không bị cắt mất.
  static String companyName(String name) {
    final short = name
        .trim()
        .replaceFirst(_legalPrefix, '')
        .replaceFirst(_legalSuffix, '')
        .replaceFirst(_bank, 'Ngân hàng ');
    return short.isEmpty ? name : short[0].toUpperCase() + short.substring(1);
  }

  /// Theo ngôn ngữ đang chọn; chỉ đổi đơn vị chữ, cách viết số giữ nguyên.
  static bool english = false;

  static String decimal(num? value, [int digits = 2]) {
    if (value == null || !value.isFinite) return '—';
    final format = NumberFormat.decimalPatternDigits(
      locale: 'vi_VN',
      decimalDigits: digits,
    );
    return format.format(value).replaceFirst('-', '−');
  }

  /// `yyyy-MM-dd` của máy chủ thành `dd/MM/yyyy`.
  static String isoDate(String? value) {
    if (value == null) return '—';
    final parsed = DateTime.tryParse(value);
    return parsed == null ? value : _dateVi.format(parsed);
  }

  static String price(num? value, {bool withUnit = false}) {
    if (value == null || !value.isFinite) return '—';
    final formatted = _intVi.format(value.round());
    return withUnit ? '$formatted đ' : formatted;
  }

  static String usdt(num? value) {
    if (value == null || !value.isFinite) return '—';
    return '${_dec2Vi.format(value)} USDT';
  }

  /// Trục giá tiền số: không chia nghìn như cổ phiếu.
  static String usdtAxis(num? value) {
    if (value == null || !value.isFinite) return '—';
    return value.abs() >= 1000 ? _intVi.format(value) : _dec2Vi.format(value);
  }

  static String indexValue(num? value) {
    if (value == null || !value.isFinite) return '—';
    return _dec2Vi.format(value);
  }

  static String chartAxisPrice(num? value) {
    if (value == null || !value.isFinite) return '—';
    return _dec1Vi.format(value / 1000.0);
  }

  static String signedInt(num? value) {
    if (value == null || !value.isFinite) return '0';
    final rounded = value.round();
    if (rounded > 0) return '+${_intVi.format(rounded)}';
    if (rounded < 0) return '−${_intVi.format(rounded.abs())}';
    return '0';
  }

  static String signedPct(num? value, {bool withArrow = false}) {
    if (value == null || !value.isFinite) return '0,00 %';
    final abs = _dec2Vi.format(value.abs());
    if (value > 0.0001) {
      return withArrow ? '▲ +$abs %' : '+$abs %';
    }
    if (value < -0.0001) {
      return withArrow ? '▼ −$abs %' : '−$abs %';
    }
    return '0,00 %';
  }

  static String compactVolume(num? value) {
    if (value == null || !value.isFinite) return '—';
    final abs = value.abs();
    final sign = value < 0 ? '−' : '';
    if (abs >= 1e9) return '$sign${_dec1Vi.format(abs / 1e9)}B';
    if (abs >= 1e6) return '$sign${_dec1Vi.format(abs / 1e6)}M';
    if (abs >= 1e3) return '$sign${_dec1Vi.format(abs / 1e3)}K';
    return '$sign${_intVi.format(abs.round())}';
  }

  static String compactVnd(num? value) {
    if (value == null || !value.isFinite) return '—';
    final abs = value.abs();
    final sign = value < 0 ? '−' : '';
    final (amount, unit) = abs >= 1e12
        ? (_dec1Vi.format(abs / 1e12), english ? 'tn' : 'nghìn tỷ')
        : abs >= 1e9
        ? (_intVi.format((abs / 1e9).round()), english ? 'bn' : 'tỷ')
        : abs >= 1e6
        ? (_dec1Vi.format(abs / 1e6), english ? 'm' : 'triệu')
        : (null, null);
    if (amount != null) return '$sign$amount $unit';
    return '$sign${_intVi.format(abs.round())}';
  }

  static String date(DateTime? d) =>
      d == null ? '—' : _dateVi.format(d.toLocal());

  static String shortDate(DateTime? d) =>
      d == null ? '—' : _shortDateVi.format(d.toLocal());

  static String dateTime(DateTime? dt) =>
      dt == null ? '—' : _dateTimeVi.format(dt.toLocal());

  static String time(DateTime? dt) =>
      dt == null ? '—' : _timeVi.format(dt.toLocal());

  static PriceDirection resolveDirection({
    double? close,
    double? reference,
    double? ceiling,
    double? floor,
    double? changePct,
  }) {
    if (close != null &&
        ceiling != null &&
        ceiling > 0 &&
        close >= ceiling - 0.01) {
      return PriceDirection.ceiling;
    }
    if (close != null && floor != null && floor > 0 && close <= floor + 0.01) {
      return PriceDirection.floor;
    }
    if (changePct != null) {
      if (changePct > 0.0001) return PriceDirection.up;
      if (changePct < -0.0001) return PriceDirection.down;
      return PriceDirection.ref;
    }
    if (close != null && reference != null) {
      if (close > reference + 0.0001) return PriceDirection.up;
      if (close < reference - 0.0001) return PriceDirection.down;
    }
    return PriceDirection.ref;
  }

  static Color colorFor(MarketColors market, PriceDirection dir) =>
      switch (dir) {
        PriceDirection.ceiling => market.ceiling,
        PriceDirection.up => market.up,
        PriceDirection.ref => market.reference,
        PriceDirection.down => market.down,
        PriceDirection.floor => market.floor,
      };
}
