import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/dpop_signer.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_client.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_cubit.dart';
import 'package:byte_trading_mobile/feature/auth/login/login_screen.dart';
import 'package:byte_trading_mobile/feature/auth/register/register_screen.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_dialog.dart';
import 'package:byte_trading_mobile/feature/auth/select_account/select_account_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

Future<LoginOutcome> _unused() => throw UnimplementedError();

void main() {
  test('API language follows changes without recreating Dio', () async {
    var language = 'vi';
    final kv = InMemoryKvStore();
    final dio = ApiClient.create(
      languageCode: () => language,
      deviceId: 'test',
      tokenStore: TokenStore(kv),
      dpopSigner: DpopSigner(kv),
      onSessionExpired: () async {},
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          h.resolve(
            Response(requestOptions: o, data: o.headers['Accept-Language']),
          );
        },
      ),
    );
    for (language in ['vi', 'en']) {
      expect((await dio.get('/test')).data, language);
    }
  });

  for (final lang in ['vi', 'en']) {
    final locale = Locale(lang);
    final l10n = lookupAppLocalizations(locale);
    for (final (screen, status, code) in [
      ('login', 401, 'auth.invalid_credentials'),
      ('login', 429, 'common.too_many_requests'),
      ('select', 400, 'auth.selection_invalid'),
      ('register', 400, 'user.username_invalid'),
      ('register', 429, 'common.too_many_requests'),
      ('register', 409, 'user.email_existed'),
      ('register', 409, 'user.username_existed'),
      ('register', 400, 'user.email_invalid'),
      ('register', 400, 'user.password_invalid'),
      ('confirm', 400, 'auth.otp_expired'),
      ('confirm', 400, 'auth.otp_invalid'),
      ('device', 400, 'auth.otp_invalid'),
      ('device', 400, 'auth.otp_expired'),
      ('device', 400, 'auth.otp_format'),
      ('device', 400, 'auth.dpop_proof_required'),
      ('device', 429, 'auth.otp_attempts_exceeded'),
    ]) {
      testWidgets('$lang $screen $code', (tester) async {
        final dio = Dio();
        var requests = 0;
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              requests++;
              h.reject(
                DioException(
                  type: DioExceptionType.badResponse,
                  requestOptions: o,
                  response: Response<Map<String, dynamic>>(
                    requestOptions: o,
                    statusCode: status,
                    data: {
                      'errors': [
                        {'code': code, 'message': 'raw server message'},
                      ],
                    },
                  ),
                ),
              );
            },
          ),
        );
        final repo = AuthRepository(dio);
        getIt.registerSingleton<AuthRepository>(repo);
        addTearDown(() => getIt.reset());
        final session = AuthSessionCubit(
          tokenStore: TokenStore(InMemoryKvStore()),
          dio: dio,
        );
        addTearDown(session.close);
        final (page, fields, button) = switch (screen) {
          'login' => (
            BlocProvider(
              create: (_) => LoginCubit(repo, session),
              child: const LoginScreen(),
            ),
            ['test', 'wrong'],
            l10n.loginTextButton,
          ),
          'select' => (
            const SelectAccountScreen(
              relogin: _unused,
              challenge: LoginAccountSelectionRequired(
                challengeToken: 'test',
                accountOptions: [
                  AccountOption(
                    userId: '1',
                    username: 'user',
                    email: 'user@example.test',
                  ),
                ],
              ),
            ),
            <String>[],
            'user',
          ),
          'register' => (
            const RegisterScreen(),
            ['test', 'test@example.test', 'test', 'test'],
            l10n.authRegister,
          ),
          _ => (
            OtpDialog(
              title: 'OTP',
              message: 'test',
              onVerify: (otp) => screen == 'device'
                  ? repo.verifyDeviceOtp(verifyDeviceToken: 'test', otp: otp)
                  : repo.confirmRegister(email: 'test', otp: otp),
              onResend: () async {},
            ),
            [code == 'auth.otp_format' ? '123' : '012345'],
            l10n.authConfirmOtp,
          ),
        };
        await tester.pumpWidget(
          CupertinoApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        );
        await tester.pumpAndSettle();
        for (var i = 0; i < fields.length; i++) {
          await tester.enterText(find.byType(EditableText).at(i), fields[i]);
        }
        // Đủ 6 số thì hộp thoại OTP tự gửi, không cần bấm nút.
        final autoSubmits =
            button == l10n.authConfirmOtp && code != 'auth.otp_format';
        if (!autoSubmits) {
          await tester.ensureVisible(find.text(button).last);
          await tester.tap(find.text(button).last);
        }
        await tester.pumpAndSettle();
        final expected = l10n.apiError(ApiException(code).l10nKey);
        expect(expected, isNot(l10n.apiError('unknown')));
        if (button != l10n.authConfirmOtp) {
          expect(
            tester.widget<NeuAlertDialog>(find.byType(NeuAlertDialog)).message,
            expected,
          );
        }
        expect(find.text('raw server message'), findsNothing);
        expect(find.byType(CupertinoActivityIndicator), findsNothing);
        expect(find.text(expected), findsOneWidget);
        expect(requests, code == 'auth.otp_format' ? 0 : 1);
      });
    }
  }
}
