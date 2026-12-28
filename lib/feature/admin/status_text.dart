import 'package:byte_trading_mobile/feature/admin/sync/sync_repository.dart';

/// Chữ hiển thị cho trạng thái tài khoản và nhóm quyền.
String accountStatusText(String status) => switch (status.toUpperCase()) {
  'ACTIVE' => 'Hoạt động',
  'LOCK' => 'Đã khóa',
  'EXPIRED' => 'Hết hạn',
  final other => other,
};

/// Chữ hiển thị cho trạng thái một lượt đồng bộ.
String syncStatusText(String status) => switch (status.toUpperCase()) {
  'SUCCESS' || 'SUCCEEDED' || 'COMPLETED' || 'DONE' => 'Xong',
  'RUNNING' || 'IN_PROGRESS' || 'STARTED' => 'Đang chạy',
  'STOPPED' || 'CANCELLED' => 'Đã dừng',
  'STOP_REQUESTED' => 'Đang dừng',
  'PARTIAL' => 'Thiếu một phần',
  'SKIPPED' => 'Bỏ qua',
  'FAILED' || 'ERROR' => 'Lỗi',
  'IDLE' => 'Chưa chạy',
  final other => other,
};

String syncTriggerText(String? trigger) => switch (trigger?.toUpperCase()) {
  'MANUAL' => 'Chạy tay',
  'SCHEDULED' => 'Tự động',
  null => '—',
  final other => other,
};

String syncJobText(String? code) =>
    SyncJobType.tryParse(code)?.label ?? code ?? '';
