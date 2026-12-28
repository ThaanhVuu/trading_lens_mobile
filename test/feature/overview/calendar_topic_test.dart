import 'package:byte_trading_mobile/feature/overview/calendar_topic.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations_vi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('items go to the group a reader would expect', () {
    const expected = {
      'Tổng sản phẩm trong nước (GDP) quý IV và năm 2026': CalendarTopic.growth,
      'Chỉ số giá tiêu dùng (CPI), chỉ số giá vàng': CalendarTopic.prices,
      'Chỉ số giá xuất khẩu, nhập khẩu quý IV': CalendarTopic.prices,
      'Mặt hàng xuất khẩu, nhập khẩu quý IV': CalendarTopic.trade,
      'Vốn đầu tư từ ngân sách Nhà nước tháng 11': CalendarTopic.investment,
      'Doanh thu bán lẻ hàng hóa quý IV': CalendarTopic.consumption,
      'Chỉ số sản xuất công nghiệp quý IV': CalendarTopic.production,
      'Tỷ lệ thất nghiệp quý IV': CalendarTopic.jobs,
      'Diện tích và cơ cấu đất': CalendarTopic.other,
    };
    expected.forEach((item, topic) => expect(CalendarTopic.of(item), topic));

    final groups = CalendarTopic.group(expected.keys.toList());
    expect(groups.values.expand((i) => i), hasLength(expected.length));
    expect(groups.keys.first, CalendarTopic.growth);
  });

  test('releases are named after the period they cover', () {
    String title(String date) => CalendarEvent(
      releaseDate: date,
      title: 'Công bố báo cáo tình hình kinh tế - xã hội Việt Nam',
      source: '',
    ).shortTitle(AppLocalizationsVi());

    expect(title('2027-01-03'), 'Số liệu kinh tế quý IV và cả năm 2026');
    expect(title('2027-02-03'), 'Số liệu kinh tế tháng 1/2027');
    expect(title('2027-10-03'), 'Số liệu kinh tế quý III/2027');
    expect(
      const CalendarEvent(
        releaseDate: '2027-02-03',
        title: 'Họp FED',
        source: '',
      ).shortTitle(AppLocalizationsVi()),
      'Họp FED',
    );
  });
}
