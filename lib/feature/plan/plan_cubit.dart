import 'dart:async';

import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/feature/plan/plan_models.dart';
import 'package:byte_trading_mobile/feature/plan/plan_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class PlanState {
  const PlanState({
    this.plans = const [],
    this.mine,
    this.usage,
    this.errorKey,
  });

  final List<Plan> plans;

  /// Null khi là khách hoặc chưa tải được.
  final MyPlan? mine;
  final PlanUsage? usage;
  final String? errorKey;

  /// Gói đang áp dụng; khách dùng gói mặc định. Null khi chưa biết.
  Plan? get current {
    if (mine != null) return mine!.plan;
    for (final p in plans) {
      if (p.isDefault) return p;
    }
    return null;
  }

  /// Null khi không giới hạn hoặc chưa biết. App chỉ chặn sớm cho dễ hiểu, máy
  /// chủ mới là nơi quyết định, nên chưa biết thì cứ cho qua.
  PlanLimits? get limits => mine?.unlimited ?? false ? null : current?.limits;

  bool canRepeatEvery(int hours) {
    final limits = this.limits;
    if (limits == null) return true;
    final least = limits.alertRepeatHours;
    return least != null && hours >= least;
  }

  /// Ngày cũ nhất được xem, null là không giới hạn.
  DateTime? get oldestDate {
    final years = limits?.historyYears;
    if (years == null) return null;
    final now = DateTime.now();
    final oldest = DateTime(now.year - years, now.month, now.day);
    // 29/2 của năm không nhuận lùi về 28/2 như máy chủ.
    return oldest.month == now.month
        ? oldest
        : DateTime(now.year - years, now.month + 1, 0);
  }
}

/// Gói dịch vụ của người đang dùng app, giữ suốt lúc app chạy.
class PlanCubit extends Cubit<PlanState> {
  PlanCubit(this._repo, this._session) : super(const PlanState()) {
    _user = _session.state.user?.id;
    _sub = _session.stream.listen((auth) {
      if (auth.user?.id == _user) return;
      _user = auth.user?.id;
      // Không để hạn mức của tài khoản trước dính sang.
      emit(PlanState(plans: state.plans));
      unawaited(refresh());
    });
  }

  /// Null trong test hoặc khi app chưa khởi động xong.
  static PlanCubit? get instance => GetIt.instance.isRegistered<PlanCubit>()
      ? GetIt.instance<PlanCubit>()
      : null;

  final PlanRepository _repo;
  final AuthSessionCubit _session;
  late final StreamSubscription<AuthSessionState> _sub;
  String? _user;
  int _request = 0;

  Future<void> refresh({bool withUsage = false}) async {
    final request = ++_request;
    final signedIn = _session.state.isAuthenticated;
    try {
      final (plans, mine) = await (
        _repo.onSale(),
        signedIn ? _repo.mine() : Future<MyPlan?>.value(),
      ).wait;
      final usage = withUsage && signedIn ? await _repo.usage() : null;
      if (isClosed || request != _request) return;
      emit(PlanState(plans: plans, mine: mine, usage: usage ?? state.usage));
    } catch (e) {
      if (isClosed || request != _request) return;
      final cause = e is ParallelWaitError ? _firstError(e.errors) : e;
      emit(
        PlanState(
          plans: state.plans,
          mine: state.mine,
          usage: state.usage,
          errorKey: cause is ApiException
              ? cause.l10nKey
              : ApiException.unknown,
        ),
      );
    }
  }

  static Object? _firstError(Object? errors) =>
      errors is (AsyncError?, AsyncError?)
      ? (errors.$1 ?? errors.$2)?.error
      : null;

  Future<String> request(String planId, int days) =>
      _change(() => _repo.request(planId, days));

  Future<PlanOrder> order(String id) => _repo.order(id);

  Future<PlanOrder> checkPayment(String id) => _repo.checkPayment(id);

  Future<void> cancelRequest(String id) =>
      _change(() => _repo.cancelRequest(id));

  Future<void> startTrial(String planId) =>
      _change(() => _repo.startTrial(planId));

  Future<T> _change<T>(Future<T> Function() action) async {
    final result = await action();
    await refresh(withUsage: true);
    return result;
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
