import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/auth/token_store.dart';
import 'package:byte_trading_mobile/core/auth/user_profile.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/feature/plan/plan_detail_screen.dart';
import 'package:byte_trading_mobile/feature/plan/plans_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/admin/iam/permission_text.dart';
import 'package:byte_trading_mobile/feature/admin/plans/admin_plans_screen.dart';
import 'package:byte_trading_mobile/feature/admin/plans/plan_editor_screen.dart';
import 'package:byte_trading_mobile/feature/plan/payment_sheet.dart';
import 'package:byte_trading_mobile/feature/plan/plan_card.dart';
import 'package:byte_trading_mobile/feature/plan/plan_cubit.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_prompt.dart';
import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends PlanRepository {
  _Repo() : super(Dio());

  Plan? saved;

  @override
  Future<void> save(Plan plan) async => saved = plan;

  (int, String)? assigned;
  (String, int)? requested;
  String? facts;

  @override
  Future<String> request(String planId, int durationDays) async {
    requested = (planId, durationDays);
    return 'o';
  }

  @override
  Future<PlanOrder> order(String id) async => _order('PENDING');

  @override
  Future<MyPlan> mine() async => const MyPlan(plan: Plan(id: 'f'));

  @override
  Future<PlanUsage> usage() async => PlanUsage.fromJson(const {});

  @override
  Future<List<PlanLook>> suggestLooks(
    Plan plan,
    String prompt,
    String facts,
  ) async {
    this.facts = facts;
    return const [
      PlanLook(
        'Đêm vàng',
        PlanDesign(
          template: 'promo',
          accent: '#f5c451',
          base: '#101828',
          intro: 'Bộ công cụ gọn cho mỗi ngày.',
          label: 'Gọn nhẹ',
          style: PlanStyle(background: 'gradient', baseEnd: '#3b2a5c'),
        ),
      ),
    ];
  }

  @override
  Future<List<Plan>> onSale() async => const [_basic];

  @override
  Future<List<PlanSubscription>> subscriptions() async => [
    _order('PENDING', reported: true).subscription,
  ];

  @override
  Future<List<PlanPayment>> paymentsToHandle() async => const [
    PlanPayment(transactionId: 7, amount: 49000, surplus: 49000),
    PlanPayment(
      transactionId: 8,
      amount: 60000,
      surplus: 11000,
      username: 'binh',
      planName: 'Pro',
      orderStatus: 'ACTIVE',
    ),
  ];

  @override
  Future<void> assignPayment(int transactionId, String orderId) async =>
      assigned = (transactionId, orderId);
}

class _PayCubit extends Fake implements PlanCubit {
  final answers = <Object>[];
  int refreshed = 0;

  @override
  Future<PlanOrder> order(String id) async {
    final next = answers.length > 1 ? answers.removeAt(0) : answers.first;
    return next is PlanOrder ? next : throw next;
  }

  @override
  Future<PlanOrder> checkPayment(String id) async =>
      _order('PENDING', reported: true);

  @override
  Future<void> refresh({bool withUsage = false}) async => refreshed++;
}

PlanOrder _order(
  String status, {
  int paid = 0,
  bool reported = false,
  Duration age = const Duration(minutes: 5),
}) => PlanOrder.fromJson({
  'subscription': {
    'id': 'o',
    'planName': 'Cơ bản',
    'durationDays': 30,
    'price': 49000,
    'kind': 'PURCHASE',
    'status': status,
    'paid': paid,
    if (reported) 'reportedAt': '2026-12-30T05:00:00Z',
    'requestedAt': DateTime.now().toUtc().subtract(age).toIso8601String(),
    'endsAt': '2027-01-30T05:00:00Z',
  },
  if (status == 'PENDING')
    'transfer': {
      'bankCode': 'VPBank',
      'accountNumber': '123456789',
      'accountName': 'NGUYEN VAN A',
      'amount': 49000 - paid,
      'content': 'TLENSABCDEFGH',
      'qrUrl': 'https://example.com/qr.png',
    },
});

