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

PlanOrder _order(String status, {int paid = 0, bool reported = false}) =>
    PlanOrder.fromJson({
      'subscription': {
        'id': 'o',
        'planName': 'Cơ bản',
        'durationDays': 30,
        'price': 49000,
        'kind': 'PURCHASE',
        'status': status,
        'paid': paid,
        if (reported) 'reportedAt': '2026-12-30T05:00:00Z',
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
      ['Tài khoản', 'Dữ liệu thị trường', 'Khác'],
    );
  });

  test('chữ trên nền sáng là đen, trên nền tối là trắng', () {
    expect(PlanDesign.textOn(const Color(0xFFFFE066)).r, lessThan(0.2));
    expect(PlanDesign.textOn(const Color(0xFF1F2937)).r, 1);
    expect(PlanDesign.color('red'), isNull);
  });

  testWidgets('thẻ hiện giá theo kỳ và hạn mức thật', (tester) async {
    await tester.pumpWidget(
      _app(
        const SingleChildScrollView(
          child: PlanCard(plan: _basic, durationDays: 90),
        ),
      ),
    );
    expect(find.text('129.000đ'), findsOneWidget);
    expect(find.text('≈ 43.000đ/tháng'), findsOneWidget);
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
    await tester.enterText(
      find.widgetWithText(CupertinoTextField, '49000'),
      '',
    );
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
        AdminPlansScreen(repository: repo, canEdit: false, canApprove: true),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Tiền cần xử lý (2)'), findsOneWidget);
    expect(find.text('Chuyển thừa: binh · Pro'), findsOneWidget);
    expect(find.textContaining('Khách báo đã chuyển tiền'), findsOneWidget);
    // Tiền thừa của đơn đã chạy thì không gán được.
    expect(find.text('Gán cho đơn'), findsOneWidget);

    await tester.tap(find.text('Gán cho đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('cần 49.000đ'));
    await tester.pumpAndSettle();
    expect(repo.assigned, (7, 'o'));
  });
}
