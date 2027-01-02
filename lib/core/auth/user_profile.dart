import 'package:equatable/equatable.dart';

class UserPermissionGroupRef extends Equatable {
  const UserPermissionGroupRef({
    required this.id,
    required this.name,
    this.parentId,
    this.status,
    this.version,
    this.startsAt,
    this.expiresAt,
    this.ancestors = const [],
  });

  final String id;
  final String name;
  final String? parentId;
  final String? status;
  final int? version;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final List<String> ancestors;

  factory UserPermissionGroupRef.fromJson(Map<String, dynamic> json) {
    return UserPermissionGroupRef(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      parentId: json['parentId']?.toString(),
      status: json['status']?.toString(),
      version: (json['version'] as num?)?.toInt(),
      startsAt: _parseDateTime(json['startsAt']),
      expiresAt: _parseDateTime(json['expiresAt']),
      ancestors:
          ((json['ancestors'] ?? json['ancestorIds']) as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  @override
  List<Object?> get props => [id, name, parentId, status, version, ancestors];
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.status,
    this.version,
    this.permissionGroups = const [],
    this.permissionGroupIds = const {},
    this.permissions = const {},
  });

  final String id;
  final String username;
  final String email;
  final String status;
  final int? version;
  final List<UserPermissionGroupRef> permissionGroups;
  final Set<String> permissionGroupIds;
  final Set<String> permissions;

  bool hasPerm(String code) => permissions.contains(code);

  bool get canAccessSync => hasPerm('MARKET_SYNC_READ');
  bool get canExecuteSync => hasPerm('MARKET_SYNC_EXECUTE');
  bool get canStopSync => hasPerm('MARKET_SYNC_STOP');
  bool get canReadMl => hasPerm('MARKET_ML_READ');
  bool get canExecuteMl => hasPerm('MARKET_ML_EXECUTE');
  bool get canReadSystem => hasPerm('MARKET_SYSTEM_READ');

  bool get canAccessIamUsers => hasPerm('IAM_USER_READ');
  bool get canUpdateIamUsers => hasPerm('IAM_USER_UPDATE');
  bool get canLockIamUsers => hasPerm('IAM_USER_LOCK');
  bool get canAssignIamUsers => hasPerm('IAM_USER_ASSIGN');

  bool get canAccessIamGroups => hasPerm('IAM_PERMISSION_READ');
  bool get canCreateIamGroups => hasPerm('IAM_PERMISSION_CREATE');
  bool get canUpdateIamGroups => hasPerm('IAM_PERMISSION_UPDATE');
  bool get canLockIamGroups => hasPerm('IAM_PERMISSION_LOCK');
  bool get canDeleteIamGroups => hasPerm('IAM_PERMISSION_DELETE');

  bool get canCreateThemes => hasPerm('MARKET_THEME_CREATE');
  bool get canUpdateThemes => hasPerm('MARKET_THEME_UPDATE');
  bool get canDeleteThemes => hasPerm('MARKET_THEME_DELETE');
  bool get canManageThemes =>
      canCreateThemes || canUpdateThemes || canDeleteThemes;

  bool get canAccessPlans => permissions.any((p) => p.startsWith('PLAN_'));

  bool get canAccessAdmin =>
      canAccessPlans ||
      canAccessSync ||
      canReadSystem ||
      canAccessIamUsers ||
      canAccessIamGroups ||
      canManageThemes;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawGroups = (json['permissionGroups'] as List?) ?? const [];
    final rawGroupIds = (json['permissionGroupIds'] as List?) ?? const [];
    final rawPerms = (json['permissions'] as List?) ?? const [];
    return UserProfile(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      version: (json['version'] as num?)?.toInt(),
      permissionGroups: rawGroups
          .whereType<Map>()
          .map(
            (e) =>
                UserPermissionGroupRef.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      permissionGroupIds: rawGroupIds.map((e) => e.toString()).toSet(),
      permissions: rawPerms.map((e) => e.toString()).toSet(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    username,
    email,
    status,
    version,
    permissionGroups,
    permissionGroupIds,
    permissions,
  ];
}
