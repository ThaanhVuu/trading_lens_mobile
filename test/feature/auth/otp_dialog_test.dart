import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/auth/otp/otp_dialog.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));

  testWidgets('resend is enabled only after the cooldown, then restarts it', (
    tester,
  ) async {
    var resends = 0;
    final codes = <String>[];
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OtpDialog(
          title: 'OTP',
          message: 'test',
          onVerify: (otp) async {
            codes.add(otp);
            throw const ApiException('auth.otp_invalid');
          },
          onResend: () async => resends++,
        ),
      ),
    );

    await tester.tap(find.text(l10n.authResendOtpIn(60)));
    expect(resends, 0);

    // Dán cả chuỗi: chỉ giữ 6 chữ số, mỗi số một ô, tự gửi.
    await tester.enterText(find.byType(EditableText), '12 34 567');
    await tester.pump();
    expect(codes, ['123456']);
    expect(find.text(l10n.apiError('auth_otp_invalid')), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '98');
    await tester.pump();
    expect(find.text('9'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text(l10n.authResendOtpIn(1)), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(l10n.authResendOtp));
    await tester.pump();
    expect(resends, 1);
    expect(find.text(l10n.authOtpResent), findsOneWidget);
    expect(find.text(l10n.authResendOtpIn(60)), findsOneWidget);
    expect(find.text('9'), findsNothing);
  });
}
