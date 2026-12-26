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
}
