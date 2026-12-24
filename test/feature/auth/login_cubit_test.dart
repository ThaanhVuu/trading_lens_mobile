import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepo extends AuthRepository {
  _FakeAuthRepo(this.nextOutcome) : super(Dio());
  final LoginOutcome nextOutcome;

  @override
  Future<LoginOutcome> login({
    required String identifier,
    required String password,
  }) async => nextOutcome;
}

class _FakeSessionCubit extends AuthSessionCubit {
  _FakeSessionCubit()
    : super(tokenStore: TokenStore(InMemoryKvStore()), dio: Dio());
  bool authedCalled = false;

  @override
  Future<void> onAuthenticated({
    required String accessToken,
    required String refreshToken,
  }) async {
    authedCalled = true;
  }
}

void main() {
  test('LoginCubit accepts plain username and handles Authenticated', () async {
    final session = _FakeSessionCubit();
    final cubit = LoginCubit(
      _FakeAuthRepo(
        const LoginAuthenticated(
          AuthenticatedSession(
            userId: 'u1',
            username: 'admin',
            accessToken: 'at',
            refreshToken: 'rt',
            accessTokenTtl: 1800,
            refreshTokenTtl: 3600,
          ),
        ),
      ),
      session,
    );

    cubit.emailChanged('admin');
    cubit.passwordChanged('secret');
    await cubit.submit();

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.outcome, isA<LoginAuthenticated>());
    expect(session.authedCalled, isTrue);
  });

  test('LoginCubit handles 202 OtpDeviceVerification', () async {
    final cubit = LoginCubit(
      _FakeAuthRepo(
        const LoginDeviceOtpRequired(deviceId: 'd1', verifyDeviceToken: 'tok'),
      ),
      _FakeSessionCubit(),
    );
    cubit.emailChanged('user@example.com');
    cubit.passwordChanged('secret');
    await cubit.submit();

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.outcome, isA<LoginDeviceOtpRequired>());
  });

  test('LoginCubit handles 409 SelectionRequired', () async {
    final cubit = LoginCubit(
      _FakeAuthRepo(
        const LoginAccountSelectionRequired(
          challengeToken: 'c1',
          accountOptions: [
            AccountOption(userId: 'u1', username: 'a1', email: 'a@b.com'),
          ],
        ),
      ),
      _FakeSessionCubit(),
    );
    cubit.emailChanged('a@b.com');
    cubit.passwordChanged('secret');
    await cubit.submit();

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.outcome, isA<LoginAccountSelectionRequired>());
  });
}
