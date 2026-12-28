import 'dart:convert';

import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthSessionState extends Equatable {
  const AuthSessionState({this.status = AuthStatus.unknown, this.user});

  final AuthStatus status;
  final UserProfile? user;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  @override
  List<Object?> get props => [status, user];
}

class AuthSessionCubit extends Cubit<AuthSessionState> {
  AuthSessionCubit({required this._tokenStore, required this._dio})
    : super(const AuthSessionState());

  final TokenStore _tokenStore;
  final Dio _dio;

  Future<void> bootstrap() async {
    final token = await _tokenStore.readAccessToken();
    if (token == null || token.isEmpty) {
      emit(const AuthSessionState(status: AuthStatus.unauthenticated));
      return;
    }
    await refreshProfile();
  }

  Future<void> refreshProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.userMe,
      );
      final data = response.data;
      if (data == null) {
        await forceLogout();
        return;
      }
      await _tokenStore.saveProfile(jsonEncode(data));
      _emitUser(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await forceLogout();
      } else {
        await _restoreCachedSession();
      }
    } catch (_) {
      await _restoreCachedSession();
    }
  }

  void _emitUser(Map<String, dynamic> data) {
    if (isClosed) return;
    emit(
      AuthSessionState(
        status: AuthStatus.authenticated,
        user: UserProfile.fromJson(data),
      ),
    );
  }

  /// Mất mạng hay server lỗi không có nghĩa là hết phiên.
  Future<void> _restoreCachedSession() async {
    final cached = await _tokenStore.readProfile();
    // Refresh bị từ chối thì token và hồ sơ đã bị xoá trước đó.
    if (cached != null && await _tokenStore.readAccessToken() != null) {
      _emitUser(jsonDecode(cached) as Map<String, dynamic>);
    } else if (!isClosed) {
      emit(const AuthSessionState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> onAuthenticated({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _tokenStore.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await refreshProfile();
  }

  /// Đăng xuất mọi máy mà máy chủ không nhận được thì trả về sai và giữ nguyên
  /// phiên, để người dùng không tưởng nhầm các máy khác đã bị đăng xuất.
  Future<bool> logout({bool allDevices = false}) async {
    try {
      await _dio.post<void>(
        allDevices ? ApiEndpoints.logoutAll : ApiEndpoints.logout,
      );
    } catch (_) {
      if (allDevices) return false;
      // Clear local session regardless of network outcome.
    }
    await forceLogout();
    return true;
  }

  Future<void> forceLogout() async {
    await _tokenStore.clear();
    if (!isClosed) {
      emit(const AuthSessionState(status: AuthStatus.unauthenticated));
    }
  }
}
