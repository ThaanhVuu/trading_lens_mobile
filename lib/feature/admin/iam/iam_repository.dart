import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/http/page_result.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

class PermissionItem extends Equatable {
  const PermissionItem({required this.code, this.resource});

  final String code;
  final String? resource;

  factory PermissionItem.fromJson(Object? raw) {
    if (raw is Map) {
      return PermissionItem(
        code: raw['code']?.toString() ?? '',
        resource: raw['resource']?.toString(),
      );
    }
    return PermissionItem(code: raw?.toString() ?? '');
  }

  @override
  List<Object?> get props => [code, resource];
}

class PermissionGroupItem extends Equatable {
  const PermissionGroupItem({
    required this.id,
    required this.name,
    this.parentId,
    this.status,
    this.version,
    this.startsAt,
    this.expiresAt,
    this.ancestors = const [],
    this.permissions = const [],
  });

  final String id;
  final String name;
  final String? parentId;
  final String? status;
  final int? version;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final List<String> ancestors;
  final List<PermissionItem> permissions;

  bool get isActive => (status ?? 'ACTIVE').toUpperCase() == 'ACTIVE';

  /// Nhóm hết hạn không phải nhóm bị khoá: mở khoá không làm nó hoạt động lại.
  bool get isLocked => status?.toUpperCase() == 'LOCK';

  Set<String> get permissionCodes =>
      permissions.map((e) => e.code).where((e) => e.isNotEmpty).toSet();

  factory PermissionGroupItem.fromJson(Map<String, dynamic> json) {
    final rawAncestors = (json['ancestors'] ?? json['ancestorIds']) as List?;
    final rawPerms = (json['permissions'] as List?) ?? const [];
    return PermissionGroupItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      parentId: json['parentId']?.toString(),
      status: json['status']?.toString(),
      version: (json['version'] as num?)?.toInt(),
      startsAt: _parseDateTime(json['startsAt']),
      expiresAt: _parseDateTime(json['expiresAt']),
      ancestors: rawAncestors?.map((e) => e.toString()).toList() ?? const [],
      permissions: rawPerms
          .map(PermissionItem.fromJson)
          .where((e) => e.code.isNotEmpty)
          .toList(),
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    parentId,
    status,
    version,
    startsAt,
    expiresAt,
    ancestors,
    permissions,
  ];
}

class ManagedUserSummary extends Equatable {
  const ManagedUserSummary({
    required this.id,
    required this.username,
    required this.email,
    required this.status,
    this.permissionGroupIds = const {},
    this.version,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String username;
  final String email;
  final String status;
  final Set<String> permissionGroupIds;
  final int? version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory ManagedUserSummary.fromJson(Map<String, dynamic> json) {
    final rawIds = (json['permissionGroupIds'] as List?) ?? const [];
    return ManagedUserSummary(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      permissionGroupIds: rawIds.map((e) => e.toString()).toSet(),
      version: (json['version'] as num?)?.toInt(),
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw == null) return null;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    username,
    email,
    status,
    permissionGroupIds,
    version,
    createdAt,
    updatedAt,
  ];
}

class ManagedUserDetail extends Equatable {
  const ManagedUserDetail({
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

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory ManagedUserDetail.fromJson(Map<String, dynamic> json) {
    final rawGroups = (json['permissionGroups'] as List?) ?? const [];
    final rawGroupIds = (json['permissionGroupIds'] as List?) ?? const [];
    final rawPerms =
        (json['permissions'] ?? json['permission']) as List? ?? const [];
    return ManagedUserDetail(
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

class IamRepository {
  IamRepository(this._dio);

  final Dio _dio;

  Future<PageResult<PermissionGroupItem>> listPermissionGroups({
    String? name,
    int page = 0,
    int size = 100,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.permissionGroups,
        queryParameters: {
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
          'page': page,
          'size': size,
        },
      );
      return PageResult.fromJson(
        response.data ?? const {},
        PermissionGroupItem.fromJson,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<PermissionItem>> getPermissionsCatalog() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        ApiEndpoints.permissionsCatalog,
      );
      final raw = response.data ?? const [];
      return raw
          .map(PermissionItem.fromJson)
          .where((e) => e.code.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PermissionGroupItem> getGroupById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.permissionGroupById(id),
      );
      return PermissionGroupItem.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> createGroup({
    required String name,
    required String parentId,
    required List<String> permissions,
    DateTime? startsAt,
    DateTime? expiresAt,
    String status = 'ACTIVE',
  }) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.permissionGroups,
        data: {
          'name': name,
          'parentId': parentId,
          'permissions': permissions,
          'startsAt': startsAt?.toUtc().toIso8601String(),
          'expiresAt': expiresAt?.toUtc().toIso8601String(),
          'status': status,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> updateGroup({
    required String id,
    required String name,
    required List<String> permissions,
    DateTime? startsAt,
    DateTime? expiresAt,
    required String status,
    int? version,
  }) async {
    try {
      await _dio.put<void>(
        ApiEndpoints.permissionGroupById(id),
        data: {
          'name': name,
          'permissions': permissions,
          'startsAt': startsAt?.toUtc().toIso8601String(),
          'expiresAt': expiresAt?.toUtc().toIso8601String(),
          'status': status,
          'version': version,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> updateGroupStatus({
    required String id,
    required String status,
    int? version,
  }) async {
    try {
      await _dio.patch<void>(
        ApiEndpoints.permissionGroupStatus(id),
        data: {'status': status, 'version': version},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteGroup({required String id, int? version}) async {
    try {
      await _dio.delete<void>(
        ApiEndpoints.permissionGroupById(id),
        queryParameters: {'version': ?version},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PageResult<ManagedUserSummary>> listUsers({
    String? keyword,
    String? status,
    String? permissionGroupId,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final normalizedStatus =
          (status == null || status.isEmpty || status == 'ALL') ? null : status;
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.users,
        queryParameters: {
          if (keyword != null && keyword.trim().isNotEmpty)
            'keyword': keyword.trim(),
          'status': ?normalizedStatus,
          if (permissionGroupId != null && permissionGroupId.isNotEmpty)
            'permissionGroupId': permissionGroupId,
          'page': page,
          'size': size,
        },
      );
      return PageResult.fromJson(
        response.data ?? const {},
        ManagedUserSummary.fromJson,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ManagedUserDetail> getUserById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.userById(id),
      );
      return ManagedUserDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> updateUser({
    required String id,
    String? newEmail,
    List<String>? newPermissionGroupIds,
    String? newStatus,
    int? version,
  }) async {
    try {
      await _dio.put<void>(
        ApiEndpoints.userById(id),
        data: {
          'newEmail': newEmail,
          'newPermissionGroupIds': newPermissionGroupIds,
          'newStatus': newStatus,
          'version': version,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> updateUserStatus({
    required String id,
    required String status,
    int? version,
  }) async {
    try {
      await _dio.patch<void>(
        ApiEndpoints.userStatus(id),
        data: {'status': status, 'version': version},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> updateUserPermissionGroups({
    required String id,
    required List<String> permissionGroupIds,
    int? version,
  }) async {
    try {
      await _dio.put<void>(
        ApiEndpoints.userPermissionGroups(id),
        data: {'permissionGroupIds': permissionGroupIds, 'version': version},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
