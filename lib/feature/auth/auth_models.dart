import 'package:equatable/equatable.dart';

class AuthenticatedSession extends Equatable {
  const AuthenticatedSession({
    required this.userId,
    required this.username,
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenTtl,
    required this.refreshTokenTtl,
  });

  final String userId;
  final String username;
  final String accessToken;
  final String refreshToken;
  final int accessTokenTtl;
  final int refreshTokenTtl;

  factory AuthenticatedSession.fromJson(Map<String, dynamic> json) {
    return AuthenticatedSession(
      userId: json['userId']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      accessTokenTtl: (json['accessTokenTtl'] as num?)?.toInt() ?? 0,
      refreshTokenTtl: (json['refreshTokenTtl'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    username,
    accessToken,
    refreshToken,
    accessTokenTtl,
    refreshTokenTtl,
  ];
}

class AccountOption extends Equatable {
  const AccountOption({
    required this.userId,
    required this.username,
    required this.email,
  });

  final String userId;
  final String username;
  final String email;

  factory AccountOption.fromJson(Map<String, dynamic> json) {
    return AccountOption(
      userId: json['userId']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [userId, username, email];
}

sealed class LoginOutcome extends Equatable {
  const LoginOutcome();
}

class LoginAuthenticated extends LoginOutcome {
  const LoginAuthenticated(this.session);
  final AuthenticatedSession session;

  @override
  List<Object?> get props => [session];
}

class LoginDeviceOtpRequired extends LoginOutcome {
  const LoginDeviceOtpRequired({
    required this.deviceId,
    required this.verifyDeviceToken,
  });

  final String deviceId;
  final String verifyDeviceToken;

  @override
  List<Object?> get props => [deviceId, verifyDeviceToken];
}

class LoginAccountSelectionRequired extends LoginOutcome {
  const LoginAccountSelectionRequired({
    required this.challengeToken,
    required this.accountOptions,
    this.expiresAt,
  });

  final String challengeToken;
  final List<AccountOption> accountOptions;
  final String? expiresAt;

  @override
  List<Object?> get props => [challengeToken, accountOptions, expiresAt];
}
