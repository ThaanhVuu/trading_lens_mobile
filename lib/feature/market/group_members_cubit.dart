import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/core/ws/market_ws_hub.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GroupMembersState extends Equatable {
  const GroupMembersState({
    this.status = RequestStatus.loading,
    this.errorKey,
    this.label,
    this.observedOn,
    this.rows = const [],
  });

  final RequestStatus status;
  final String? errorKey;
  final String? label;
  final String? observedOn;
  final List<BoardRow> rows;

  @override
  List<Object?> get props => [status, errorKey, label, observedOn, rows];
}

/// Bảng giá các mã trong một nhóm ngành, cập nhật theo giá trực tiếp.
class GroupMembersCubit extends Cubit<GroupMembersState> {
  GroupMembersCubit(this._repo, this._wsHub, this.slug)
    : super(const GroupMembersState()) {
    _tickSub = _wsHub.tickStream.listen(_onTick);
  }

  /// Mức tối đa máy chủ trả trong một trang.
  static const pageSize = 200;

  final String slug;
  final MarketRepository _repo;
  final MarketWsHub _wsHub;
  late final StreamSubscription<PriceTick> _tickSub;
  Set<String> _subscribed = {};

  Future<void> load() async {
    emit(const GroupMembersState());
    try {
      final (group, first) = await (
        _repo.fetchGroupSymbols(slug),
        _repo.fetchBoard(group: slug, size: pageSize),
      ).wait;
      var page = first.page;
      final rows = [...page.items];
      while (page.hasMore) {
        page = (await _repo.fetchBoard(
          group: slug,
          page: page.page + 1,
          size: pageSize,
        )).page;
        rows.addAll(page.items);
      }
      if (isClosed) return;
      // Mã đã được màn khác đăng ký thì máy chủ không gửi lại giá hiện tại.
      final latest = _wsHub.isMarketOpen
          ? _wsHub.latestTicks
          : const <String, PriceTick>{};
      emit(
        GroupMembersState(
          status: RequestStatus.success,
          label: group.label,
          observedOn: group.observedOn,
          rows: [
            for (final row in rows)
              latest[row.code] == null
                  ? row
                  : row.copyWithTick(latest[row.code]!),
          ],
        ),
      );
      final codes = rows.map((r) => r.code).toSet();
      _wsHub.subscribe(codes.difference(_subscribed));
      _wsHub.unsubscribe(_subscribed.difference(codes));
      _subscribed = codes;
    } on ParallelWaitError<dynamic, (AsyncError?, AsyncError?)> catch (e) {
      final cause = (e.errors.$1 ?? e.errors.$2)?.error;
      _fail(cause is ApiException ? cause.l10nKey : ApiException.unknown);
    } on ApiException catch (e) {
      _fail(e.l10nKey);
    } catch (_) {
      _fail(ApiException.unknown);
    }
  }

  void _fail(String key) {
    if (isClosed) return;
    emit(GroupMembersState(status: RequestStatus.failure, errorKey: key));
  }

  void _onTick(PriceTick tick) {
    if (isClosed) return;
    final i = state.rows.indexWhere((r) => r.code == tick.code);
    if (i < 0) return;
    final rows = List<BoardRow>.of(state.rows);
    rows[i] = rows[i].copyWithTick(tick);
    emit(
      GroupMembersState(
        status: state.status,
        label: state.label,
        observedOn: state.observedOn,
        rows: rows,
      ),
    );
  }

  @override
  Future<void> close() {
    _tickSub.cancel();
    _wsHub.unsubscribe(_subscribed);
    return super.close();
  }
}
