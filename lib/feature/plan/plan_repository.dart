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

  Future<void> request(String planId, int durationDays) => _run(
    () => _dio.post<void>(
      ApiEndpoints.planRequests,
      data: {'planId': planId, 'durationDays': durationDays},
    ),
  );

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

  Future<void> delete(String id) =>
      _run(() => _dio.delete<void>('${ApiEndpoints.adminPlans}/$id'));

  Future<List<PlanSubscription>> subscriptions() => _run(() async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.adminPlanSubscriptions,
    );
    return _list(res.data, PlanSubscription.fromJson);
  });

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
