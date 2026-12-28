/// Tên tiếng Việt của mã quyền, xếp theo nhóm việc. Đây là quyền quản trị; những gì
/// khách được dùng nằm ở gói dịch vụ, không phải ở đây.
const permissionSections = <String, Map<String, String>>{
  'Tài khoản': {
    'IAM_USER_READ': 'Xem tài khoản',
    'IAM_USER_UPDATE': 'Sửa, khoá tài khoản',
  },
  'Nhóm quyền': {
    'IAM_PERMISSION_READ': 'Xem nhóm quyền',
    'IAM_PERMISSION_CREATE': 'Tạo nhóm quyền',
    'IAM_PERMISSION_UPDATE': 'Sửa, khoá nhóm quyền',
    'IAM_PERMISSION_DELETE': 'Xoá nhóm quyền',
  },
  'Gói dịch vụ': {
    'PLAN_CATALOG_UPDATE': 'Tạo, sửa gói và giá',
    'PLAN_SUBSCRIPTION_UPDATE': 'Duyệt đăng ký, tặng gói',
  },
  'Dữ liệu thị trường': {
    'MARKET_SYNC_READ': 'Xem tình trạng đồng bộ',
    'MARKET_SYNC_EXECUTE': 'Chạy, dừng đồng bộ',
    'MARKET_THEME_MANAGE': 'Sửa nhóm cổ phiếu chủ đề',
  },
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
