import 'dart:async';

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
  bool newDevice = false;

  @override
  Future<List<LoginDevice>> list() async => [
    const LoginDevice(
      id: 'mine',
      os: 'Android',
      browser: 'ByteTrading',
      ip: '113.22.1.2',
      location: 'Hanoi, Việt Nam',
      lastSeenAt: null,
      current: true,
    ),
    if (newDevice)
      const LoginDevice(
        id: 'new',
        os: 'iPhone',
        browser: 'ByteTrading',
        ip: null,
        lastSeenAt: null,
        current: false,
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
    if (!revoked.contains('old'))
      const LoginDevice(
        id: 'old',
        os: 'iPad',
        browser: 'ByteTrading',
        ip: null,
        lastSeenAt: null,
        current: false,
        signedIn: false,
      ),
  ];

  @override
  Future<void> revoke(String deviceId) async => revoked.add(deviceId);
}

void main() {
  test('địa chỉ nội bộ của máy chủ không hiện ra', () {
    String? ip(String value) =>
        LoginDevice.fromJson({'deviceId': 'x', 'ip': value}).ip;
    expect(ip('172.18.0.10'), isNull);
    expect(ip('192.168.1.5'), isNull);
    expect(ip('172.64.0.1'), '172.64.0.1');
    expect(ip('2405:4802::1'), '2405:4802::1');
  });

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
    expect(
      find.text('Vị trí: Hanoi, Việt Nam (ước tính theo mạng)'),
      findsOneWidget,
    );
    expect(find.text('Chưa rõ vị trí'), findsNWidgets(2));
    // Máy đang dùng không có nút đăng xuất ở đây.
    expect(find.text('Đăng xuất'), findsOneWidget);

    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất').last);
    await tester.pumpAndSettle();

    expect(repo.revoked, ['laptop']);
    expect(find.text('Thiết bị không rõ'), findsNothing);

    // Máy quen đã đăng xuất nằm ở mục riêng, xóa được.
    expect(find.text('Thiết bị quen'), findsOneWidget);
    await tester.ensureVisible(find.text('Xóa'));
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa thiết bị quen này?'), findsOneWidget);
    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle();
    expect(repo.revoked, ['laptop', 'old']);
    expect(find.text('Thiết bị quen'), findsNothing);
  });

  testWidgets('máy mới đăng nhập tự hiện ra, vuốt xuống cũng tải lại', (
    tester,
  ) async {
    final repo = _Repo();
    final changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.theme(brightness: Brightness.light),
        home: DevicesScreen(repository: repo, changes: changes.stream),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('iPhone · ứng dụng'), findsNothing);

    repo.newDevice = true;
    changes.add(null);
    await tester.pumpAndSettle();
    expect(find.text('iPhone · ứng dụng'), findsOneWidget);

    repo.newDevice = false;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('iPhone · ứng dụng'), findsNothing);
  });
}
