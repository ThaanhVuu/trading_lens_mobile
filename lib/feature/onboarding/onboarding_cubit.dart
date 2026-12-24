import 'package:byte_trading_mobile/feature/onboarding/onboarding_repository.dart';
import 'package:byte_trading_mobile/feature/onboarding/onboarding_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingRepository _repository;
  final int pageCount;
  OnboardingCubit(this._repository, {required this.pageCount})
    : super(const OnboardingState());

  void onPageChanged(int idx) {
    emit(state.copyWith(pageIndex: idx));
  }

  void next() {
    if (state.pageIndex >= pageCount - 1) {
      complete();
      return;
    }
    emit(state.copyWith(pageIndex: state.pageIndex + 1));
  }

  Future<void> complete() async {
    if (state.status != OnboardingStatus.idle) return;

    emit(state.copyWith(status: OnboardingStatus.completing));
    await _repository.markCompleted();
    emit(state.copyWith(status: OnboardingStatus.completed));
  }
}