class _Session extends AuthSessionCubit {
  _Session() : super(tokenStore: TokenStore(InMemoryKvStore()), dio: Dio()) {
    emit(
      const AuthSessionState(
        status: AuthStatus.authenticated,
        user: UserProfile(
          id: 'u',
          username: 'an',
          email: 'a@b.vn',
          status: 'ACTIVE',
        ),
      ),
    );
  }
}

Widget _app(Widget home) => CupertinoApp(
  theme: AppTheme.theme(),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

const _basic = Plan(
  id: 'b',
  name: 'Cơ bản',
  design: PlanDesign(
    template: 'quota',
    accent: '#0f9d7a',
    intro: 'Theo dõi mỗi ngày',
    items: [PlanBenefit('Xếp hạng', 'check'), PlanBenefit('Dự báo', 'cross')],
  ),
  features: {PlanFeature.ranking},
  limits: PlanLimits(
    historyYears: 5,
    indicators: 5,
    watchlistSymbols: 50,
    alerts: 20,
    alertRepeatHours: 24,
    assistantPerDay: 10,
  ),
  variants: [PlanVariant(30, 49000), PlanVariant(90, 129000)],
  version: 3,
);

void main() {
  test('gói đi qua JSON mà không mất gì', () {
    final copy = Plan.fromJson({..._basic.toJson(), 'id': 'b'});
    expect(copy.toJson(), _basic.toJson());
    expect(copy.toJson()['features'], ['RANKING']);
  });

  test('hạn mức áp dụng theo gói, quản trị viên thì không', () {
    const free = Plan(
      name: 'Miễn phí',
      isDefault: true,
      limits: PlanLimits(historyYears: 1),
    );
    const guest = PlanState(plans: [free, _basic]);
    expect(guest.current, free);
    expect(guest.canRepeatEvery(24), isFalse);
    expect(guest.oldestDate!.year, DateTime.now().year - 1);

    const buyer = PlanState(mine: MyPlan(plan: _basic));
    expect(buyer.canRepeatEvery(24), isTrue);
    expect(buyer.canRepeatEvery(4), isFalse);

    const admin = PlanState(mine: MyPlan(plan: free, unlimited: true));
    expect(admin.limits, isNull);
    expect(admin.canRepeatEvery(1), isTrue);
    // Chưa tải được gói thì không chặn nhầm.
    expect(const PlanState().canRepeatEvery(1), isTrue);
  });

  test('quyền có tên tiếng Việt và xếp theo nhóm', () {
    expect(permissionLabel('IAM_USER_READ'), 'Xem tài khoản');
    expect(permissionLabel('X_Y_Z'), 'X_Y_Z');
    expect(
      groupPermissions(['X_Y_Z', 'MARKET_SYNC_READ', 'IAM_USER_READ']).keys,
      ['Tài khoản', 'Đồng bộ dữ liệu', 'Khác'],
    );
  });

  test('chữ trên nền sáng là đen, trên nền tối là trắng', () {
    expect(PlanDesign.textOn(const Color(0xFFFFE066)).r, lessThan(0.2));
    expect(PlanDesign.textOn(const Color(0xFF1F2937)).r, 1);
    expect(PlanDesign.color('red'), isNull);
  });

  testWidgets('thẻ hiện giá rẻ nhất mỗi ngày và hạn mức thật', (tester) async {
    await tester.pumpWidget(
      _app(const SingleChildScrollView(child: PlanCard(plan: _basic))),
    );
    // 129.000 cho 90 ngày rẻ hơn 49.000 cho 30 ngày.
    expect(find.text('Chỉ từ 1.434đ/ngày'), findsOneWidget);
    expect(find.text('5 năm'), findsOneWidget);
    expect(find.text('24 giờ'), findsOneWidget);
    expect(find.text('Dự báo'), findsOneWidget);
  });

  testWidgets('lỗi do gói thì mời xem gói, lỗi khác thì cho thử lại', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ApiErrorView(errorKey: 'market_plan_feature', onRetry: () {})),
    );
    expect(find.text('Xem các gói'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
    await tester.pumpWidget(
      _app(ApiErrorView(errorKey: 'network', onRetry: () {})),
    );
    expect(find.text('Xem các gói'), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('sửa gói thấy ngay trên thẻ xem trước rồi mới lưu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(PlanEditorScreen(plan: _basic, repository: repo)),
    );
    await tester.enterText(
      find.widgetWithText(CupertinoTextField, 'Cơ bản'),
      'Tiết kiệm',
    );
    await tester.tap(find.bySemanticsLabel('Bỏ thời hạn').first);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(PlanCard),
        matching: find.text('Tiết kiệm'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(repo.saved!.name, 'Tiết kiệm');
    expect(repo.saved!.variants.map((v) => v.durationDays), [90]);
    expect(repo.saved!.version, 3);
    expect(repo.saved!.limits.historyYears, 5);
  });

  testWidgets('tự đặt thời hạn 14 và 35 ngày, trùng thì báo', (tester) async {
    tester.view.physicalSize = const Size(420, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(PlanEditorScreen(plan: _basic, repository: repo)),
    );
    Future<void> add(String days, String price) async {
      await tester.tap(find.text('Thêm thời hạn'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(CupertinoTextField, 'Số ngày').last,
        days,
      );
      await tester.enterText(
        find.widgetWithText(CupertinoTextField, 'Giá').last,
        price,
      );
      await tester.pump();
    }

    await add('14', '25000');
    await add('14', '55000');
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(find.text('Thời hạn 14 ngày bị trùng.'), findsOneWidget);
    expect(repo.saved, isNull);

    await tester.enterText(
      find.widgetWithText(CupertinoTextField, '14').last,
      '35',
    );
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(
      repo.saved!.variants.map((v) => (v.durationDays, v.price)),
      containsAll([(14, 25000), (35, 55000)]),
    );
  });

  testWidgets('gợi ý của AI hiện lên thẻ, giữ quyền lợi và quay lại được', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(PlanEditorScreen(plan: _basic, repository: repo)),
    );
    await tester.tap(find.text('Gợi ý 3 mẫu'));
    await tester.pump();
    await tester.pump();
    expect(repo.facts, contains('Không có: Dự báo'));
    expect(
      find.descendant(
        of: find.byType(PlanCard),
        matching: find.text('Gọn nhẹ'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Lưu'));
    await tester.pump();
    final saved = repo.saved!.design;
    expect(saved.style.background, 'gradient');
    expect(saved.style.baseEnd, '#3b2a5c');
    expect(saved.items.map((i) => i.text), ['Xếp hạng', 'Dự báo']);
  });

  testWidgets('quay lại bản của mình sau khi thử AI', (tester) async {
    tester.view.physicalSize = const Size(420, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(PlanEditorScreen(plan: _basic, repository: repo)),
    );
    await tester.tap(find.text('Gợi ý 3 mẫu'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Bản của tôi'));
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(repo.saved!.toJson(), _basic.toJson());
  });

  test('màu chữ khó đọc bị bỏ qua khi so tương phản', () {
    expect(
      PlanDesign.contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
    expect(_basic.saving(_basic.terms.first), 0);
    expect(_basic.saving(_basic.terms.last), 12);
    expect(const Plan().lowestPerDay, isNull);
  });

  testWidgets('bấm gói ra các thời hạn, chọn rồi đăng ký đúng thời hạn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    final session = _Session();
    final cubit = PlanCubit(repo, session);
    addTearDown(cubit.close);
    addTearDown(session.close);
    final router = GoRouter(
      initialLocation: AppRouter.plans,
      routes: [
        GoRoute(
          path: AppRouter.plans,
          builder: (_, _) => PlansScreen(cubit: cubit),
        ),
        GoRoute(
          path: AppRouter.planDetail(':id'),
          builder: (_, state) => PlanDetailScreen(
            cubit: cubit,
            planId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<AuthSessionCubit>.value(
        value: session,
        child: CupertinoApp.router(
          theme: AppTheme.theme(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chỉ từ 1.434đ/ngày'), findsOneWidget);
    expect(find.text('3 tháng'), findsNothing);

    await tester.tap(find.text('Cơ bản'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng ký · 49.000đ'), findsOneWidget);
    expect(find.text('Rẻ hơn 12% mỗi ngày'), findsOneWidget);
    await tester.tap(find.text('3 tháng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký · 129.000đ'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repo.requested, ('b', 90));
    expect(find.text('TLENSABCDEFGH'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('bật thao tác thì có luôn quyền xem, tắt xem thì tắt cả nhóm', () {
    const all = [
      'IAM_USER_READ',
      'IAM_USER_LOCK',
      'PLAN_PAYMENT_READ',
      'MARKET_THEME_CREATE',
    ];
    final selected = <String>{'PLAN_PAYMENT_READ'};
    togglePermission(selected, 'IAM_USER_LOCK', all);
    togglePermission(selected, 'MARKET_THEME_CREATE', all);
    expect(selected, all.toSet());
    togglePermission(selected, 'IAM_USER_READ', all);
    expect(selected, {'PLAN_PAYMENT_READ', 'MARKET_THEME_CREATE'});
  });

  testWidgets('màn thanh toán tự đổi khi tiền về, rớt mạng vẫn giữ mã', (
    tester,
  ) async {
    final cubit = _PayCubit()
      ..answers.addAll([
        _order('PENDING'),
        const ApiException(ApiException.network),
        _order('PENDING', paid: 40000),
        _order('ACTIVE', paid: 49000),
      ]);
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: PaymentView(cubit: cubit, orderId: 'o'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('49.000đ'), findsOneWidget);
    expect(find.text('TLENSABCDEFGH'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('TLENSABCDEFGH'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Đã nhận 40.000đ, còn thiếu 9.000đ.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.textContaining('Đã nhận tiền.'), findsOneWidget);
    expect(cubit.refreshed, 1);
  });

  testWidgets('khách báo đã chuyển thì biết quản trị viên đang kiểm tra', (
    tester,
  ) async {
    final cubit = _PayCubit()..answers.add(_order('PENDING'));
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: PaymentView(cubit: cubit, orderId: 'o'),
        ),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Tôi đã chuyển tiền'));
    await tester.tap(find.text('Tôi đã chuyển tiền'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Đã báo quản trị viên'), findsOneWidget);
    expect(find.text('Kiểm tra lại'), findsOneWidget);
    expect(find.textContaining('Bấm được sau'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('đơn chưa đủ 3 phút thì chưa bấm được nút đã chuyển tiền', (
    tester,
  ) async {
    final cubit = _PayCubit()
      ..answers.add(_order('PENDING', age: const Duration(minutes: 1)));
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: PaymentView(cubit: cubit, orderId: 'o'),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.textContaining(RegExp(r'^Bấm được sau (2:00|1:5\d)$')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Tôi đã chuyển tiền'));
    await tester.tap(find.text('Tôi đã chuyển tiền'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Kiểm tra lại'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('quản trị viên gán tiền thiếu nội dung cho đúng đơn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _Repo();
    await tester.pumpWidget(
      _app(
        AdminPlansScreen(
          repository: repo,
          permissions: const {
            'PLAN_SUBSCRIPTION_READ',
            'PLAN_PAYMENT_READ',
            'PLAN_PAYMENT_ASSIGN',
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Tiền cần xử lý (2)'), findsOneWidget);
    expect(find.text('Chuyển thừa: binh · Pro'), findsOneWidget);
    expect(find.textContaining('Khách báo đã chuyển tiền'), findsOneWidget);
    // Chỉ thấy nút của việc được giao.
    expect(find.text('Đã xử lý'), findsNothing);
    expect(find.text('Duyệt'), findsNothing);
    // Tiền thừa của đơn đã chạy thì không gán được.
    expect(find.text('Gán cho đơn'), findsOneWidget);

    await tester.tap(find.text('Gán cho đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('cần 49.000đ'));
    await tester.pumpAndSettle();
    expect(repo.assigned, (7, 'o'));
  });
}
