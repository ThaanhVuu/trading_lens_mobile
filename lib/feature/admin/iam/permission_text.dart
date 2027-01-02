/// Tên tiếng Việt của mã quyền, xếp theo nhóm việc. Đây là quyền quản trị; những gì
/// khách được dùng nằm ở gói dịch vụ, không phải ở đây.
const permissionSections = <String, Map<String, String>>{
  'Tài khoản': {
    'IAM_USER_READ': 'Xem tài khoản',
    'IAM_USER_UPDATE': 'Sửa email',
    'IAM_USER_ASSIGN': 'Gán nhóm quyền',
    'IAM_USER_LOCK': 'Khoá, mở khoá tài khoản',
  },
  'Nhóm quyền': {
    'IAM_PERMISSION_READ': 'Xem nhóm quyền',
    'IAM_PERMISSION_CREATE': 'Tạo nhóm quyền',
    'IAM_PERMISSION_UPDATE': 'Sửa nhóm quyền',
    'IAM_PERMISSION_LOCK': 'Khoá, mở khoá nhóm quyền',
    'IAM_PERMISSION_DELETE': 'Xoá nhóm quyền',
  },
  'Gói dịch vụ': {
    'PLAN_CATALOG_READ': 'Xem mọi gói',
    'PLAN_CATALOG_CREATE': 'Tạo gói',
    'PLAN_CATALOG_UPDATE': 'Sửa gói và giá',
    'PLAN_CATALOG_DELETE': 'Xoá gói',
    'PLAN_CATALOG_DESIGN': 'Nhờ AI thiết kế thẻ',
  },
  'Đăng ký gói': {
    'PLAN_SUBSCRIPTION_READ': 'Xem đăng ký',
    'PLAN_SUBSCRIPTION_APPROVE': 'Duyệt đăng ký',
    'PLAN_SUBSCRIPTION_REJECT': 'Từ chối đăng ký',
    'PLAN_SUBSCRIPTION_GRANT': 'Tặng gói',
    'PLAN_SUBSCRIPTION_END': 'Kết thúc gói sớm',
  },
  'Tiền chuyển khoản': {
    'PLAN_PAYMENT_READ': 'Xem tiền cần xử lý',
    'PLAN_PAYMENT_ASSIGN': 'Gán tiền cho đơn',
    'PLAN_PAYMENT_HANDLE': 'Đánh dấu đã xử lý',
  },
  'Đồng bộ dữ liệu': {
    'MARKET_SYNC_READ': 'Xem tình trạng đồng bộ',
    'MARKET_SYNC_EXECUTE': 'Chạy đồng bộ',
    'MARKET_SYNC_STOP': 'Dừng đồng bộ',
  },
  'Mô hình dự báo': {
    'MARKET_ML_READ': 'Xem lượt chạy mô hình',
    'MARKET_ML_EXECUTE': 'Chạy mô hình',
  },
  'Chủ đề cổ phiếu': {
    'MARKET_THEME_CREATE': 'Tạo chủ đề',
    'MARKET_THEME_UPDATE': 'Sửa chủ đề',
    'MARKET_THEME_DELETE': 'Xoá chủ đề',
  },
  'Máy chủ': {'MARKET_SYSTEM_READ': 'Xem tình trạng máy chủ'},
};

const _others = 'Khác';

/// Quyền mới chưa kịp đặt tên thì hiện nguyên mã.
String permissionLabel(String code) {
  for (final section in permissionSections.values) {
    if (section[code] case final label?) return label;
  }
  return code;
}

/// Chia [codes] theo nhóm, giữ thứ tự khai báo, bỏ nhóm trống.
Map<String, List<String>> groupPermissions(Iterable<String> codes) {
  final left = codes.toSet();
  final result = <String, List<String>>{};
  for (final MapEntry(:key, :value) in permissionSections.entries) {
    final found = value.keys.where(left.remove).toList();
    if (found.isNotEmpty) result[key] = found;
  }
  if (left.isNotEmpty) result[_others] = left.toList()..sort();
  return result;
}

/// Quyền xem đi kèm một thao tác: không xem được thì cũng không có chỗ để bấm.
String _readOf(String code) =>
    '${code.substring(0, code.lastIndexOf('_') + 1)}READ';

/// Bật hoặc tắt [code] trong [selected]. Bật một thao tác thì bật luôn quyền xem
/// (nếu có trong [available]), tắt quyền xem thì tắt luôn các thao tác của nó.
void togglePermission(
  Set<String> selected,
  String code,
  Iterable<String> available,
) {
  final read = _readOf(code);
  if (selected.remove(code)) {
    if (code == read) selected.removeWhere((c) => _readOf(c) == read);
    return;
  }
  selected.add(code);
  if (available.contains(read)) selected.add(read);
}
