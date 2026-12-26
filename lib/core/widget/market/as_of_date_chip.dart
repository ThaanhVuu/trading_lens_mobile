import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/util/market_format.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Ngày dạng `yyyy-MM-dd` mà máy chủ nhận.
String? apiDate(DateTime? date) => date == null
    ? null
    : '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
          '${'${date.day}'.padLeft(2, '0')}';

/// Ngày đầu tiên kho có dữ liệu.
final DateTime firstDataDate = DateTime(2016, 1, 4);

/// Nút chọn ngày xem lại. [date] null là số liệu mới nhất.
class AsOfDateChip extends StatelessWidget {
  const AsOfDateChip({
    super.key,
    required this.date,
    required this.onChanged,
    this.emptyLabel,
  });

  final DateTime? date;
  final ValueChanged<DateTime?> onChanged;

  /// Chữ khi chưa chọn ngày; bỏ trống là "Mới nhất".
  final String? emptyLabel;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var picked = date ?? today;
    // Bọc trong record để phân biệt "Mới nhất" với đóng sheet.
    final result = await showNeuBottomSheet<({DateTime? date})>(
      context: context,
      title: context.l10n.pickDate,
      builder: (sheet) {
        final palette = sheet.palette;
        Widget button(String label, DateTime? Function() value) => Expanded(
          child: NeuPressable(
            height: AppSizes.buttonHeight,
            radius: AppRadius.pill,
            onPressed: () => Navigator.of(sheet).pop((date: value())),
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: palette.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
        return Column(
          children: [
            SizedBox(
              height: 216,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                dateOrder: DatePickerDateOrder.dmy,
                initialDateTime: picked,
                minimumDate: firstDataDate,
                maximumDate: today,
                onDateTimeChanged: (value) => picked = value,
              ),
            ),
            Text(
              sheet.l10n.holidayHint,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                button(sheet.l10n.dateLatest, () => null),
                const SizedBox(width: AppSpacing.sm),
                // Chọn hôm nay cũng là xem mới nhất, để giá vẫn chạy.
                button(
                  sheet.l10n.dateView,
                  () => picked.isBefore(today) ? picked : null,
                ),
              ],
            ),
          ],
        );
      },
    );
    if (result != null && result.date != date) onChanged(result.date);
  }

  @override
  Widget build(BuildContext context) => NeuChip(
    label: date == null
        ? '${emptyLabel ?? context.l10n.dateLatest} ▾'
        : '${MarketFormat.isoDate(apiDate(date))} ▾',
    selected: date != null,
    onTap: () => _pick(context),
  );
}
