import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> requests;
  late DateTime now;
  late AuthRepository repo;

  setUp(() {
    requests = [];
    now = DateTime(2026);
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            requests.add(o.path);
            h.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: o,
                statusCode: 202,
                data: {'verifyDeviceToken': 'token${requests.length}'},
              ),
            );
          },
        ),
      );
    repo = AuthRepository(dio, now: () => now);
  });

  Future<String> login([String password = 'pw']) async => (await repo.login(
    identifier: 'a',
    password: password,
  ) as LoginDeviceOtpRequired).verifyDeviceToken;

  test('login again within cooldown reuses the sent code', () async {
    expect(await login(), 'token1');
    now = now.add(const Duration(seconds: 20));
    expect(await login(), 'token1');
    expect(repo.deviceCooldownLeft('token1'), const Duration(seconds: 40));
    expect(requests, hasLength(1));

    // Sai mật khẩu thì không được dùng lại mã.
    expect(await login('other'), 'token2');

    now = now.add(const Duration(seconds: 60));
    expect(await login('other'), 'token3');
  });

  test('register again within cooldown does not call the server', () async {
    Future<void> register() =>
        repo.register(username: 'u', email: 'u@x.test', password: 'pw');
    await register();
    await register();
    expect(requests, hasLength(1));
    now = now.add(const Duration(seconds: 60));
    await register();
    expect(requests, hasLength(2));
  });
}
