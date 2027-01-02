import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:dio/dio.dart';

class PlanRepository {
  PlanRepository(this._dio);

  final Dio _dio;

  Future<T> _run<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  static List<T> _list<T>(
    List<dynamic>? data,
    T Function(Map<String, dynamic>) parse,
  ) => [
    for (final e in data ?? const [])
      if (e is Map) parse(Map<String, dynamic>.from(e)),
  ];

  // ── Khách hàng ────────────────────────────────────────────────────────────
  Future<List<Plan>> onSale() => _run(() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.plans);
    return _list(res.data, Plan.fromJson);
  });

  Future<MyPlan> mine() => _run(() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.planMine);
    return MyPlan.fromJson(res.data ?? const {});
  });

  Future<PlanUsage> usage() => _run(() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.planUsage);
    return PlanUsage.fromJson(res.data ?? const {});
  });

  /// Trả về mã đơn, để mở màn thanh toán.
  Future<String> request(String planId, int durationDays) => _run(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.planRequests,
      data: {'planId': planId, 'durationDays': durationDays},
    );
    return res.data?['id']?.toString() ?? '';
  });

  Future<PlanOrder> order(String id) => _run(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '${ApiEndpoints.planRequests}/$id',
    );
    return PlanOrder.fromJson(res.data ?? const {});
  });

  /// Hỏi lại ngân hàng ngay; vẫn chưa thấy tiền thì máy chủ báo quản trị viên.
  Future<PlanOrder> checkPayment(String id) => _run(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '${ApiEndpoints.planRequests}/$id/check',
    );
    return PlanOrder.fromJson(res.data ?? const {});
  });

  Future<void> cancelRequest(String id) =>
      _run(() => _dio.delete<void>('${ApiEndpoints.planRequests}/$id'));

  Future<void> startTrial(String planId) =>
      _run(() => _dio.post<void>('${ApiEndpoints.plans}/$planId/trial'));

  // ── Quản trị ──────────────────────────────────────────────────────────────
  Future<List<Plan>> all() => _run(() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.adminPlans);
    return _list(res.data, Plan.fromJson);
  });

  Future<void> save(Plan plan) => _run(
    () => plan.id.isEmpty
        ? _dio.post<void>(ApiEndpoints.adminPlans, data: plan.toJson())
        : _dio.put<void>(
            '${ApiEndpoints.adminPlans}/${plan.id}',
            data: plan.toJson(),
          ),
  );

  /// Nhờ AI gợi ý vài phương án thẻ theo [prompt], dựa trên gói đang sửa.
  Future<List<PlanLook>> suggestLooks(Plan plan, String prompt, String facts) =>
      _run(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiEndpoints.adminPlanDesign,
          data: {
            'prompt': prompt,
            'name': plan.name,
            'facts': facts,
            'current': plan.design.toJson()..remove('items'),
          },
          options: Options(receiveTimeout: const Duration(seconds: 90)),
        );
        return _list(res.data?['options'] as List?, PlanLook.fromJson);
      });

  Future<void> delete(String id) =>
      _run(() => _dio.delete<void>('${ApiEndpoints.adminPlans}/$id'));

  Future<List<PlanSubscription>> subscriptions() => _run(() async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.adminPlanSubscriptions,
    );
    return _list(res.data, PlanSubscription.fromJson);
  });

  Future<List<PlanPayment>> paymentsToHandle() => _run(() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.adminPlanPayments);
    return _list(res.data, PlanPayment.fromJson);
  });

  Future<void> assignPayment(int transactionId, String orderId) => _run(
    () => _dio.post<void>(
      '${ApiEndpoints.adminPlanPayments}/$transactionId/assign',
      data: {'orderId': orderId},
    ),
  );

  Future<void> handlePayment(int transactionId) => _run(
    () => _dio.post<void>(
      '${ApiEndpoints.adminPlanPayments}/$transactionId/handled',
    ),
  );

  /// [action]: approve, reject hoặc end.
  Future<void> decide(String id, String action) => _run(
    () => _dio.post<void>('${ApiEndpoints.adminPlanSubscriptions}/$id/$action'),
  );

  Future<void> grant(String username, String planId, int days) => _run(
    () => _dio.post<void>(
      ApiEndpoints.adminPlanSubscriptions,
      data: {'username': username, 'planId': planId, 'days': days},
    ),
  );
}
