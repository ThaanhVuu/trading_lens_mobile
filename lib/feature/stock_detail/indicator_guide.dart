import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_bottom_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

const _onPrice = [
  (
    'SMA · Trung bình giá',
    'Giá đóng cửa trung bình của 14 nến gần nhất, giúp nhìn xu hướng bớt nhiễu. '
        'Giá nằm trên đường thường là đang tăng, nằm dưới là đang giảm.',
  ),
  (
    'EMA · Trung bình ưu tiên giá mới',
    'Giống SMA nhưng coi trọng các phiên gần đây hơn, nên đổi hướng nhanh hơn.',
  ),
  (
    'BOLLINGER · Dải dao động',
    'Ba đường: đường giữa là giá trung bình, hai đường ngoài là vùng giá thường '
        'dao động. Dải rộng là giá biến động mạnh. Giá chạm mép trên là đang cao '
        'so với gần đây, chạm mép dưới là đang thấp.',
  ),
  (
    'VWAP · Giá mua bán trung bình',
    'Giá trung bình của 14 nến, phiên nào nhiều cổ phiếu được mua bán thì tính '
        'nặng hơn. Giá trên đường nghĩa là đang đắt hơn mức đa số đã mua.',
  ),
];

const _below = [
  (
    'RSI · Mua quá nhiều hay bán quá nhiều',
    'Chạy từ 0 đến 100. Trên 70: đã tăng nóng, dễ điều chỉnh. Dưới 30: đã giảm '
        'sâu, có thể hồi.',
  ),
  (
    'MACD · Đà xu hướng',
    'Chênh lệch giữa trung bình giá ngắn hạn và dài hạn. Lớn hơn 0 và đang đi '
        'lên là đà tăng mạnh dần; nhỏ hơn 0 và đi xuống là đà giảm.',
  ),
  (
    'STOCHASTIC · Vị trí giá trong khoảng gần đây',
    'Chạy từ 0 đến 100, cho biết giá đóng cửa nằm gần đỉnh hay gần đáy của 14 '
        'nến. Trên 80 là sát đỉnh, dưới 20 là sát đáy.',
  ),
  (
    'ATR · Biên độ dao động',
    'Mỗi nến giá thường chạy bao nhiêu đồng. Càng cao thì rủi ro càng lớn. Chỉ '
        'báo này không cho biết tăng hay giảm.',
  ),
  (
    'MOMENTUM · Đà giá',
    'Giá hiện tại hơn hay kém giá 14 nến trước bao nhiêu. Lớn hơn 0 là đang '
        'tăng so với lúc đó.',
  ),
];

/// Giải thích chỉ báo bằng lời thường, cho người không chuyên.
Future<void> showIndicatorGuide(
  BuildContext context,
) => showNeuBottomSheet<void>(
  context: context,
  title: 'Ý nghĩa các chỉ báo',
  builder: (ctx) {
    final palette = ctx.palette;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        text,
        style: AppTextStyles.label.copyWith(color: palette.accent),
      ),
    );
    Widget item((String, String) entry) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.$1,
            style: AppTextStyles.body.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            entry.$2,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading('Vẽ đè lên biểu đồ giá (bật nhiều cái được)'),
        for (final e in _onPrice) item(e),
        heading('Vẽ ở khung phía dưới (mỗi lúc một cái)'),
        for (final e in _below) item(e),
        Text(
          'Nến là một khoảng thời gian đang chọn: 1D là một ngày, 1W là một '
          'tuần. Không chỉ báo nào đoán chắc được giá.',
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  },
);
