import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Nhóm số liệu trong một ngày công bố. Xét theo thứ tự khai báo: "Chỉ số giá
/// xuất khẩu" là giá cả, không phải xuất nhập khẩu.
enum CalendarTopic {
  growth(CupertinoIcons.chart_bar, [
    'tổng sản phẩm trong nước',
    'tích lũy tài sản',
    'tiêu dùng cuối cùng',
    'trong gdp',
    'tình hình kinh tế',
  ]),
  prices(CupertinoIcons.tag, [
    'chỉ số giá',
    'lạm phát',
    'về tình hình giá',
    'tỷ giá',
  ]),
  investment(CupertinoIcons.building_2_fill, [
    'vốn đầu tư',
    'đầu tư nước ngoài',
    'ngân sách',
  ]),
  jobs(CupertinoIcons.person_2, [
    'lao động',
    'thất nghiệp',
    'việc làm',
    'thu nhập',
    'dân số',
    'tỷ suất',
    'giới tính khi sinh',
  ]),
  trade(CupertinoIcons.arrow_right_arrow_left, [
    'xuất khẩu',
    'cán cân thương mại',
  ]),
  consumption(CupertinoIcons.cart, [
    'bán lẻ',
    'doanh thu',
    'hành khách',
    'vận chuyển',
    'người nước ngoài đến',
    'thuê bao',
    'thông qua cảng',
  ]),
  production(CupertinoIcons.hammer, [
    'công nghiệp',
    'sản xuất',
    'sản lượng',
    'gia súc',
    'rừng',
    'cây hàng năm',
    'sàn xây dựng',
  ]),
  other(CupertinoIcons.doc_text, []);

  const CalendarTopic(this.icon, this._keywords);

  final IconData icon;
  final List<String> _keywords;

  static CalendarTopic of(String item) {
    final text = item.toLowerCase();
    return values.firstWhere(
      (t) => t._keywords.any(text.contains),
      orElse: () => other,
    );
  }

  /// Các nhóm có số liệu, theo thứ tự khai báo.
  static Map<CalendarTopic, List<String>> group(List<String> items) => {
    for (final topic in values)
      if (items.where((i) => of(i) == topic).toList() case final found
          when found.isNotEmpty)
        topic: found,
  };

  String title(AppLocalizations l10n) => switch (this) {
    growth => l10n.calendarGrowth,
    prices => l10n.calendarPrices,
    investment => l10n.calendarInvestment,
    jobs => l10n.calendarJobs,
    trade => l10n.calendarTrade,
    consumption => l10n.calendarConsumption,
    production => l10n.calendarProduction,
    other => l10n.calendarOther,
  };

  String meaning(AppLocalizations l10n) => switch (this) {
    growth => l10n.calendarGrowthWhy,
    prices => l10n.calendarPricesWhy,
    investment => l10n.calendarInvestmentWhy,
    jobs => l10n.calendarJobsWhy,
    trade => l10n.calendarTradeWhy,
    consumption => l10n.calendarConsumptionWhy,
    production => l10n.calendarProductionWhy,
    other => l10n.calendarOtherWhy,
  };
}

extension CalendarEventTitle on CalendarEvent {
  /// Mười hai kỳ báo cáo trong năm trùng tên, nên gọi theo kỳ số liệu: đầu tháng
  /// này công bố số của tháng trước, đầu quý thì của cả quý trước.
  String shortTitle(AppLocalizations l10n) {
    final date = DateTime.tryParse(releaseDate ?? '');
    if (date == null || !title.contains('báo cáo tình hình kinh tế')) {
      return title;
    }
    final period = DateTime(date.year, date.month - 1);
    if (period.month == 12) return l10n.calendarYearData(period.year);
    if (period.month % 3 == 0) {
      const roman = ['I', 'II', 'III'];
      return l10n.calendarQuarterData(
        roman[period.month ~/ 3 - 1],
        period.year,
      );
    }
    return l10n.calendarMonthData(period.month, period.year);
  }
}
