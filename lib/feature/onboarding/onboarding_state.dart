import 'package:equatable/equatable.dart';

enum OnboardingStatus { idle, completing, completed }

class OnboardingState extends Equatable {
  final int pageIndex;
  final OnboardingStatus status;

  const OnboardingState({
    this.pageIndex = 0,
    this.status = OnboardingStatus.idle,
  });

  OnboardingState copyWith({int? pageIndex, OnboardingStatus? status}) =>
      OnboardingState(
        pageIndex: pageIndex ?? this.pageIndex,
        status: status ?? this.status,
      );

  @override
  List<Object> get props => [pageIndex, status];
}
