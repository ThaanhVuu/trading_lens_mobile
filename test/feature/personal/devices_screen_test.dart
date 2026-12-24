import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/personal/device_repository.dart';
import 'package:byte_trading_mobile/feature/personal/devices_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends DeviceRepository {
  _Repo() : super(Dio());

  final revoked = <String>[];

  @override
  Future<List<LoginDevice>> list() async => [
    const LoginDevice(
      id: 'mine',
      os: 'Android',
      browser: 'ByteTrading',
      ip: '10.0.0.2',
      lastSeenAt: null,
      current: true,
    ),
    if (!revoked.contains('laptop'))
      const LoginDevice(
        id: 'laptop',
        os: 'Unknown',
        browser: 'Unknown',
        ip: null,
        lastSeenAt: null,
        current: false,
      ),
  ];

  @override
  Future<void> revoke(String deviceId) async => revoked.add(deviceId);
}

void main() {
  testWidgets('chỉ đăng xuất được máy khác, sau khi xác nhận', (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.theme(brightness: Brightness.light),
        home: DevicesScreen(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Android · ứng dụng'), findsOneWidget);
    expect(find.text('Thiết bị không rõ'), findsOneWidget);
    // Máy đang dùng không có nút đăng xuất ở đây.
    expect(find.text('Đăng xuất'), findsOneWidget);

    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất').last);
    await tester.pumpAndSettle();

    expect(repo.revoked, ['laptop']);
    expect(find.text('Thiết bị không rõ'), findsNothing);
  });
}
