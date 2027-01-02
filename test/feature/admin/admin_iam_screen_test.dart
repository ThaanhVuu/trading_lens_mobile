import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/http/page_result.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/admin/iam/admin_iam_screen.dart';
import 'package:byte_trading_mobile/feature/admin/iam/iam_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Session extends Cubit<AuthSessionState> implements AuthSessionCubit {
  _Session()
    : super(
        const AuthSessionState(
          status: AuthStatus.authenticated,
          user: UserProfile(
            id: 'u',
            username: 'admin',
            email: 'a@example.com',
            status: 'ACTIVE',
            permissionGroupIds: {'root'},
            permissions: {
              'IAM_PERMISSION_READ',
              'IAM_PERMISSION_UPDATE',
              'IAM_PERMISSION_LOCK',
              'IAM_PERMISSION_DELETE',
            },
          ),
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Repo extends IamRepository {
  _Repo() : super(Dio());

  final calls = <String>[];
  final groups = [
    const PermissionGroupItem(id: 'root', name: 'System', status: 'ACTIVE'),
    const PermissionGroupItem(
      id: 'a',
      name: 'Nhóm A',
      parentId: 'root',
      ancestors: ['root'],
      status: 'LOCK',
      version: 3,
    ),
    const PermissionGroupItem(
      id: 'b',
      name: 'Nhóm B',
      parentId: 'a',
      ancestors: ['root', 'a'],
      status: 'EXPIRED',
      version: 5,
    ),
  ];

  @override
  Future<PageResult<PermissionGroupItem>> listPermissionGroups({
    String? name,
    int page = 0,
    int size = 100,
  }) async => PageResult(
    items: [...groups],
    page: 0,
    limit: 100,
    totalElements: groups.length,
    totalPages: 1,
  );

  @override
  Future<void> updateGroupStatus({
    required String id,
    required String status,
    int? version,
  }) async => calls.add('$id $status');

  @override
  Future<void> deleteGroup({required String id, int? version}) async {
    calls.add('delete $id v$version');
    groups.removeWhere((g) => g.id == id);
  }
}

void main() {
  late _Repo repo;

  Future<void> pump(WidgetTester tester) async {
    repo = _Repo();
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<AuthSessionCubit>(
        create: (_) => _Session(),
        child: CupertinoApp(
          theme: AppTheme.theme(brightness: Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdminIamScreen(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('only a locked group can be unlocked', (tester) async {
    await pump(tester);
    expect(find.text('Hết hạn'), findsOneWidget);
    await tester.tap(find.text('Mở khóa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khóa'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['a ACTIVE', 'b LOCK']);
  });

  testWidgets('deleting asks first, and child groups go first', (tester) async {
    await pump(tester);
    // Nhóm gốc không có nút xoá.
    expect(find.text('Xóa'), findsNWidgets(2));

    await tester.tap(find.text('Xóa').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('còn nhóm con'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);

    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa nhóm'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete b v5']);
    expect(find.text('Nhóm B'), findsNothing);
  });
}
