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
  String get authGuestPortfolio => 'Đăng nhập để tập mua bán và xem lãi lỗ.';

  @override
  String get authGuestAssistant =>
      'Đăng nhập để hỏi AI về thị trường và từng mã.';

  @override
  String get authGuestAlert => 'Đăng nhập để tạo cảnh báo giá.';

  @override
  String get passwordShow => 'Hiện mật khẩu';

  @override
  String get passwordHide => 'Ẩn mật khẩu';

  @override
  String get tabNews => 'Tin tức';

  @override
  String get tabWatch => 'Theo dõi';

  @override
  String get tabAdminHome => 'Tổng quan';

  @override
  String get tabAdminData => 'Dữ liệu';

  @override
  String get tabAdminAccess => 'Phân quyền';

  @override
  String get tabAdminExit => 'Về app';

  @override
  String watchlistRemoveAsk(String code, String list) {
    return 'Bỏ $code khỏi danh sách \"$list\"?';
  }

  @override
  String get watchlistRemove => 'Bỏ mã';

  @override
  String watchlistDeleteAsk(String name, int count) {
    return 'Danh sách \"$name\" và $count mã trong đó sẽ bị xóa.';
  }

  @override
  String get watchlistDeleteTitle => 'Xóa danh sách?';

  @override
  String alertDeleteAsk(String code) {
    return 'Xóa cảnh báo $code?';
  }

  @override
  String get pickerAdded => 'Đã có, chạm để bỏ';

  @override
  String get watchStarOn => 'Đã theo dõi';

  @override
  String get stockDetailChart => 'Biểu đồ';

  @override
  String netShares(String value) {
    return 'Ròng $value cp';
  }

  @override
  String get rankingAbout => 'Mô hình này chạy ra sao';

  @override
  String get digestTelegramUnknown =>
      'Chưa kiểm tra được Telegram. Kéo xuống để thử lại.';

  @override
  String get digestMineFailed =>
      'Chưa tải được mã của bạn. Kéo xuống để thử lại.';

  @override
  String get overviewMineAll => 'Xem tất cả';

  @override
  String get onboardingMarketTitle => 'Cả thị trường trong một màn';

  @override
  String get onboardingMarketDescription =>
      'Chỉ số, bảng giá, biểu đồ nến và tin tức của HOSE, HNX, UPCOM.';

  @override
  String get onboardingAlertTitle => 'Báo khi giá tới mức bạn chọn';

  @override
  String get onboardingAlertDescription =>
      'Theo dõi mã bạn quan tâm và nhận cảnh báo, kể cả qua Telegram.';

  @override
  String get onboardingPracticeTitle => 'Hỏi AI, tập mua bán';

  @override
  String get onboardingPracticeDescription =>
      'Hỏi về bất kỳ mã nào và thử đầu tư bằng tiền ảo trước khi dùng tiền thật.';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp tục';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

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
  String get devicesRevokeFailed => 'Không thực hiện được. Vui lòng thử lại.';

  @override
  String get devicesTrusted => 'Thiết bị quen';

  @override
  String get devicesTrustedHint =>
      'Các máy này đã đăng xuất nhưng vẫn được nhớ, đăng nhập lại không cần mã OTP. Xóa máy bạn không còn dùng.';

  @override
  String get devicesForget => 'Xóa';

  @override
  String get devicesForgetTitle => 'Xóa thiết bị quen này?';

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authLogoutAll => 'Đăng xuất mọi thiết bị';

  @override
  String get authLogoutAllTitle => 'Đăng xuất mọi thiết bị?';

  @override
  String get authLogoutAllMessage =>
      'Mọi máy, kể cả máy này, sẽ bị đăng xuất và không còn được nhớ. Lần đăng nhập sau trên từng máy phải nhập mã OTP gửi về email.';

  @override
  String get authLogoutAllFailed =>
      'Chưa đăng xuất được các thiết bị. Kiểm tra mạng rồi thử lại.';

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
  String get tabAdminSync => 'Đồng bộ dữ liệu';

  @override
  String get tabAdminIam => 'Phân quyền & người dùng';

  @override
  String get adminDashboardTitle => 'Tổng quan quản trị';

  @override
  String get adminDashboardSubtitle =>
      'Sức khỏe hệ thống, đồng bộ dữ liệu & phân quyền';

  @override
  String get adminDashboardSystemHealth => 'Trạng thái hệ thống';

  @override
  String get adminDashboardSyncHealth => 'Tiến trình đồng bộ';

  @override
  String get adminDashboardIamHealth => 'Người dùng';

  @override
  String get adminDashboardQuickActions => 'Thao tác nhanh';

  @override
  String get adminDashboardRecentRuns => 'Đồng bộ gần đây';

  @override
  String get adminDashboardRecentUsers => 'Người dùng cập nhật gần đây';

  @override
  String get profileTitle => 'Cá nhân';

  @override
  String get profileStyle => 'Kiểu giao diện';

  @override
  String get profileStyleNeu => 'Khối nổi';

  @override
  String get profileStyleGlass => 'Liquid Glass';

  @override
  String get profileStyleFrost => 'Kính nổi';

  @override
  String get profileStyleLens => 'Liquid Glass 2';

  @override
  String get profileStyleTradingView => 'TradingView';

  @override
  String get profileStyleSsi => 'SSI';

  @override
  String get profileAppearance => 'Sáng / tối';

  @override
  String get profileLanguage => 'Ngôn ngữ';

  @override
  String get profileThemeDark => 'Tối';

  @override
  String get profileThemeLight => 'Sáng';

  @override
  String get profileThemeSystem => 'Hệ thống';

  @override
  String get profileAdminConsole => 'Quản trị';

  @override
  String get profileBackToInvestor => 'Về app';

  @override
  String get overviewTitle => 'Tổng quan';

  @override
  String get overviewBreadth => 'Độ rộng thị trường';

  @override
  String get overviewLiquidity => 'Thanh khoản';

  @override
  String get overviewForeignFlow => 'Khối ngoại';

  @override
  String get overviewGroups => 'Nhóm ngành và chủ đề';

  @override
  String get groupSortValue => 'Giao dịch nhiều';

  @override
  String get groupSortGain => 'Tăng mạnh';

  @override
  String get groupSortLoss => 'Giảm mạnh';

  @override
  String get groupSortEmpty => 'Chưa có nhóm nào.';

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
  String get marketTabScreener => 'Bộ lọc';

  @override
  String get passwordChange => 'Đổi mật khẩu';

  @override
  String get passwordHint => 'Mã 6 số sẽ được gửi vào email của tài khoản.';

  @override
  String get passwordSentHint =>
      'Nếu tài khoản tồn tại, mã đã được gửi vào email. Mã có hiệu lực 5 phút.';

  @override
  String get passwordSentOwnHint =>
      'Mã đã được gửi vào email của bạn. Mã có hiệu lực 5 phút.';

  @override
  String get passwordCurrent => 'Mật khẩu hiện tại';

  @override
  String get passwordNew => 'Mật khẩu mới';

  @override
  String get passwordConfirm => 'Nhập lại mật khẩu mới';

  @override
  String get passwordSendCode => 'Gửi mã';

  @override
  String get passwordResend => 'Gửi lại mã';

  @override
  String get passwordSubmit => 'Đặt mật khẩu mới';

  @override
  String get passwordFillAll => 'Nhập đủ các ô.';

  @override
  String get passwordMismatch => 'Hai mật khẩu không khớp.';

  @override
  String get passwordContinue => 'Xác nhận';

  @override
  String get passwordChangeHint =>
      'Mã xác nhận 6 số sẽ được gửi vào email của bạn ở bước sau.';

  @override
  String get authPasswordConfirm => 'Nhập lại mật khẩu';

  @override
  String get passwordDone => 'Đã đổi mật khẩu. Hãy đăng nhập lại.';

  @override
  String get mlTitle => 'Xếp hạng & dự báo';

  @override
  String get mlSchedule =>
      'Tự chạy: cả bộ 19:30 thứ 2 đến thứ 6, tiền số 07:15 mỗi ngày.';

  @override
  String get mlDaily => 'Cập nhật cả bộ';

  @override
  String get mlCrypto => 'Riêng tiền số';

  @override
  String get mlRunNow => 'Chạy ngay';

  @override
  String get mlCancel => 'Hủy';

  @override
  String get mlReload => 'Tải lại';

  @override
  String get mlConfirmDaily =>
      'Mất nhiều phút và có thể gửi thông báo thật cho người theo dõi xếp hạng.';

  @override
  String get mlConfirmCrypto => 'Tải giá tiền số và cập nhật dự báo.';

  @override
  String get mlSuccess => 'Xong';

  @override
  String get mlFailed => 'Lỗi';

  @override
  String get mlNeverRun => 'Chưa chạy lần nào';

  @override
  String get mlManual => 'chạy tay';

  @override
  String get mlScheduled => 'theo lịch';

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
  String get stockDetailBacktest => 'Kiểm thử';

  @override
  String get stockDetailReplay => 'Phát lại';

  @override
  String get stockDetailWatch => 'Theo dõi';

  @override
  String get stockDetailAlert => 'Cảnh báo';

  @override
  String get watchlistTitle => 'Theo dõi';

  @override
  String get watchlistCreate => 'Tạo danh sách';

  @override
  String get watchlistRename => 'Đổi tên danh sách';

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
  String get adminSyncTitle => 'Đồng bộ dữ liệu';

  @override
  String get adminSyncRunEod => 'Giá cuối ngày';

  @override
  String get adminSyncRunMinutes => 'Giá theo phút';

  @override
  String get adminSyncRunReference => 'Chạy dữ liệu gốc';

  @override
  String get adminSyncRunNews => 'Tải tin tức';

  @override
  String get adminSyncStop => 'Dừng khẩn';

  @override
  String get adminSyncHistory => 'Lịch sử chạy';

  @override
  String get adminIamTitle => 'Phân quyền & người dùng';

  @override
  String get adminIamGroupsTab => 'Cây nhóm quyền';

  @override
  String get adminIamUsersTab => 'Người dùng';

  @override
  String get adminIamYourGroup => 'Nhóm của bạn';

  @override
  String get adminIamAddChild => '+ Nhóm con';

  @override
  String tooManyAttempts(int minutes) {
    return 'Bạn đã thử quá nhiều lần. Hãy thử lại sau $minutes phút.';
  }

  @override
  String apiError(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'auth_too_many_attempts':
          'Bạn đã thử quá nhiều lần. Hãy đợi một lúc rồi thử lại.',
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
      'permission_group_has_children':
          'Nhóm này còn nhóm con. Hãy xóa các nhóm con trước.',
      'permission_group_default_undeletable':
          'Đây là nhóm mặc định của tài khoản mới nên không thể xóa.',
      'user_email_empty': 'Vui lòng nhập email.',
      'user_email_invalid': 'Vui lòng nhập địa chỉ email hợp lệ.',
      'user_email_immutable':
          'Không thể đổi email khi hệ thống yêu cầu email duy nhất.',
      'user_email_existed': 'Email này đã được đăng ký.',
      'user_username_empty': 'Vui lòng nhập tên đăng nhập.',
      'user_username_invalid': 'Tên đăng nhập cần 3–50 chữ cái không dấu, chữ số, dấu chấm, gạch dưới hoặc gạch ngang.',
      'user_username_existed': 'Tên đăng nhập này đã được sử dụng.',
      'user_password_invalid': 'Mật khẩu cần 8–72 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt.',
      'user_current_password_invalid': 'Mật khẩu hiện tại không đúng.',
      'ml_job_running': 'Đang có một lần chạy khác.',
      'ml_unavailable': 'Dịch vụ ML không phản hồi.',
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
      'market_assistant_limit':
          'Bạn đã hết lượt hỏi hôm nay. Mai quay lại nhé.',
      'market_assistant_busy':
          'Trợ lý đang bận. Vui lòng thử lại sau một phút.',
      'market_assistant_unavailable':
          'Trợ lý chưa sẵn sàng. Vui lòng thử lại sau.',
      'market_portfolio_not_enough_shares':
          'Không đủ cổ phiếu để bán ở ngày đó.',
      'market_symbol_data_not_found': 'Không có dữ liệu giá cho mã này.',
      'market_theme_label_invalid':
          'Tên chủ đề không được trống và tối đa 60 ký tự.',
      'market_theme_source_invalid':
          'Cần tên nguồn và đường dẫn bắt đầu bằng https://',
      'market_theme_symbols_invalid': 'Chủ đề cần từ 1 đến 100 mã.',
      'market_theme_symbols_unknown': 'Có mã không có trên sàn.',
      'market_theme_existed': 'Đã có nhóm mang tên này.',
      'market_symbol_invalid': 'Mã cổ phiếu không hợp lệ.',
      'market_group_not_found': 'Nhóm này không còn nữa.',
      'market_plan_feature': 'Gói của bạn chưa có tính năng này.',
      'market_plan_history': 'Gói của bạn không xem được dữ liệu cũ như vậy.',
      'market_plan_watchlist_limit': 'Bạn đã dùng hết số mã theo dõi của gói.',
      'market_plan_alert_limit':
          'Bạn đã bật hết số cảnh báo của gói. Tắt bớt hoặc nâng gói để thêm.',
      'market_plan_alert_repeat':
          'Gói của bạn chưa cho báo lại thường xuyên như vậy.',
      'market_plan_indicator_limit':
          'Bạn đã bật hết số chỉ báo của gói. Tắt bớt hoặc nâng gói để thêm.',
      'plan_input_invalid': 'Có ô chưa đúng. Kiểm tra lại nội dung gói.',
      'plan_name_existed': 'Đã có gói tên này.',
      'plan_changed': 'Gói vừa được người khác sửa. Mở lại để xem bản mới.',
      'plan_default_required':
          'Phải luôn có gói mặc định, không tắt hay xoá được.',
      'plan_in_use':
          'Gói đã có người dùng nên không xoá được. Hãy ngừng bán gói này.',
      'plan_not_available': 'Gói này không còn bán theo kỳ đã chọn.',
      'plan_request_pending': 'Bạn đang có một yêu cầu chờ duyệt.',
      'plan_request_closed': 'Yêu cầu này đã được xử lý.',
      'plan_trial_used': 'Mỗi tài khoản chỉ được dùng thử một lần.',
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

  @override
  String sessionOn(Object date) {
    return 'Phiên $date';
  }

  @override
  String volumeShort(Object value) {
    return 'KL $value';
  }

  @override
  String tradedSymbols(Object count) {
    return '$count mã khớp';
  }

  @override
  String ceilingCount(Object count) {
    return ' ($count Trần)';
  }

  @override
  String floorCount(Object count) {
    return ' ($count Sàn)';
  }

  @override
  String unchangedCount(Object count) {
    return '$count Tham chiếu';
  }

  @override
  String netFlow(Object value) {
    return 'Ròng $value';
  }

  @override
  String get kindIndustry => 'Ngành';

  @override
  String get kindTheme => 'Chủ đề';

  @override
  String get chartNoData => 'Không có dữ liệu nến';

  @override
  String get sortValue => 'GTGD';

  @override
  String get sortChange => '% Đổi';

  @override
  String get sortCode => 'Mã';

  @override
  String get loadMore => 'Tải thêm';

  @override
  String get presetBreakout => 'Tăng > 3%';

  @override
  String get presetLiquidity => 'KL > 1M';

  @override
  String get screenerEmpty => 'Không có cổ phiếu thỏa điều kiện lọc.';

  @override
  String get screenerAdvanced => 'Bộ lọc nâng cao';

  @override
  String get screenerMinRsi => 'RSI tối thiểu (vd: 30)';

  @override
  String get screenerMaxRsi => 'RSI tối đa (vd: 70)';

  @override
  String get screenerMinChange => '% tăng tối thiểu (vd: 2)';

  @override
  String get screenerMinVolume => 'Khối lượng tối thiểu (vd: 500000)';

  @override
  String get screenerApply => 'Áp dụng bộ lọc';

  @override
  String get volumeLabel => 'KL';

  @override
  String get allLabel => 'Tất cả';

  @override
  String searchNotFound(Object query) {
    return 'Không tìm thấy mã \"$query\"';
  }

  @override
  String symbolCount(Object count) {
    return '$count mã';
  }

  @override
  String resultCount(Object count) {
    return 'Hiển thị $count kết quả';
  }

  @override
  String constituents(Object count) {
    return 'Thành phần ($count mã)';
  }

  @override
  String groupTitle(Object name, Object count) {
    return '$name ($count mã)';
  }

  @override
  String updatedOn(Object date) {
    return 'Cập nhật: $date';
  }

  @override
  String get watchlistNone => 'Chưa có danh sách theo dõi nào.';

  @override
  String get watchlistAddHint => 'Thêm mã (vd: FPT)';

  @override
  String watchlistEmptyList(Object name) {
    return 'Danh sách \"$name\" chưa có mã nào.';
  }

  @override
  String watchlistDelete(Object name) {
    return 'Xóa danh sách \"$name\"';
  }

  @override
  String get alertsNone => 'Chưa có cảnh báo giá nào.';

  @override
  String get actualValue => 'thực tế';

  @override
  String pickerTitle(Object code) {
    return 'Thêm $code vào danh sách';
  }

  @override
  String get pickerNewList => 'Hoặc tạo danh sách mới...';

  @override
  String pickerCreate(Object code) {
    return 'Tạo & thêm $code';
  }

  @override
  String get alertSymbolHint => 'Mã cổ phiếu (vd: FPT)';

  @override
  String get alertThresholdHint => 'Ngưỡng kích hoạt';

  @override
  String get alertNoteHint => 'Ghi chú (tùy chọn)';

  @override
  String get cryptoWaiting => 'Đang chờ giá…';

  @override
  String get chartLoadFailed => 'Không tải được biểu đồ';

  @override
  String get cryptoUtc => 'Ngày tính theo giờ UTC (đổi nến lúc 7:00 sáng).';

  @override
  String get cryptoLoadFailed => 'Không tải được giá tiền số';

  @override
  String get cryptoNote =>
      'Giá USDT theo Binance, thay đổi so với giá đóng cửa hôm trước (UTC).';

  @override
  String get unitDay => 'ngày';

  @override
  String get unitSession => 'phiên';

  @override
  String get forecastRetry => 'Không tải được dự báo. Thử lại';

  @override
  String get forecastNone => 'Chưa có dự báo cho mã này.';

  @override
  String get forecastTitle => 'Dự báo giá';

  @override
  String get forecastStale => 'Dự báo cũ: đã có giá mới hơn ngày dự báo.';

  @override
  String forecastMeta(Object model, Object base, Object created) {
    return '$model · từ giá đóng cửa $base · tạo $created';
  }

  @override
  String get forecastDisclaimer =>
      'Chỉ để tham khảo, không phải khuyến nghị đầu tư. Giá ước tính sai số ngang với việc đoán giá giữ nguyên.';

  @override
  String get forecastHistory => 'AI đoán đúng bao nhiêu';

  @override
  String get forecastUp => '▲ Tăng';

  @override
  String get forecastDown => '▼ Giảm';

  @override
  String get forecastFlat => 'Đi ngang';

  @override
  String forecastEstimate(Object price) {
    return 'ước tính $price ';
  }

  @override
  String forecastConfidence(Object value) {
    return 'tin cậy $value%';
  }

  @override
  String forecastRange(Object low, Object high) {
    return 'khoảng $low – $high';
  }

  @override
  String get methodModel => 'Mô hình';

  @override
  String get methodNaive => 'Đoán đơn giản';

  @override
  String get methodMa => 'Trung bình 20';

  @override
  String get accuracyTitle => 'AI đoán đúng bao nhiêu';

  @override
  String get accuracyLoadFailed => 'Không tải được số liệu';

  @override
  String get accuracyIntro =>
      'Thử trên dữ liệu 2021–2025. \"Đúng hướng\" càng cao càng tốt, \"sai số giá\" càng thấp càng tốt. Đoán bừa ba hướng được khoảng 33%.';

  @override
  String get accuracyPublished => 'Dự báo đã công bố';

  @override
  String get accuracyNone => 'Chưa có dự báo nào đến hạn.';

  @override
  String accuracyLine(Object horizon, Object unit, Object rate, Object rows) {
    return '$horizon $unit: đúng $rate% trên $rows dự báo';
  }

  @override
  String get accuracyInRange => 'Giá nằm trong khoảng';

  @override
  String get accuracyHit => 'Đúng hướng';

  @override
  String get accuracyError => 'Sai số giá';

  @override
  String get accuracyTarget => 'Mục tiêu của khoảng giá là 80%.';

  @override
  String get finIncome => 'Kết quả KD';

  @override
  String get finBalance => 'Cân đối KT';

  @override
  String get finCashflow => 'Lưu chuyển TT';

  @override
  String get finNone => 'Chưa có báo cáo này.';

  @override
  String get finUnit => 'Tỷ đồng';

  @override
  String get priceCeiling => 'Trần';

  @override
  String get priceReference => 'Tham chiếu';

  @override
  String get priceFloor => 'Sàn';

  @override
  String get totalVolume => 'Tổng KL';

  @override
  String indicatorFailed(Object name) {
    return 'Không tải được chỉ báo $name.';
  }

  @override
  String get guideTitle => 'Ý nghĩa các chỉ báo';

  @override
  String get replayOff => 'Tắt phát lại';

  @override
  String get technicalSignal => 'Tín hiệu kỹ thuật';

  @override
  String get valuationNone => 'Chưa có dữ liệu định giá.';

  @override
  String get marketCap => 'Vốn hóa';

  @override
  String get byQuarter => 'Theo quý';

  @override
  String get byYear => 'Theo năm';

  @override
  String get statementsNone => 'Chưa có báo cáo tài chính.';

  @override
  String get eventsNone => 'Chưa có sự kiện doanh nghiệp.';

  @override
  String get sharesHistory => 'Lịch sử cổ phiếu lưu hành';

  @override
  String get sessionsNone => 'Chưa có dữ liệu phiên.';

  @override
  String get signalBullish => 'Xu hướng tăng';

  @override
  String get signalBearish => 'Xu hướng giảm';

  @override
  String get signalOverbought => 'Quá mua';

  @override
  String get signalOversold => 'Quá bán';

  @override
  String get signalNeutral => 'Trung tính';

  @override
  String btRsiRule(String low, String high) {
    return 'Mua khi RSI giảm xuống $low (bán quá nhiều), bán khi RSI lên $high (mua quá nhiều).';
  }

  @override
  String btCrossRule(Object fast, Object slow) {
    return 'Mua khi đường trung bình ngắn ($fast nến) cắt lên đường dài ($slow nến), bán khi cắt xuống.';
  }

  @override
  String get btEmaNote => ' EMA coi trọng giá mới hơn SMA.';

  @override
  String get btIntro =>
      'Kiểm thử là thử một cách mua bán trên giá trong quá khứ: nếu trước đây bạn làm đúng theo luật bên dưới thì lời hay lỗ bao nhiêu. Không có lệnh thật nào được đặt, và kết quả quá khứ không bảo đảm cho tương lai.';

  @override
  String get btSma => 'Cắt SMA';

  @override
  String get btEma => 'Cắt EMA';

  @override
  String get btRsi => 'RSI đảo chiều';

  @override
  String get btCapital => 'Vốn ban đầu (đồng)';

  @override
  String get btFast => 'Ngắn (10)';

  @override
  String get btSlow => 'Dài (30)';

  @override
  String get btRun => 'Chạy kiểm thử';

  @override
  String get btReturn => 'Lợi nhuận';

  @override
  String get btHold => 'Nếu mua rồi giữ';

  @override
  String get btWinRate => 'Tỷ lệ lần có lãi';

  @override
  String get btDrawdown => 'Lúc lỗ sâu nhất';

  @override
  String get btTrades => 'Lịch sử lệnh';

  @override
  String btResult(Object count) {
    return 'Kết quả ($count lệnh)';
  }

  @override
  String get guideSmaTitle => 'SMA · Trung bình giá';

  @override
  String get guideSmaBody =>
      'Giá đóng cửa trung bình của 14 nến gần nhất, giúp nhìn xu hướng bớt nhiễu. Giá nằm trên đường thường là đang tăng, nằm dưới là đang giảm.';

  @override
  String get guideEmaTitle => 'EMA · Trung bình ưu tiên giá mới';

  @override
  String get guideEmaBody =>
      'Giống SMA nhưng coi trọng các phiên gần đây hơn, nên đổi hướng nhanh hơn.';

  @override
  String get guideBollingerTitle => 'BOLLINGER · Dải dao động';

  @override
  String get guideBollingerBody =>
      'Ba đường: đường giữa là giá trung bình, hai đường ngoài là vùng giá thường dao động. Dải rộng là giá biến động mạnh. Giá chạm mép trên là đang cao so với gần đây, chạm mép dưới là đang thấp.';

  @override
  String get guideVwapTitle => 'VWAP · Giá mua bán trung bình';

  @override
  String get guideVwapBody =>
      'Giá trung bình của 14 nến, phiên nào nhiều cổ phiếu được mua bán thì tính nặng hơn. Giá trên đường nghĩa là đang đắt hơn mức đa số đã mua.';

  @override
  String get guideRsiTitle => 'RSI · Mua quá nhiều hay bán quá nhiều';

  @override
  String get guideRsiBody =>
      'Chạy từ 0 đến 100. Trên 70: đã tăng nóng, dễ điều chỉnh. Dưới 30: đã giảm sâu, có thể hồi.';

  @override
  String get guideMacdTitle => 'MACD · Đà xu hướng';

  @override
  String get guideMacdBody =>
      'Chênh lệch giữa trung bình giá ngắn hạn và dài hạn. Lớn hơn 0 và đang đi lên là đà tăng mạnh dần; nhỏ hơn 0 và đi xuống là đà giảm.';

  @override
  String get guideStochasticTitle =>
      'STOCHASTIC · Vị trí giá trong khoảng gần đây';

  @override
  String get guideStochasticBody =>
      'Chạy từ 0 đến 100, cho biết giá đóng cửa nằm gần đỉnh hay gần đáy của 14 nến. Trên 80 là sát đỉnh, dưới 20 là sát đáy.';

  @override
  String get guideAtrTitle => 'ATR · Biên độ dao động';

  @override
  String get guideAtrBody =>
      'Mỗi nến giá thường chạy bao nhiêu đồng. Càng cao thì rủi ro càng lớn. Chỉ báo này không cho biết tăng hay giảm.';

  @override
  String get guideMomentumTitle => 'MOMENTUM · Đà giá';

  @override
  String get guideMomentumBody =>
      'Giá hiện tại hơn hay kém giá 14 nến trước bao nhiêu. Lớn hơn 0 là đang tăng so với lúc đó.';

  @override
  String get guideOnPrice => 'Vẽ đè lên biểu đồ giá (bật nhiều cái được)';

  @override
  String get guideBelow => 'Vẽ ở khung phía dưới (mỗi lúc một cái)';

  @override
  String get guideFooter =>
      'Nến là một khoảng thời gian đang chọn: 1D là một ngày, 1W là một tuần. Không chỉ báo nào đoán chắc được giá.';

  @override
  String get dateLatest => 'Mới nhất';

  @override
  String get pickDate => 'Chọn ngày xem';

  @override
  String get dateView => 'Xem';

  @override
  String get holidayHint => 'Ngày nghỉ sẽ hiện phiên gần nhất trước đó.';

  @override
  String tfMinutes(int n) {
    return '$n phút';
  }

  @override
  String get tfHour => '1 giờ';

  @override
  String get tfDay => 'Ngày';

  @override
  String get tfWeek => 'Tuần';

  @override
  String get tfMonth => 'Tháng';

  @override
  String get btMacdRule =>
      'Mua khi đường MACD (12, 26) cắt lên đường tín hiệu (9), bán khi cắt xuống.';

  @override
  String get btHelpTitle => 'Giải thích';

  @override
  String get btHelpSma =>
      'Trung bình cộng giá đóng cửa. Đường ngắn vượt lên đường dài nghĩa là giá gần đây đang mạnh lên.';

  @override
  String get btHelpEma =>
      'Giống SMA nhưng coi trọng phiên gần đây hơn, nên phản ứng nhanh hơn và cũng dễ báo nhầm hơn.';

  @override
  String get btHelpRsi =>
      'Đo đà tăng giảm từ 0 đến 100. Thấp là bị bán nhiều, cao là được mua nhiều.';

  @override
  String get btHelpMacd =>
      'Chênh lệch giữa hai đường EMA, so với trung bình của chính nó để bắt lúc đà đổi chiều.';

  @override
  String get btHelpReturn =>
      'Lãi lỗ của vốn nếu làm đúng theo luật, đã trừ phí.';

  @override
  String get btHelpHold =>
      'Lãi lỗ nếu mua ở đầu kỳ rồi giữ nguyên. Chiến lược nên hơn mức này mới đáng làm.';

  @override
  String get btHelpWinRate =>
      'Phần trăm số lệnh có lãi. Tỷ lệ cao vẫn có thể lỗ nếu lệnh thua quá lớn.';

  @override
  String get btHelpDrawdown =>
      'Lần vốn giảm sâu nhất tính từ đỉnh. Càng lớn càng khó chịu đựng.';

  @override
  String get btFee => 'Phí giao dịch';

  @override
  String get btHelpFee =>
      'Phí mỗi chiều mua hoặc bán, tính theo %. Mặc định 0,15%.';

  @override
  String get btFeeHint => 'Phí mỗi chiều % (0.15)';

  @override
  String get btHelpTimeframe =>
      'Mỗi nến là một khung thời gian này. Khung giờ chỉ có vài tháng dữ liệu gần đây.';

  @override
  String get btFrom => 'Từ';

  @override
  String get btTo => 'đến';

  @override
  String get btDefaultStart => 'Mặc định';

  @override
  String get btPeriodHint =>
      'Số nến để tính đường ngắn và đường dài. Số nhỏ phản ứng nhanh, mua bán nhiều hơn.';

  @override
  String get btOversold => 'Mua dưới (30)';

  @override
  String get btOverbought => 'Bán trên (70)';

  @override
  String get btRsiHint =>
      'Nới hai ngưỡng ra (20 và 80) thì ít lệnh hơn nhưng tín hiệu mạnh hơn.';

  @override
  String get btResultHint =>
      'So \"Lợi nhuận\" với \"Nếu mua rồi giữ\": cao hơn mới là chiến lược có ích trong giai đoạn này.';

  @override
  String get simTitle => 'Đầu tư thử';

  @override
  String get simIntro =>
      'Quay về một ngày trong quá khứ, \"mua\" mã này ở giá đóng cửa hôm đó rồi đi tiếp từng phiên xem lãi hay lỗ. Tín hiệu bên dưới chỉ dùng dữ liệu tính tới ngày mua.';

  @override
  String get simBuyDate => 'Ngày mua';

  @override
  String get simToday => 'Hôm nay';

  @override
  String get simAgoWeek => '1 tuần trước';

  @override
  String get simAgoMonth => '1 tháng trước';

  @override
  String get simAgoQuarter => '3 tháng trước';

  @override
  String get simAgoYear => '1 năm trước';

  @override
  String simBought(String date, String price) {
    return 'Mua ngày $date giá $price';
  }

  @override
  String simSoldAt(int n, String date, String price) {
    return 'Sau $n phiên, ngày $date, giá $price';
  }

  @override
  String simValueNow(String value) {
    return 'Vốn còn $value';
  }

  @override
  String get simNoFuture =>
      'Chưa có phiên nào sau ngày mua. Hãy chọn ngày cũ hơn.';

  @override
  String get simPrev => '◀ Phiên trước';

  @override
  String get simNext => 'Phiên sau ▶';

  @override
  String simSessions(int n) {
    return '$n phiên';
  }

  @override
  String get simRules =>
      'Giá đã điều chỉnh, trừ phí 0,15% mỗi chiều, không làm tròn lô. Thực tế cổ phiếu mua xong phải chờ khoảng 2 phiên mới bán được.';

  @override
  String get simSignals => 'Nếu nghe theo tín hiệu';

  @override
  String get simBuy => 'Nên mua';

  @override
  String get simStayOut => 'Đứng ngoài';

  @override
  String get simNoCall => 'Không rõ';

  @override
  String get simRight => 'Đúng';

  @override
  String get simWrong => 'Sai';

  @override
  String simRank(int rank, int total) {
    return 'Hạng $rank/$total, mua nếu vào top 10';
  }

  @override
  String simForecast(String pct, int n) {
    return 'Dự báo $pct sau $n phiên';
  }

  @override
  String simAtSession(int n) {
    return 'tại phiên $n';
  }

  @override
  String simNotDue(int n) {
    return 'Chưa tới phiên $n';
  }

  @override
  String simMlName(String name) {
    return '$name · xếp hạng';
  }

  @override
  String get simNoMl =>
      'Không có tín hiệu ML/DL cho mã này ở ngày đã chọn. Xếp hạng có từ 2021, dự báo giá từ 2026, và chỉ chấm mã thanh khoản đủ lớn.';

  @override
  String get simGuideTitle => 'Các tín hiệu này là gì?';

  @override
  String get simGuideSma =>
      'So giá trung bình 10 phiên với 30 phiên tính tới ngày mua. Đường 10 nằm trên thì nên mua, nằm dưới thì đứng ngoài.';

  @override
  String get simGuideEma =>
      'Giống SMA nhưng coi trọng các phiên gần đây hơn, nên đổi ý sớm hơn và cũng dễ báo nhầm hơn.';

  @override
  String get simGuideMacd =>
      'Đo đà giá. Đường MACD nằm trên đường tín hiệu thì nên mua, nằm dưới thì đứng ngoài.';

  @override
  String get simGuideRsi =>
      'Từ 0 đến 100. Từ 30 trở xuống (bị bán nhiều) thì nên mua, từ 70 trở lên (được mua nhiều) thì đứng ngoài, ở giữa là không rõ.';

  @override
  String get simGuideForecastTitle => 'Dự báo giá (ML)';

  @override
  String get simGuideForecast =>
      'Mô hình học máy đoán giá sau 1, 3 và 7 phiên. Được chấm đúng sai tại đúng mốc đó, không theo số phiên bạn đang xem. Chỉ có từ năm 2026.';

  @override
  String get simGuideRankTitle => 'Xếp hạng (ML và DL)';

  @override
  String get simGuideRank =>
      'Mô hình chấm điểm các mã thanh khoản rồi xếp từ 1. Vào top 10 thì nên mua, ngoài top 10 là không rõ, không có nghĩa là xấu.';

  @override
  String get simGuideModelsTitle => 'Các mô hình';

  @override
  String get simGuideModels =>
      'LightGBM: cây quyết định trên giá và khối lượng. \"Báo cáo tài chính\": thêm ROE, tăng trưởng, đòn bẩy. DL: mạng nơ-ron đọc 20 phiên giá. \"Tin tức\": đọc thêm tiêu đề tin.';

  @override
  String get simGuideReadTitle => 'Cách đọc kết quả';

  @override
  String get simGuideRead =>
      'Số tiền là lãi lỗ nếu làm theo tín hiệu; đứng ngoài hoặc không rõ thì 0 đ. \"Đúng\" khi bảo mua mà có lãi, hoặc bảo đứng ngoài mà giá không tăng. Đúng một lần chưa nói lên tín hiệu đó tốt.';

  @override
  String get portfolioTitle => 'Danh mục ảo';

  @override
  String get portfolioAdd => 'Ghi giao dịch';

  @override
  String get portfolioBuy => 'Mua';

  @override
  String get portfolioSell => 'Bán';

  @override
  String get portfolioValue => 'Giá trị hiện tại';

  @override
  String get portfolioPnl => 'Lãi/lỗ đang giữ';

  @override
  String get portfolioRealized => 'Đã chốt';

  @override
  String get portfolioEmpty =>
      'Chưa có giao dịch nào. Ghi lần mua đầu tiên để theo dõi lãi lỗ.';

  @override
  String get portfolioQuantityHint => 'Số lượng cổ phiếu';

  @override
  String get portfolioPriceHint => 'Giá (bỏ trống: giá thị trường ngày đó)';

  @override
  String get portfolioToday => 'Hôm nay';

  @override
  String get portfolioPositions => 'Đang giữ';

  @override
  String get portfolioTrades => 'Lịch sử giao dịch';

  @override
  String portfolioHolding(String quantity, String cost) {
    return '$quantity cp · vốn $cost';
  }

  @override
  String get portfolioChart => 'Lãi/lỗ theo ngày';

  @override
  String portfolioLegend(String index) {
    return 'Đường màu: danh mục. Đường xám: cùng số tiền bỏ vào VNINDEX ($index).';
  }

  @override
  String get portfolioNote =>
      'Mua bán giả lập, không đặt lệnh thật. Đã tính phí 0,15% mỗi chiều và thuế bán 0,1%. Chưa tính cổ tức và chia tách.';

  @override
  String get portfolioDeleteAsk => 'Xóa giao dịch này?';

  @override
  String get alertMetricPrice => 'Giá';

  @override
  String get alertMetricVolume => 'Khối lượng';

  @override
  String get alertMetricChange => '% thay đổi';

  @override
  String get alertMetricRsi => 'RSI';

  @override
  String get alertMetricVolumeRatio => 'KL / TB 20 phiên';

  @override
  String get alertMetricMacdUp => 'MACD cắt lên';

  @override
  String get alertMetricMacdDown => 'MACD cắt xuống';

  @override
  String get alertMetricNews => 'Có tin mới';

  @override
  String get alertAddCondition => '+ Thêm điều kiện';

  @override
  String get alertAllHint => 'Chỉ báo khi mọi điều kiện cùng đúng.';

  @override
  String get alertRatioHint => 'Gấp mấy lần (vd: 2)';

  @override
  String get newsRelated => 'Tin liên quan';

  @override
  String get newsSummary => 'Tóm tắt bằng AI';

  @override
  String get newsPositive => 'Tích cực';

  @override
  String get newsNegative => 'Tiêu cực';

  @override
  String get newsNeutral => 'Trung tính';

  @override
  String get newsAiNote => 'AI có thể sai. Đọc bài gốc trước khi quyết định.';

  @override
  String get assistantTitle => 'Hỏi AI';

  @override
  String get assistantEntrySubtitle =>
      'Hỏi về mã, thị trường và danh mục ảo của bạn';

  @override
  String get assistantHint => 'Hỏi về một mã hoặc thị trường';

  @override
  String get assistantSend => 'Gửi';

  @override
  String get assistantIntro => 'Trợ lý chỉ trả lời dựa trên số liệu trong app.';

  @override
  String get assistantThinking => 'Đang xem số liệu…';

  @override
  String get assistantNote =>
      'AI có thể sai. Đối chiếu với số liệu gốc dưới mỗi câu trả lời. Không phải khuyến nghị đầu tư.';

  @override
  String assistantRemaining(int count) {
    return 'Còn $count câu hỏi hôm nay';
  }

  @override
  String get assistantRetry => 'Hỏi lại';

  @override
  String get assistantSources => 'Số liệu gốc';

  @override
  String assistantSession(String date) {
    return 'Phiên $date';
  }

  @override
  String get assistantRank => 'Hạng';

  @override
  String assistantBreadth(int up, int down, int flat) {
    return '$up mã tăng, $down mã giảm, $flat đứng giá';
  }

  @override
  String get assistantAskMarket => 'Thị trường hôm nay thế nào?';

  @override
  String get assistantAskCompare => 'So sánh FPT và HPG';

  @override
  String get assistantAskPortfolio => 'Danh mục của tôi thế nào?';

  @override
  String assistantAskOverview(String symbol) {
    return '$symbol có gì đáng chú ý?';
  }

  @override
  String assistantAskRank(String symbol) {
    return 'Vì sao $symbol có hạng như hiện tại?';
  }

  @override
  String assistantAskNews(String symbol) {
    return 'Tin gần đây về $symbol';
  }

  @override
  String get assistantAskScreen => 'Mã nào P/E dưới 10 và ROE trên 15%?';

  @override
  String get assistantAskTest => 'RSI dưới 30 thì mua có lãi không?';

  @override
  String get assistantAskMonth => 'Tháng nào VNINDEX hay tăng?';

  @override
  String assistantAskStreak(String symbol) {
    return '$symbol giảm 5 phiên liền thì sau đó thường thế nào?';
  }

  @override
  String assistantMoreRows(int count) {
    return 'Chỉ hiện $count dòng đầu.';
  }

  @override
  String get assistantPeriods =>
      'P/E, ROE, EPS, doanh thu và lợi nhuận tính theo 4 quý gần nhất; mã chưa đủ 4 quý thì theo báo cáo năm gần nhất.';

  @override
  String get assistantSql => 'Xem câu truy vấn';

  @override
  String get assistantNoRows => 'Không có dòng nào phù hợp.';

  @override
  String get studyScope => 'Mọi mã HOSE, HNX đủ thanh khoản';

  @override
  String studyRule(String conditions, int sessions) {
    return '$conditions. Mua phiên sau, giữ $sessions phiên.';
  }

  @override
  String get studyTrades => 'Số lần';

  @override
  String get studyAverage => 'Lãi TB mỗi lần';

  @override
  String get studyAfterCost => 'Sau phí, thuế';

  @override
  String get studyWinRate => 'Tỷ lệ có lãi';

  @override
  String get studyBaseline => 'Mua ngày bất kỳ';

  @override
  String get studyIndex => 'VNINDEX cùng lúc';

  @override
  String get studyRange => 'Tốt nhất / tệ nhất';

  @override
  String get studyYears => 'Trung bình từng năm';

  @override
  String get studyVerdictFew => 'Quá ít lần để kết luận';

  @override
  String get studyVerdictNone => 'Không khác biệt rõ ràng';

  @override
  String get studyVerdictBetter => 'Tốt hơn mua ngày bất kỳ';

  @override
  String get studyVerdictWorse => 'Kém hơn mua ngày bất kỳ';

  @override
  String get studyNote =>
      'Tính trên dữ liệu từ 2016, chưa cộng cổ tức tiền mặt, bỏ các lần đi qua ngày chia tách. Quá khứ không bảo đảm tương lai.';

  @override
  String studyMonth(int month) {
    return 'Tháng $month';
  }

  @override
  String studyMonthUp(int up, int years) {
    return 'tăng $up/$years năm';
  }

  @override
  String get handbookTitle => 'Sổ tay cho người mới';

  @override
  String get handbookShort => 'Sổ tay';

  @override
  String get handbookIntro =>
      'Chưa từng mua cổ phiếu? Đọc phần Cơ bản trước, chừng 3 phút. Ở các màn khác, thấy dấu (?) thì bấm vào để xem giải thích.';

  @override
  String get handbookBasics => 'Cơ bản';

  @override
  String get handbookPrices => 'Đọc giá và biểu đồ';

  @override
  String get handbookValue => 'Công ty đắt hay rẻ';

  @override
  String get handbookTools => 'Công cụ trong app';

  @override
  String get hintOpen => 'Giải thích';

  @override
  String get hintMore => 'Xem cả sổ tay';

  @override
  String get rankingShort => 'Xếp hạng';

  @override
  String get backtestShort => 'Kiểm thử';

  @override
  String get chartIndicators => 'Chỉ báo';

  @override
  String get candleOpen => 'Mở cửa';

  @override
  String get candleHigh => 'Cao nhất';

  @override
  String get candleLow => 'Thấp nhất';

  @override
  String get candleClose => 'Đóng cửa';

  @override
  String get candleChange => 'So nến trước';

  @override
  String get candleVolume => 'Khối lượng';

  @override
  String get candlePrevious => 'Nến trước';

  @override
  String get candleNext => 'Nến sau';

  @override
  String get chartZoomIn => 'Phóng to';

  @override
  String get chartZoomOut => 'Thu nhỏ';

  @override
  String get chartPrice => 'Biểu đồ giá';

  @override
  String foreignShares(String value) {
    return 'Khối ngoại $value cp';
  }

  @override
  String get termStockTitle => 'Cổ phiếu và mã';

  @override
  String get termStockBody =>
      'Mua cổ phiếu là sở hữu một phần nhỏ của công ty. Mỗi công ty có một mã, ví dụ FPT hay VNM. Bạn lãi khi giá tăng rồi bán, hoặc khi công ty chia cổ tức. Giá cũng có thể giảm và bạn mất tiền.';

  @override
  String get termExchangeTitle => 'HOSE, HNX, UPCOM';

  @override
  String get termExchangeBody =>
      'Ba nơi cổ phiếu được mua bán ở Việt Nam. HOSE gồm nhiều công ty lớn, điều kiện niêm yết chặt nhất. HNX ở mức giữa. UPCOM dễ vào hơn, giá dao động mạnh và nhiều mã ít người mua bán.';

  @override
  String get termMarketIndexTitle => 'VNINDEX và các chỉ số';

  @override
  String get termMarketIndexBody =>
      'Một con số cho biết cả nhóm cổ phiếu đang tăng hay giảm. VNINDEX đại diện cho toàn sàn HOSE, VN30 là 30 mã lớn. VNINDEX tăng không có nghĩa là mã bạn giữ cũng tăng.';

  @override
  String get termSessionTitle => 'Phiên giao dịch';

  @override
  String get termSessionBody =>
      'Một ngày thị trường mở cửa, từ thứ Hai đến thứ Sáu, khoảng 9:00 đến 15:00 và nghỉ trưa. \"5 phiên\" là 5 ngày giao dịch, tức khoảng một tuần. Mua hôm nay thì chừng 2 phiên sau mới bán được.';

  @override
  String get termVolumeTitle => 'Khối lượng và thanh khoản';

  @override
  String get termVolumeBody =>
      'Khối lượng (KL) là số cổ phiếu đã mua bán, thanh khoản là tổng số tiền. Càng lớn thì càng dễ mua và dễ bán. Mã có khối lượng rất nhỏ có thể không bán được khi cần, và giá dễ bị đẩy lên xuống.';

  @override
  String get termRiskTitle => 'Trước khi mua thật';

  @override
  String get termRiskBody =>
      'Chỉ dùng tiền nhàn rỗi, đừng vay để mua. Đừng dồn hết vào một mã. Định trước mức lỗ chịu được rồi giữ đúng. Cẩn thận với nhóm hứa lãi chắc hay hô mua gấp: không ai biết chắc giá ngày mai.';

  @override
  String get termPriceLimitsTitle => 'Trần, sàn, tham chiếu';

  @override
  String get termPriceLimitsBody =>
      'Tham chiếu là giá mốc của ngày, thường là giá đóng cửa hôm trước. Trần và sàn là mức cao nhất và thấp nhất được phép trong ngày: khoảng 7 % trên HOSE, 10 % trên HNX, 15 % trên UPCOM. Tím là trần, xanh dương là sàn, vàng là đứng giá, xanh lá là tăng, đỏ là giảm.';

  @override
  String get termCandleTitle => 'Cách đọc biểu đồ nến';

  @override
  String get termCandleBody =>
      'Mỗi cây nến là một khoảng thời gian, ví dụ một ngày. Thân nến nối giá mở cửa với giá đóng cửa: xanh là đóng cửa cao hơn, đỏ là thấp hơn. Hai vạch mảnh là giá cao nhất và thấp nhất. Cột phía dưới là khối lượng. Chạm vào một nến để xem số cụ thể, chạm lại để bỏ chọn.';

  @override
  String get termBreadthTitle => 'Độ rộng thị trường';

  @override
  String get termBreadthBody =>
      'Đếm số mã tăng, đứng giá và giảm trong phiên. Chỉ số tăng mà đa số mã lại giảm thì thường do vài mã lớn kéo lên, phần còn lại không khỏe như vẻ ngoài.';

  @override
  String get termForeignTitle => 'Khối ngoại';

  @override
  String get termForeignBody =>
      'Nhà đầu tư nước ngoài. \"Ròng\" là số họ mua trừ số họ bán: dương là mua nhiều hơn, âm là bán nhiều hơn. Nhiều người theo dõi con số này, nhưng khối ngoại mua không bảo đảm giá sẽ tăng.';

  @override
  String get termHeatmapTitle => 'Nhóm ngành và chủ đề';

  @override
  String get termHeatmapBody =>
      'Ngành gom các công ty làm cùng một nghề. Chủ đề gom các mã cùng hưởng lợi từ một câu chuyện, có thể thuộc nhiều ngành. Số % là mức tăng giảm chung, mã giao dịch nhiều tính nặng hơn. Dòng dưới là số tiền giao dịch, số mã tăng và số mã giảm. Tăng mạnh và Giảm mạnh bỏ qua nhóm gần như không có giao dịch. Bấm vào ô để xem từng mã.';

  @override
  String get termPeTitle => 'P/E';

  @override
  String get termPeBody =>
      'Giá cổ phiếu gấp mấy lần lợi nhuận một năm. P/E bằng 10 nghĩa là bạn trả 10 đồng cho mỗi 1 đồng lãi một năm. Thấp thường là rẻ, nhưng cũng có thể vì công ty đang gặp khó. Nên so với công ty cùng ngành.';

  @override
  String get termPbTitle => 'P/B';

  @override
  String get termPbBody =>
      'Giá cổ phiếu gấp mấy lần tài sản ròng tính trên mỗi cổ phiếu (tài sản trừ nợ). Dưới 1 là giá thấp hơn giá trị sổ sách. Hay dùng cho ngân hàng.';

  @override
  String get termRoeTitle => 'ROE';

  @override
  String get termRoeBody =>
      'Mỗi 100 đồng vốn của cổ đông làm ra bao nhiêu đồng lãi một năm. ROE 20 % là lãi 20 đồng. Càng cao càng tốt, nhưng vay nợ nhiều cũng có thể đẩy số này lên.';

  @override
  String get termEpsTitle => 'EPS';

  @override
  String get termEpsBody =>
      'Lợi nhuận một năm chia cho mỗi cổ phiếu, tính bằng đồng. EPS tăng đều qua các năm cho thấy công ty làm ăn tốt lên.';

  @override
  String get termBvpsTitle => 'BVPS';

  @override
  String get termBvpsBody =>
      'Tài sản ròng của công ty chia cho mỗi cổ phiếu, tức giá trị theo sổ sách. Lấy giá chia cho BVPS thì ra P/B.';

  @override
  String get termMarketCapTitle => 'Vốn hóa';

  @override
  String get termMarketCapBody =>
      'Giá nhân với tổng số cổ phiếu, tức giá của cả công ty trên thị trường. Vốn hóa lớn thường ít biến động hơn. Giá mỗi cổ phiếu cao không có nghĩa là công ty lớn hơn.';

  @override
  String get termDividendTitle => 'Cổ tức và chia tách';

  @override
  String get termDividendBody =>
      'Cổ tức là phần lợi nhuận công ty chia cho người giữ cổ phiếu, bằng tiền hoặc thêm cổ phiếu. Vào ngày chốt quyền, giá thường được giảm tương ứng, nên giá tụt hôm đó chưa hẳn là tin xấu.';

  @override
  String get termSignalTitle => 'Tín hiệu kỹ thuật';

  @override
  String get termSignalBody =>
      'Nhận xét tự động từ giá gần đây. RSI từ 70 là mua quá nhiều, từ 30 trở xuống là bán quá nhiều. Giá nằm trên trung bình 20 phiên và đà đang lên là xu hướng tăng, ngược lại là giảm. Chỉ nói về quá khứ, không phải lời khuyên mua bán.';

  @override
  String get termForecastTitle => 'Dự báo giá';

  @override
  String get termForecastBody =>
      'Máy học từ giá cũ để đoán giá sau vài phiên. \"Tin cậy\" là mức máy tự chấm: 45 % nghĩa là chính nó cũng không chắc. Sai số ngang với việc đoán giá giữ nguyên, nên đừng mua bán chỉ vì con số này.';

  @override
  String get termRankingTitle => 'Xếp hạng bằng mô hình';

  @override
  String get termRankingBody =>
      'Máy chấm điểm các mã dễ mua bán rồi xếp từ cao xuống thấp. ▲ là yếu tố kéo điểm lên, ▼ là kéo xuống. DL là mạng nơ-ron, LightGBM là cây quyết định: hai cách khác nhau để chấm. Hạng cao vẫn có thể lỗ.';

  @override
  String get termPerformanceTitle => 'Lãi/năm, Sharpe, sụt sâu nhất';

  @override
  String get termPerformanceBody =>
      'Lãi/năm là mức lãi trung bình mỗi năm. Sụt sâu nhất là lần vốn giảm nhiều nhất từ đỉnh: −52 % nghĩa là có lúc 100 triệu chỉ còn 48 triệu. Sharpe đo lãi so với độ rủi ro: trên 1 là khá, gần 0 hoặc âm là không đáng.';

  @override
  String get termPracticeTitle => 'Tập trước khi dùng tiền thật';

  @override
  String get termPracticeBody =>
      'Đầu tư thử: quay về một ngày cũ, giả vờ mua rồi xem lãi lỗ. Danh mục ảo: ghi lệnh mua bán giả và theo dõi theo giá hiện tại. Backtest: thử một luật mua bán trên giá cũ. Cả ba đều không đụng tới tiền thật.';

  @override
  String get marketLive => 'Đang giao dịch';

  @override
  String get marketClosed => 'Ngoài giờ giao dịch';

  @override
  String get marketDisconnected => 'Mất kết nối';

  @override
  String get newsTitle => 'Tin tức';

  @override
  String get watchlistLists => 'Danh sách';

  @override
  String get loginSkip => 'Quay lại trang chủ';

  @override
  String get sessionEndedTitle => 'Phiên đăng nhập đã kết thúc';

  @override
  String get sessionEndedMessage =>
      'Đăng nhập để có thể sử dụng đầy đủ chức năng.';

  @override
  String get alertStatusActive => 'Đang bật';

  @override
  String get alertStatusPaused => 'Tạm dừng';

  @override
  String get alertStatusTriggered => 'Đã báo';

  @override
  String get digestTitle => 'Bản tin cuối phiên';

  @override
  String get digestTerms => 'Chỉ số, độ rộng, khối ngoại là gì?';

  @override
  String get digestMine => 'Mã của bạn';

  @override
  String get digestMineEmpty =>
      'Theo dõi một mã hoặc ghi giao dịch vào danh mục ảo, mã đó sẽ hiện ở đây.';

  @override
  String get digestTelegram => 'Gửi qua Telegram mỗi phiên';

  @override
  String get digestTelegramNote =>
      'Chiều mỗi ngày giao dịch, bạn nhận bản tin kèm các mã của mình.';

  @override
  String get digestTelegramUnlinked =>
      'Đã bật, nhưng tài khoản chưa liên kết Telegram nên chưa gửi được. Liên kết xong, kéo xuống để cập nhật.';

  @override
  String get digestLink => 'Liên kết Telegram';

  @override
  String get digestGuest =>
      'Đăng nhập để xem các mã của bạn trong phiên và nhận bản tin qua Telegram.';

  @override
  String get digestAiNote =>
      'AI viết từ số liệu của phiên, có thể sai. Không phải khuyến nghị đầu tư.';

  @override
  String get digestDataNote =>
      'Ghép tự động từ số liệu của phiên. Không phải khuyến nghị đầu tư.';

  @override
  String get reviewTitle => 'AI nhận xét danh mục';

  @override
  String get reviewIntro =>
      'Xem tiền đang dồn vào đâu, mã nào kéo lỗ và so với VNINDEX thế nào.';

  @override
  String get reviewAsk => 'Nhận xét danh mục';

  @override
  String get reviewNoComment =>
      'AI chưa viết được lời giải thích lúc này. Các điểm trên do app tự tính nên vẫn dùng được.';

  @override
  String get reviewNote =>
      'Lời nhận xét do AI viết và có thể sai. Không phải khuyến nghị đầu tư.';

  @override
  String reviewSingleStock(String symbol, String pct) {
    return '$symbol chiếm $pct % danh mục';
  }

  @override
  String reviewIndustry(String name, String pct) {
    return 'Ngành $name chiếm $pct % danh mục';
  }

  @override
  String reviewFewStocks(int count) {
    return 'Chỉ có $count mã, một mã giảm là ảnh hưởng cả danh mục';
  }

  @override
  String reviewSpreadOut(int count) {
    return 'Tiền đã chia ra $count ngành';
  }

  @override
  String reviewBiggestLoss(String symbol, String pct, String amount) {
    return '$symbol kéo lỗ nhiều nhất: −$pct %, tức $amount';
  }

  @override
  String reviewBiggestGain(String symbol, String pct, String amount) {
    return '$symbol lãi nhiều nhất: +$pct %, tức $amount';
  }

  @override
  String reviewBeatsIndex(String amount) {
    return 'Hơn $amount so với bỏ cùng số tiền theo VNINDEX';
  }

  @override
  String reviewTrailsIndex(String amount) {
    return 'Kém $amount so với bỏ cùng số tiền theo VNINDEX';
  }

  @override
  String reviewThinTrading(String symbol) {
    return '$symbol rất ít người mua bán, lúc cần có thể khó bán';
  }

  @override
  String get learnTitle => 'Lộ trình cho người mới';

  @override
  String get learnShort => 'Bài học';

  @override
  String get learnIntro =>
      'Sáu bài ngắn: đọc, trả lời hai câu hỏi rồi làm thử ngay trong app. Không dùng tiền thật.';

  @override
  String get learnAllDone =>
      'Bạn đã xong cả sáu bài. Cứ tập thêm với danh mục ảo trước khi dùng tiền thật.';

  @override
  String learnProgress(int done, int total) {
    return 'Đã xong $done/$total bài';
  }

  @override
  String learnLesson(int number) {
    return 'Bài $number';
  }

  @override
  String get learnHandbook => 'Mở sổ tay thuật ngữ';

  @override
  String get learnDone => 'Đã xong';

  @override
  String get learnTaskLeft => 'Còn phần làm thử';

  @override
  String get learnMinutes => 'Khoảng 3 phút';

  @override
  String get learnRead => 'Đọc';

  @override
  String get learnQuiz => 'Trả lời';

  @override
  String get learnTask => 'Làm thử';

  @override
  String get learnTaskGo => 'Làm ngay';

  @override
  String get learnTryAgain => 'Chưa đúng, thử chọn lại.';

  @override
  String get learnNext => 'Bài tiếp theo';

  @override
  String get learnFinish => 'Về danh sách bài';

  @override
  String get lessonBasicsTitle => 'Cổ phiếu và thị trường';

  @override
  String get lessonBasicsTask =>
      'Mở VNINDEX để xem hôm nay cả sàn HOSE tăng hay giảm.';

  @override
  String get lessonBasicsQ1 => 'Mua 100 cổ phiếu FPT nghĩa là gì?';

  @override
  String get lessonBasicsQ1Why =>
      'Đúng. Bạn là một trong các chủ của công ty, cùng hưởng khi công ty lãi và cùng chịu khi giá giảm.';

  @override
  String get lessonBasicsQ1A => 'Cho FPT vay tiền';

  @override
  String get lessonBasicsQ1B => 'Sở hữu một phần nhỏ của công ty FPT';

  @override
  String get lessonBasicsQ1C => 'Đặt mua sản phẩm của FPT';

  @override
  String get lessonBasicsQ2 => 'VNINDEX tăng 1 %. Điều nào đúng?';

  @override
  String get lessonBasicsQ2Why =>
      'Đúng. Chỉ số là con số chung, mã bạn giữ vẫn có thể giảm.';

  @override
  String get lessonBasicsQ2A => 'Mọi mã đều tăng 1 %';

  @override
  String get lessonBasicsQ2B => 'Ngày mai sẽ tăng tiếp';

  @override
  String get lessonBasicsQ2C => 'Sàn HOSE nhìn chung tăng, từng mã có thể khác';

  @override
  String get lessonPricesTitle => 'Đọc bảng giá';

  @override
  String get lessonPricesTask =>
      'Mở FPT, tìm giá trần, giá sàn và khối lượng của phiên.';

  @override
  String get lessonPricesQ1 =>
      'Một mã trên HOSE có giá tham chiếu 50.000 đ. Hôm nay giá cao nhất có thể khoảng bao nhiêu?';

  @override
  String get lessonPricesQ1Why =>
      'Đúng. HOSE cho phép tăng tối đa 7 %: 50.000 + 3.500.';

  @override
  String get lessonPricesQ1A => '53.500 đ';

  @override
  String get lessonPricesQ1B => '55.000 đ';

  @override
  String get lessonPricesQ1C => 'Không giới hạn';

  @override
  String get lessonPricesQ2 =>
      'Giá tăng mạnh nhưng chỉ khớp vài trăm cổ phiếu. Nên hiểu sao?';

  @override
  String get lessonPricesQ2Why =>
      'Đúng. Ít người mua bán thì một lệnh nhỏ cũng đẩy được giá, và lúc cần bán có thể không ai mua.';

  @override
  String get lessonPricesQ2A => 'Rất nhiều người đang muốn mua';

  @override
  String get lessonPricesQ2B => 'Chỉ vài người mua bán, giá này chưa đáng tin';

  @override
  String get lessonPricesQ2C => 'Công ty vừa lãi lớn';

  @override
  String get lessonChartTitle => 'Đọc biểu đồ nến';

  @override
  String get lessonChartTask =>
      'Mở biểu đồ VNM rồi chạm vào một cây nến để xem số của ngày đó.';

  @override
  String get lessonChartQ1 => 'Cây nến ngày màu xanh cho biết điều gì?';

  @override
  String get lessonChartQ1Why =>
      'Đúng. Màu nến chỉ kể lại chuyện trong ngày, không nói trước ngày mai.';

  @override
  String get lessonChartQ1A => 'Giá đóng cửa cao hơn giá mở cửa';

  @override
  String get lessonChartQ1B => 'Ngày mai giá sẽ tăng';

  @override
  String get lessonChartQ1C => 'Khối lượng hôm đó rất lớn';

  @override
  String get lessonChartQ2 =>
      'Nến có vạch mảnh rất dài phía trên. Trong ngày đã xảy ra chuyện gì?';

  @override
  String get lessonChartQ2Why =>
      'Đúng. Đầu vạch là giá cao nhất trong ngày, còn thân nến dừng ở giá đóng cửa thấp hơn.';

  @override
  String get lessonChartQ2A => 'Giá tăng liên tục đến cuối ngày';

  @override
  String get lessonChartQ2B => 'Không ai mua bán';

  @override
  String get lessonChartQ2C =>
      'Giá từng lên cao rồi tụt lại trước khi đóng cửa';

  @override
  String get lessonValueTitle => 'Công ty đắt hay rẻ';

  @override
  String get lessonValueTask =>
      'Hỏi trợ lý AI: \"P/E của FPT đang cao hay thấp?\"';

  @override
  String get lessonValueQ1 => 'P/E bằng 10 nghĩa là gì?';

  @override
  String get lessonValueQ1Why =>
      'Đúng. P/E so giá với lợi nhuận, nên hai mã giá khác nhau vẫn so được.';

  @override
  String get lessonValueQ1A => 'Công ty lãi 10 % mỗi năm';

  @override
  String get lessonValueQ1B => 'Trả 10 đồng cho mỗi 1 đồng lãi một năm';

  @override
  String get lessonValueQ1C => 'Giá sẽ tăng gấp 10 lần';

  @override
  String get lessonValueQ2 => 'Mã có P/E thấp hơn hẳn cùng ngành thì sao?';

  @override
  String get lessonValueQ2Why =>
      'Đúng. Con số thấp là lý do để tìm hiểu thêm, chưa phải kết luận.';

  @override
  String get lessonValueQ2A => 'Có thể rẻ, cũng có thể công ty đang gặp khó';

  @override
  String get lessonValueQ2B => 'Chắc chắn là món hời';

  @override
  String get lessonValueQ2C => 'Chắc chắn sắp phá sản';

  @override
  String get lessonRiskTitle => 'Giữ tiền trước đã';

  @override
  String get lessonRiskTask =>
      'Xem máy dự báo đúng được bao nhiêu lần để biết vì sao không nên tin hẳn.';

  @override
  String get lessonRiskQ1 => 'Cách nào giúp giảm rủi ro?';

  @override
  String get lessonRiskQ1Why =>
      'Đúng. Một mã giảm sâu thì phần còn lại đỡ cho bạn.';

  @override
  String get lessonRiskQ1A => 'Dồn tiền vào một mã chắc nhất';

  @override
  String get lessonRiskQ1B => 'Vay thêm để mua được nhiều hơn';

  @override
  String get lessonRiskQ1C => 'Chia tiền ra nhiều mã, nhiều ngành';

  @override
  String get lessonRiskQ2 =>
      'Nhóm chat hứa lãi chắc 30 % mỗi tháng. Bạn nghĩ gì?';

  @override
  String get lessonRiskQ2Why =>
      'Đúng. Lãi càng cao thì rủi ro càng lớn, không có ngoại lệ.';

  @override
  String get lessonRiskQ2A => 'Dấu hiệu lừa đảo: không ai biết chắc giá';

  @override
  String get lessonRiskQ2B => 'Cơ hội hiếm, vào sớm kẻo lỡ';

  @override
  String get lessonRiskQ2C => 'An toàn nếu nhóm đông người';

  @override
  String get lessonPracticeTitle => 'Tập mua bán';

  @override
  String get lessonPracticeTask =>
      'Ghi lần mua đầu tiên vào danh mục ảo. Có giao dịch thì bài này mới xong.';

  @override
  String get lessonPracticeQ1 =>
      'Mua một mã trong danh mục ảo thì mất bao nhiêu tiền thật?';

  @override
  String get lessonPracticeQ1Why =>
      'Đúng. Đây là mua bán giả lập, dùng để tập và xem mình phản ứng thế nào khi lỗ.';

  @override
  String get lessonPracticeQ1A => 'Đúng bằng giá cổ phiếu';

  @override
  String get lessonPracticeQ1B => 'Chỉ mất phí 0,15 %';

  @override
  String get lessonPracticeQ1C => 'Không mất đồng nào';

  @override
  String get lessonPracticeQ2 =>
      'Danh mục của bạn lãi 5 %, cùng lúc VNINDEX tăng 12 %. Nên hiểu sao?';

  @override
  String get lessonPracticeQ2Why =>
      'Đúng. So với VNINDEX mới biết lãi nhờ chọn mã hay nhờ cả thị trường cùng lên.';

  @override
  String get lessonPracticeQ2A => 'Bạn chọn mã rất giỏi';

  @override
  String get lessonPracticeQ2B => 'Lãi, nhưng kém mức chung của thị trường';

  @override
  String get lessonPracticeQ2C => 'VNINDEX bị tính sai';

  @override
  String calendarYearData(int year) {
    return 'Số liệu kinh tế quý IV và cả năm $year';
  }

  @override
  String calendarQuarterData(String quarter, int year) {
    return 'Số liệu kinh tế quý $quarter/$year';
  }

  @override
  String calendarMonthData(int month, int year) {
    return 'Số liệu kinh tế tháng $month/$year';
  }

  @override
  String get calendarIntro =>
      'Ngày Cục Thống kê công bố các số liệu dưới đây. Bấm vào từng nhóm để xem đủ, bấm vào từng dòng để xem con số.';

  @override
  String get calendarGrowth => 'Tăng trưởng kinh tế';

  @override
  String get calendarGrowthWhy =>
      'Nền kinh tế lớn lên nhanh hay chậm. Tăng nhanh thường có lợi cho doanh nghiệp.';

  @override
  String get calendarPrices => 'Giá cả và tỷ giá';

  @override
  String get calendarPricesWhy =>
      'Giá tăng nhanh có thể kéo lãi suất lên, khi đó chứng khoán thường kém hấp dẫn hơn.';

  @override
  String get calendarInvestment => 'Đầu tư và ngân sách';

  @override
  String get calendarInvestmentWhy =>
      'Tiền bỏ ra để xây dựng và mở rộng. Liên quan tới xây dựng, vật liệu, khu công nghiệp.';

  @override
  String get calendarJobs => 'Việc làm và dân số';

  @override
  String get calendarJobsWhy =>
      'Nhiều người có việc và thu nhập tăng thì sức mua thường tăng.';

  @override
  String get calendarTrade => 'Xuất nhập khẩu';

  @override
  String get calendarTradeWhy =>
      'Hàng bán ra và mua vào từ nước ngoài. Liên quan tới thủy sản, dệt may, gỗ, cảng biển.';

  @override
  String get calendarConsumption => 'Mua sắm và đi lại';

  @override
  String get calendarConsumptionWhy =>
      'Người dân chi tiêu nhiều hay ít. Liên quan tới bán lẻ, du lịch, hàng không.';

  @override
  String get calendarProduction => 'Sản xuất';

  @override
  String get calendarProductionWhy =>
      'Nhà máy và nông trại làm ra nhiều hay ít. Liên quan tới thép, điện, hóa chất, nông sản.';

  @override
  String get calendarOther => 'Số liệu khác';

  @override
  String get calendarOtherWhy => 'Các số liệu còn lại công bố cùng ngày.';

  @override
  String themeSource(String name) {
    return 'Theo $name';
  }

  @override
  String get themesTitle => 'Chủ đề thị trường';

  @override
  String get themeNew => 'Thêm chủ đề';

  @override
  String get themeEdit => 'Sửa chủ đề';

  @override
  String get themeName => 'Tên chủ đề';

  @override
  String get themeNameHint => 'Ví dụ: Khu công nghiệp';

  @override
  String get themeSourceName => 'Nguồn và thời điểm';

  @override
  String get themeSourceNameHint => 'Ví dụ: Mirae Asset, 7/2026';

  @override
  String get themeSourceLink => 'Đường dẫn bài gốc';

  @override
  String themeSymbols(int count) {
    return 'Các mã ($count), bấm vào mã để bỏ';
  }

  @override
  String get themeSymbolsHint => 'Gõ hoặc dán nhiều mã';

  @override
  String get themeAddSymbol => 'Thêm';

  @override
  String themeRemoveSymbol(String code) {
    return 'Bỏ mã $code';
  }

  @override
  String get themeDelete => 'Xóa chủ đề này';

  @override
  String themeDeleteTitle(String name) {
    return 'Xóa chủ đề \"$name\"?';
  }

  @override
  String get themeDeleteBody =>
      'Chủ đề sẽ biến mất với mọi người dùng. Các mã cổ phiếu không bị ảnh hưởng. Không thể hoàn tác.';

  @override
  String get economyTitle => 'Số liệu chính';

  @override
  String get economyUnit => 'So với cùng kỳ năm trước';

  @override
  String get economyThis => 'Kỳ này';

  @override
  String get economyPrevious => 'Kỳ trước';

  @override
  String get economyPending => 'Chưa công bố';

  @override
  String get economyNote =>
      'Số công bố lần đầu trong báo cáo của Cục Thống kê, có thể được điều chỉnh sau. Bấm vào từng dòng để xem câu gốc.';

  @override
  String economyQuote(String quote) {
    return 'Báo cáo viết: “$quote”';
  }

  @override
  String economyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'GDP': 'Tăng trưởng GDP (quý)',
      'CPI': 'Lạm phát (CPI)',
      'INDUSTRY': 'Sản xuất công nghiệp, từ đầu năm',
      'RETAIL': 'Bán lẻ và dịch vụ',
      'EXPORT': 'Xuất khẩu',
      'TRADE_BALANCE': 'Cán cân thương mại',
      'other': 'Số liệu khác',
    });
    return '$_temp0';
  }

  @override
  String economySurplus(String value) {
    return 'Dư $value tỷ USD';
  }

  @override
  String economyDeficit(String value) {
    return 'Thiếu $value tỷ USD';
  }

  @override
  String get examIntro =>
      'AI chỉ học dữ liệu đến hết năm 2025, rồi đoán từng phiên của năm 2026 mà nó chưa từng thấy. Dưới đây là kết quả chấm điểm.';

  @override
  String examHorizon(int count) {
    return 'Sau $count phiên';
  }

  @override
  String examHeadline(int hits) {
    return 'Đúng hướng $hits trên 100 lần';
  }

  @override
  String get examAi => 'AI';

  @override
  String get examAlwaysFlat => 'Lúc nào cũng nói “đi ngang”';

  @override
  String get examRandom => 'Đoán bừa';

  @override
  String examBasis(String count) {
    return 'Tính trên $count lần đoán. Phần này được chấm lại sau, không phải dự báo đã đưa ra từ trước.';
  }

  @override
  String get examCallsTitle => 'Khi AI nói, thực tế ra sao';

  @override
  String get examCallsNote => 'Mỗi thanh cho biết giá thật đã đi hướng nào.';

  @override
  String get examUp => 'Tăng';

  @override
  String get examFlat => 'Đi ngang';

  @override
  String get examDown => 'Giảm';

  @override
  String examCall(String said, int hits) {
    return 'AI nói “$said”: đúng $hits trên 100 lần';
  }

  @override
  String examCallDetail(int up, int flat, int down) {
    return 'Thực tế tăng $up%, đi ngang $flat%, giảm $down%';
  }

  @override
  String get examPriceTitle => 'Đoán mức giá';

  @override
  String examPrice(String ai, String naive) {
    return 'Giá AI đoán lệch trung bình $ai%. Nếu cứ lấy giá hôm nay làm dự báo thì lệch $naive%.';
  }

  @override
  String get examPriceSame =>
      'Hai cách ngang nhau: đừng dựa vào con số giá cụ thể mà AI đưa ra.';

  @override
  String get examPriceBetter => 'AI đoán giá sát hơn.';

  @override
  String get examPriceWorse => 'AI đoán giá kém hơn, không nên dựa vào.';

  @override
  String get examRankingTitle => 'Mua theo bảng xếp hạng AI thì sao';

  @override
  String examRanking(String ai, String index) {
    return 'Giả lập từ đầu năm 2026: danh mục AI chọn $ai, VNINDEX $index.';
  }

  @override
  String get examRankingNote =>
      'Đây là giả lập, không phải tiền thật. Kết quả cũ không bảo đảm cho tương lai.';

  @override
  String get examOpenRanking => 'Xem bảng xếp hạng ▸';

  @override
  String get accuracyBacktestTitle => 'Kết quả thử 2021–2025';

  @override
  String get econItemScreen => 'Chi tiết số liệu';

  @override
  String econItemPending(String date, String period) {
    return 'Kỳ này chưa có số, dự kiến công bố ngày $date. Bên dưới là số mới nhất đã có, của $period.';
  }

  @override
  String econItemReleased(String period, String date) {
    return 'Số liệu $period, công bố ngày $date';
  }

  @override
  String get econItemReport => 'Báo cáo viết';

  @override
  String get econItemNote =>
      'Dấu + hoặc − là mức tăng, giảm so với kỳ ghi ở đầu cột. Số “sơ bộ” và “ước tính” có thể được điều chỉnh sau. Nguồn: Cục Thống kê.';

  @override
  String get econItemNone =>
      'Báo cáo chung hằng tháng của Cục Thống kê không có số này. Số được công bố trong văn bản riêng nên app chưa lấy được.';

  @override
  String econItemOpen(String period) {
    return 'Mở báo cáo $period trên trang Cục Thống kê';
  }

  @override
  String econPeriodMonth(int month, String year) {
    return 'tháng $month/$year';
  }

  @override
  String econPeriodQuarter(String quarter, String year) {
    return 'quý $quarter/$year';
  }

  @override
  String devicesPlace(String place) {
    return 'Vị trí: $place (ước tính theo mạng)';
  }

  @override
  String get devicesNoPlace => 'Chưa rõ vị trí';

  @override
  String get plansTitle => 'Gói dịch vụ';

  @override
  String get planYours => 'Gói của bạn';

  @override
  String get planStaff => 'Quản trị, không giới hạn';

  @override
  String planUntil(String date) {
    return 'Dùng đến $date';
  }

  @override
  String planTrialUntil(String date) {
    return 'Dùng thử đến $date';
  }

  @override
  String planPending(String plan, String duration) {
    return 'Chờ thanh toán: $plan, $duration';
  }

  @override
  String get planInUse => 'Đang dùng';

  @override
  String get planSubscribe => 'Đăng ký';

  @override
  String get planRenew => 'Gia hạn';

  @override
  String planTryDays(int days) {
    return 'Dùng thử $days ngày';
  }

  @override
  String planTrialStarted(int days) {
    return 'Bạn được dùng thử $days ngày, bắt đầu từ bây giờ.';
  }

  @override
  String get planRequested =>
      'Đã gửi yêu cầu. Quản trị viên duyệt xong, bạn sẽ nhận email và gói chạy ngay.';

  @override
  String get planCancelled => 'Đã huỷ yêu cầu.';

  @override
  String get planPaymentNote =>
      'Thanh toán bằng chuyển khoản ngân hàng, tiền về là gói chạy ngay. Gia hạn sớm thì ngày còn lại được cộng dồn.';

  @override
  String get payTitle => 'Thanh toán';

  @override
  String payOpen(String amount) {
    return 'Thanh toán $amount';
  }

  @override
  String get payHint =>
      'Quét mã bằng app ngân hàng. Nếu app ở cùng điện thoại này, chụp màn hình rồi chọn ảnh, hoặc sao chép thông tin bên dưới.';

  @override
  String get payBank => 'Ngân hàng';

  @override
  String get payAccount => 'Số tài khoản';

  @override
  String get payHolder => 'Chủ tài khoản';

  @override
  String get payAmount => 'Số tiền';

  @override
  String get payContent => 'Nội dung';

  @override
  String payCopy(String field) {
    return 'Sao chép $field';
  }

  @override
  String get payWaiting =>
      'Đang chờ tiền về. Có thể đóng màn này, gói vẫn tự chạy.';

  @override
  String payShort(String paid, String left) {
    return 'Đã nhận $paid, còn thiếu $left.';
  }

  @override
  String payDone(String plan, String date) {
    return 'Đã nhận tiền. Gói $plan dùng được đến $date.';
  }

  @override
  String get payClosed =>
      'Đơn này đã đóng. Nếu bạn đã chuyển tiền, hãy liên hệ quản trị viên.';

  @override
  String get payQrFailed =>
      'Không tải được mã QR. Hãy chuyển theo thông tin bên dưới.';

  @override
  String get payCheck => 'Tôi đã chuyển tiền';

  @override
  String payCheckIn(String time) {
    return 'Bấm được sau $time';
  }

  @override
  String get payCheckAgain => 'Kiểm tra lại';

  @override
  String get payReported =>
      'Chưa thấy tiền về. Đã báo quản trị viên kiểm tra, bạn không cần chuyển lại.';

  @override
  String get planSeeAll => 'Xem các gói';

  @override
  String get planLimitTitle => 'Cần nâng gói';

  @override
  String get planSeeDetail => 'Xem chi tiết';

  @override
  String get planSeeTerms => 'Xem các thời hạn';

  @override
  String get planFree => 'Miễn phí';

  @override
  String planFromPerDay(String price) {
    return 'Chỉ từ $price/ngày';
  }

  @override
  String planPerDay(String price) {
    return '$price/ngày';
  }

  @override
  String get planChooseTerm => 'Chọn thời hạn';

  @override
  String planSaving(int percent) {
    return 'Rẻ hơn $percent% mỗi ngày';
  }

  @override
  String get planNotSold => 'Gói này hiện chưa bán';

  @override
  String planMonths(int count) {
    return '$count tháng';
  }

  @override
  String planYears(int count) {
    return '$count năm';
  }

  @override
  String planDays(int count) {
    return '$count ngày';
  }

  @override
  String get planUnlimited => 'Không giới hạn';

  @override
  String get planHistoryAll => 'Toàn bộ';

  @override
  String get planLimitHistory => 'Lịch sử giá';

  @override
  String get planLimitIndicators => 'Chỉ báo cùng lúc';

  @override
  String get planLimitWatchlist => 'Mã theo dõi';

  @override
  String get planLimitAlerts => 'Cảnh báo đang bật';

  @override
  String get planLimitRepeat => 'Báo lại sau';

  @override
  String get planLimitAssistant => 'Hỏi AI mỗi ngày';

  @override
  String get planFeatureRanking => 'Xếp hạng cổ phiếu';

  @override
  String get planFeatureForecast => 'Dự báo giá';

  @override
  String get planFeatureBacktest => 'Kiểm thử chiến lược';

  @override
  String get alertRepeat => 'Báo lại nếu điều kiện vẫn đúng';

  @override
  String get alertRepeatOnce => 'Một lần';

  @override
  String alertRepeatHours(int hours) {
    return '$hours giờ';
  }

  @override
  String alertRepeatsEvery(int hours) {
    return 'báo lại sau $hours giờ';
  }
}
