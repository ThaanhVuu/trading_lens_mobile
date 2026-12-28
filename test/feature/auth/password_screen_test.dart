import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_dialog.dart';
import 'package:byte_trading_mobile/feature/auth/register/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:byte_trading_mobile/feature/auth/password_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends AuthRepository {
  _Repo() : super(Dio());

  final asked = <String>[];

  @override
  Future<void> forgotPassword(String username) async => asked.add(username);

  @override
  Future<void> requestPasswordChange({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword != 'Old@1234') {
      throw const ApiException('user.current_password_invalid');
    }
    asked.add('code');
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String otp,
    required String newPassword,
  }) async => asked.add('$currentPassword $otp $newPassword');
}

void main() {
  testWidgets('asks for a code before showing the new password fields', (
    tester,
  ) async {
    final repo = _Repo();
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PasswordScreen(repository: repo),
      ),
    );

    expect(find.text('Mật khẩu mới'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'alice');
    await tester.tap(find.text('Gửi mã'));
    await tester.pumpAndSettle();

    expect(repo.asked, ['alice']);
    expect(find.text('Đặt mật khẩu mới'), findsOneWidget);
  });

  testWidgets('changing checks the passwords first, then asks for the code', (
    tester,
  ) async {
    final repo = _Repo();
    final session = AuthSessionCubit(
      tokenStore: TokenStore(InMemoryKvStore()),
      dio: Dio(),
    );
    addTearDown(session.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: session,
        child: CupertinoApp(
          theme: AppTheme.theme(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PasswordScreen(repository: repo, change: true),
        ),
      ),
    );
    Future<void> submit(String current, String next, String again) async {
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), current);
      await tester.enterText(fields.at(1), next);
      await tester.enterText(fields.at(2), again);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
    }

    await submit('Old@1234', 'New@12345', 'New@1234');
    expect(find.text('Hai mật khẩu không khớp.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await submit('wrong', 'New@12345', 'New@12345');
    expect(find.byType(OtpDialog<bool>), findsNothing);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(repo.asked, isEmpty);

    await submit('Old@1234', 'New@12345', 'New@12345');
    expect(repo.asked, ['code']);
    await tester.enterText(find.byType(EditableText).last, '012345');
    await tester.pumpAndSettle();
    expect(repo.asked, ['code', 'Old@1234 012345 New@12345']);
    expect(find.text('Đã đổi mật khẩu. Hãy đăng nhập lại.'), findsOneWidget);
  });

  testWidgets('register refuses two different passwords', (tester) async {
    final repo = _Repo();
    getIt.registerSingleton<AuthRepository>(repo);
    addTearDown(getIt.reset);
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RegisterScreen(),
      ),
    );
    for (final (i, text) in ['a', 'a@b.test', 'New@12345', 'other'].indexed) {
      await tester.enterText(find.byType(EditableText).at(i), text);
    }
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Hai mật khẩu không khớp.'), findsOneWidget);
  });
}
