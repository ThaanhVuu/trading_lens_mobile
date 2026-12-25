// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get or => 'hoặc';

  @override
  String get errorEmailInvalid => 'Email không hợp lệ';

  @override
  String get loginErrorTitle => 'Đăng nhập thất bại';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonDelete => 'Xóa';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonCreate => 'Tạo mới';

  @override
  String get commonEdit => 'Sửa';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonAll => 'Tất cả';

  @override
  String get commonLoading => 'Đang tải...';

  @override
  String get empty => 'Trường này là bắt buộc';

  @override
  String get disclaimerReferenceOnly =>
      'Chỉ mang tính tham khảo, không phải lời khuyên đầu tư.';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp tục';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

  @override
  String get onboardingSavingsTitle => 'Bắt đầu từ bước nhỏ';

  @override
  String get onboardingSavingsDescription =>
      'Mỗi khoản tiết kiệm hôm nay là nền tảng cho mục tiêu lớn của bạn.';

  @override
  String get onboardingGrowthTitle => 'Để tài sản sinh lời';

  @override
  String get onboardingGrowthDescription =>
      'Kiên nhẫn và kỷ luật giúp vốn phát triển bền vững.';

  @override
  String get onboardingInsightsTitle => 'Hiểu rõ thị trường';

  @override
  String get onboardingInsightsDescription =>
      'Biểu đồ và dữ liệu minh bạch giúp bạn ra quyết định sáng suốt.';

  @override
  String get onboardingMobileTitle => 'Mọi thứ trong tầm tay';

  @override
  String get onboardingMobileDescription =>
      'Theo dõi danh mục và biến động giá mọi lúc, mọi nơi.';

  @override
  String get onboardingRewardsTitle => 'Quản lý gọn gàng';

  @override
  String get onboardingRewardsDescription =>
      'Mọi thông tin và cảnh báo thị trường trong một ứng dụng an toàn.';

  @override
  String get loginTitle => 'Chào mừng trở lại';

  @override
  String get loginHint => 'Đăng nhập bằng tên đăng nhập hoặc email';

  @override
  String get loginUsernameTextFieldPlaceHolder => 'Tên đăng nhập hoặc email';

  @override
  String get loginPasswordTextFieldPlaceHolder => 'Nhập mật khẩu';

  @override
  String get loginTextButton => 'Đăng nhập';

  @override
  String get loginInvalidCredentials => 'Sai tài khoản hoặc mật khẩu';

  @override
  String get authForgetPassword => 'Quên mật khẩu?';

  @override
  String get authRegister => 'Đăng ký';

  @override
  String get authRegisterTitle => 'Tạo tài khoản';

  @override
  String get authRegisterHint => 'Nhập thông tin để nhận mã OTP xác thực';

  @override
  String get authUsernamePlaceholder => 'Tên đăng nhập';

  @override
  String get authEmailPlaceholder => 'Địa chỉ email';

  @override
  String get authOtpTitle => 'Xác thực OTP';

  @override
  String get authOtpPlaceholder => 'Mã OTP 6 chữ số';

  @override
  String get authResendOtp => 'Gửi lại mã';

  @override
  String authResendOtpIn(int seconds) {
    return 'Gửi lại mã sau ${seconds}s';
  }

  @override
  String get authOtpResent => 'Đã gửi mã mới.';

  @override
  String get newsOpenOriginal => 'Xem trang gốc';

  @override
  String get symbolSearchEmpty => 'Không tìm thấy mã phù hợp.';

  @override
  String calendarDaysLeft(int days) {
    return 'còn $days ngày';
  }

  @override
  String get calendarToday => 'hôm nay';

  @override
  String get calendarReleased => 'đã công bố';

  @override
  String calendarItemCount(int count) {
    return '$count số liệu được công bố trong ngày';
  }

  @override
  String get calendarNoItems =>
      'Chưa tách được danh sách số liệu cho ngày này.';

  @override
  String get calendarOpenSource => 'Mở văn bản gốc (PDF)';

  @override
  String get adminSystemTitle => 'Máy chủ';

  @override
  String get adminSystemDisk => 'Ổ đĩa';

  @override
  String adminSystemUptime(int days, int hours) {
    return 'Chạy liên tục $days ngày $hours giờ';
  }

  @override
  String get newsEmpty => 'Chưa có dữ liệu.';

  @override
  String get newsLoadMoreRetry => 'Không tải được, bấm để thử lại';

  @override
  String get authConfirmOtp => 'Xác nhận OTP';

  @override
  String get authSelectAccountTitle => 'Chọn tài khoản';

  @override
  String get authSelectAccountHint => 'Email này đang liên kết nhiều tài khoản';

  @override
  String get authDeviceOtpTitle => 'Xác thực thiết bị mới';

  @override
  String get authDeviceOtpHint =>
      'Nhập mã OTP gửi về email để tin cậy thiết bị này';

  @override
  String get devicesTitle => 'Thiết bị đăng nhập';

  @override
  String get devicesCurrent => 'Máy này';

  @override
  String get devicesUnknown => 'Thiết bị không rõ';

  @override
  String devicesLastSeen(String time) {
    return 'Hoạt động lúc $time';
  }

  @override
  String get devicesRevokeTitle => 'Đăng xuất thiết bị này?';

  @override
  String get devicesRevokeMessage =>
      'Lần đăng nhập sau trên thiết bị đó phải nhập mã OTP.';

  @override
  String get devicesCancel => 'Huỷ';

  @override
  String get devicesRetry => 'Thử lại';

  @override
  String get devicesLoadFailed => 'Không tải được danh sách thiết bị.';

  @override
  String get devicesRevokeFailed => 'Không đăng xuất được thiết bị.';

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authLogoutAll => 'Đăng xuất mọi thiết bị';

  @override
  String get authGuestPrompt =>
      'Đăng nhập để lưu danh sách theo dõi và cảnh báo giá.';

  @override
  String get tabHome => 'Tổng quan';

  @override
  String get tabMarket => 'Thị trường';

  @override
  String get tabWatchlist => 'Theo dõi';

  @override
  String get tabPortfolio => 'Danh mục';

  @override
  String get tabProfile => 'Cá nhân';

  @override
  String get tabAdminDashboard => 'Tổng quan';

  @override
  String get tabAdminSync => 'Đồng bộ Market';

  @override
  String get tabAdminIam => 'Phân quyền & User';

  @override
  String get adminDashboardTitle => 'Tổng quan Quản trị';

  @override
  String get adminDashboardSubtitle =>
      'Sức khỏe hệ thống, đồng bộ dữ liệu & phân quyền';

  @override
  String get adminDashboardSystemHealth => 'Trạng thái Hệ thống & Bảo mật';

  @override
  String get adminDashboardSyncHealth => 'Tiến trình Đồng bộ (13 Job)';

  @override
  String get adminDashboardIamHealth => 'Phân quyền & Người dùng';

  @override
  String get adminDashboardQuickActions => 'Thao tác nhanh';

  @override
  String get adminDashboardRecentRuns => 'Hoạt động Đồng bộ & Cảnh báo gần đây';

  @override
  String get adminDashboardRecentUsers => 'Người dùng cập nhật gần đây';

  @override
  String get profileTitle => 'Cá nhân';

  @override
  String get profileAppearance => 'Giao diện';

  @override
  String get profileLanguage => 'Ngôn ngữ';

  @override
  String get profileThemeDark => 'Tối';

  @override
  String get profileThemeLight => 'Sáng';

  @override
  String get profileThemeSystem => 'Hệ thống';

  @override
  String get profileAdminConsole => 'Admin Console';

  @override
  String get profileBackToInvestor => 'App NĐT';

  @override
  String get overviewTitle => 'Tổng quan';

  @override
  String get overviewBreadth => 'Độ rộng thị trường';

  @override
  String get overviewLiquidity => 'Thanh khoản';

  @override
  String get overviewForeignFlow => 'Khối ngoại';

  @override
  String get overviewIndustries => 'Hiệu suất nhóm ngành';

  @override
  String get overviewHeatmap => 'Bản đồ nhiệt';

  @override
  String get overviewNews => 'Tin tức kinh doanh';

  @override
  String get overviewCalendar => 'Lịch kinh tế';

  @override
  String get overviewTopGainers => 'Tăng mạnh nhất';

  @override
  String get overviewTopGainersShort => 'Tăng';

  @override
  String get overviewTopLosers => 'Giảm mạnh nhất';

  @override
  String get overviewTopLosersShort => 'Giảm';

  @override
  String get overviewMostActive => 'Tâm điểm thanh khoản';

  @override
  String get overviewMostActiveShort => 'Tâm điểm';

  @override
  String get marketTitle => 'Thị trường';

  @override
  String get marketTabBoard => 'Bảng giá';

  @override
  String get marketTabIndexes => 'Chỉ số & Ngành';

  @override
  String get marketTabScreener => 'Screener';

  @override
  String get marketTabCrypto => 'Tiền số';

  @override
  String get marketSearchHint => 'Tìm mã, tên công ty, chỉ số...';

  @override
  String get marketFilter => 'Bộ lọc';

  @override
  String get marketIndexes => 'Chỉ số thị trường';

  @override
  String get marketGroups => 'Ngành & chủ đề';

  @override
  String get stockDetailValuation => 'Định giá';

  @override
  String get stockDetailStatements => 'Tài chính';

  @override
  String get stockDetailEvents => 'Sự kiện';

  @override
  String get stockDetailSessions => 'Phiên';

  @override
  String get stockDetailBacktest => 'Backtest';

  @override
  String get stockDetailReplay => 'Bar Replay';

  @override
  String get stockDetailWatch => 'Theo dõi';

  @override
  String get stockDetailAlert => 'Cảnh báo';

  @override
  String get watchlistTitle => 'Theo dõi';

  @override
  String get watchlistCreate => 'Tạo danh sách';

  @override
  String get watchlistNameHint => 'Tên danh sách';

  @override
  String get watchlistAlerts => 'Cảnh báo giá';

  @override
  String get alertCreate => 'Tạo cảnh báo';

  @override
  String get alertEvaluate => 'Kiểm tra ngay';

  @override
  String get alertTelegram => 'Nhận qua Telegram';

  @override
  String get alertHistory => 'Lịch sử chạm ngưỡng';

  @override
  String get adminSyncTitle => 'Đồng bộ Market';

  @override
  String get adminSyncRunEod => 'Chạy cụm EOD';

  @override
  String get adminSyncRunMinutes => 'Chạy cụm Phút';

  @override
  String get adminSyncRunReference => 'Chạy dữ liệu gốc';

  @override
  String get adminSyncRunNews => 'Tải tin tức';

  @override
  String get adminSyncStop => 'Dừng khẩn';

  @override
  String get adminSyncHistory => 'Lịch sử chạy';

  @override
  String get adminIamTitle => 'Phân quyền & User';

  @override
  String get adminIamGroupsTab => 'Cây nhóm quyền';

  @override
  String get adminIamUsersTab => 'User nhánh dưới';

  @override
  String get adminIamYourGroup => 'Nhóm của bạn';

  @override
  String get adminIamAddChild => '+ Nhóm con';

  @override
  String apiError(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'auth_invalid_credentials':
          'Tên đăng nhập, email hoặc mật khẩu không đúng.',
      'auth_dpop_proof_required':
          'Không thể xác minh thiết bị. Vui lòng thử lại.',
      'common_required': 'Thiếu thông tin bắt buộc. Vui lòng kiểm tra lại.',
      'common_not_found': 'Không tìm thấy dữ liệu yêu cầu.',
      'common_forbidden': 'Bạn không có quyền thực hiện thao tác này.',
      'common_unauthorized':
          'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      'common_conflict': 'Xung đột dữ liệu. Vui lòng tải lại và thử lại.',
      'network': 'Không thể kết nối máy chủ. Kiểm tra mạng và thử lại.',
      'permission_code_invalid':
          'Mã quyền phải có dạng MODULE_RESOURCE_ACTION.',
      'permission_code_too_long': 'Mã quyền quá dài.',
      'permission_group_family_tree_invalid':
          'Nhóm cha phải đứng cuối danh sách nhóm tổ tiên.',
      'permission_group_not_a_subset':
          'Chỉ có thể cấp các quyền thuộc nhóm cha.',
      'permission_group_expired': 'Nhóm quyền đã hết hạn.',
      'permission_group_parent_null': 'Vui lòng chọn nhóm cha.',
      'permission_group_parent_locked': 'Nhóm cha đã bị khóa.',
      'user_email_empty': 'Vui lòng nhập email.',
      'user_email_invalid': 'Vui lòng nhập địa chỉ email hợp lệ.',
      'user_email_immutable':
          'Không thể đổi email khi hệ thống yêu cầu email duy nhất.',
      'user_email_existed': 'Email này đã được đăng ký.',
      'user_username_empty': 'Vui lòng nhập tên đăng nhập.',
      'user_username_invalid': 'Tên đăng nhập cần 3–50 chữ cái không dấu, chữ số, dấu chấm, gạch dưới hoặc gạch ngang.',
      'user_username_existed': 'Tên đăng nhập này đã được sử dụng.',
      'user_password_invalid': 'Mật khẩu cần 8–72 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt.',
      'auth_otp_format': 'Vui lòng nhập đủ 6 chữ số của mã OTP.',
      'auth_otp_invalid': 'Mã OTP không đúng. Vui lòng thử lại.',
      'auth_otp_expired':
          'Mã OTP đã hết hạn hoặc không còn hiệu lực. Vui lòng yêu cầu mã mới.',
      'auth_otp_attempts_exceeded':
          'Bạn đã nhập sai quá số lần cho phép. Vui lòng yêu cầu mã OTP mới.',
      'auth_selection_invalid':
          'Lựa chọn tài khoản không còn hiệu lực. Vui lòng đăng nhập lại.',
      'auth_session_invalid':
          'Phiên đăng nhập không còn hiệu lực. Vui lòng đăng nhập lại.',
      'common_too_many_requests':
          'Bạn gửi yêu cầu quá nhanh. Vui lòng đợi rồi thử lại.',
      'common_validation_failed': 'Vui lòng kiểm tra lại thông tin đã nhập.',
      'common_conflict_detail': 'Thông tin này đã được sử dụng.',
      'common_bad_request': 'Vui lòng kiểm tra lại thông tin đã nhập.',
      'common_internal_error': 'Máy chủ gặp lỗi. Vui lòng thử lại sau.',
      'common_service_unavailable': 'Dịch vụ tạm thời không khả dụng.',
      'common_stale_data': 'Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.',
      'other': 'Có lỗi xảy ra. Vui lòng thử lại.',
    });
    return '$_temp0';
  }

  @override
  String get rankingTitle => 'Xếp hạng cổ phiếu';

  @override
  String get rankingEntrySubtitle => 'Mã được mô hình đánh giá cao nhất';

  @override
  String get rankingPicksTab => 'Đứng đầu';

  @override
  String get rankingJournalTab => 'Nhật ký';

  @override
  String get rankingWatchlistTab => 'Đang theo dõi';

  @override
  String get rankingPrimary => 'Model chính';

  @override
  String get rankingBacktest => 'Giả lập 2021-2025';

  @override
  String get rankingTest2026 => 'Bài thi 2026';

  @override
  String get rankingReturn => 'Lãi/năm';

  @override
  String get rankingSharpe => 'Sharpe';

  @override
  String get rankingDrawdown => 'Sụt sâu nhất';

  @override
  String get rankingChartLegend =>
      'Đường màu: mô hình. Đường xám: VNINDEX. Giả lập năm 2026.';

  @override
  String get rankingBearish =>
      'VNINDEX đang dưới trung bình 50 phiên. Mã xếp hạng cao vẫn có thể lỗ.';

  @override
  String get rankingDisclaimer =>
      'Mô hình thử nghiệm, không phải khuyến nghị đầu tư. Năm 2026 model chính không có lãi.';

  @override
  String rankingSession(String date) {
    return 'Phiên $date';
  }

  @override
  String get rankingSubscribe => 'Nhận qua Telegram';

  @override
  String get rankingSubscribed => 'Đang nhận qua Telegram. Chạm để tắt.';

  @override
  String rankingJournalSummary(String count, String average, String index) {
    return '$count dự đoán đã có kết quả: trung bình $average%, VNINDEX $index%';
  }

  @override
  String get rankingJournalPending => 'Chưa đủ 5 phiên để có kết quả.';

  @override
  String get rankingPending => 'Đang chờ';

  @override
  String get rankingEmpty => 'Chưa có dữ liệu xếp hạng.';

  @override
  String get rankingSignIn => 'Đăng nhập để xem điểm các mã đang theo dõi.';

  @override
  String get rankingWatchlistEmpty => 'Danh sách theo dõi đang trống.';

  @override
  String get rankingNotScored => 'Không đủ thanh khoản để chấm';

  @override
  String rankingPosition(String rank, String total) {
    return 'Hạng $rank/$total';
  }
}
