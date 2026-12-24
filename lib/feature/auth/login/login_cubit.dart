import 'package:byte_trading_mobile/core/auth/auth_session_cubit.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/state/field_error.dart';
import 'package:byte_trading_mobile/core/state/request_status.dart';
import 'package:byte_trading_mobile/feature/auth/auth_models.dart';
import 'package:byte_trading_mobile/feature/auth/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginState extends Equatable {
  const LoginState({
    this.identifier = '',
    this.password = '',
    this.obscurePassword = true,
    this.status = RequestStatus.idle,
    this.emailError,
    this.passwordError,
    this.formError,
    this.outcome,
  });

  final String identifier;
  final String password;
  final bool obscurePassword;
  final RequestStatus status;
  final FieldError? emailError;
  final FieldError? passwordError;
  final String? formError;
  final LoginOutcome? outcome;

  LoginState copyWith({
    String? identifier,
    String? password,
    bool? obscurePassword,
    RequestStatus? status,
    FieldError? emailError,
    FieldError? passwordError,
    String? formError,
    LoginOutcome? outcome,
    bool clearEmailError = false,
    bool clearPasswordError = false,
    bool clearFormError = false,
    bool clearOutcome = false,
  }) => LoginState(
    identifier: identifier ?? this.identifier,
    password: password ?? this.password,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    status: status ?? this.status,
    emailError: clearEmailError ? null : (emailError ?? this.emailError),
    passwordError: clearPasswordError
        ? null
        : (passwordError ?? this.passwordError),
    formError: clearFormError ? null : (formError ?? this.formError),
    outcome: clearOutcome ? null : (outcome ?? this.outcome),
  );

  @override
  List<Object?> get props => [
    identifier,
    password,
    obscurePassword,
    status,
    emailError,
    passwordError,
    formError,
    outcome,
  ];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authRepository, this._sessionCubit)
    : super(const LoginState());

  final AuthRepository _authRepository;
  final AuthSessionCubit _sessionCubit;

  void emailChanged(String value) =>
      emit(state.copyWith(identifier: value, clearEmailError: true));

  void passwordChanged(String value) =>
      emit(state.copyWith(password: value, clearPasswordError: true));

  void togglePasswordVisibility() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  static FieldError? _validateIdentifier(String value) {
    if (value.isEmpty) return FieldError.empty;
    return null;
  }

  static FieldError? _validatePassword(String password) {
    if (password.isEmpty) return FieldError.empty;
    return null;
  }

  void emailFocusLost() {
    final value = state.identifier.trim();
    if (value.isEmpty) return;
    final error = _validateIdentifier(value);
    emit(state.copyWith(emailError: error, clearEmailError: error == null));
  }

  void passwordFocusLost() {
    final error = _validatePassword(state.password);
    emit(
      state.copyWith(passwordError: error, clearPasswordError: error == null),
    );
  }

  Future<void> submit() async {
    if (state.status == RequestStatus.loading) return;
    final identifier = state.identifier.trim();
    final password = state.password;
    final emailError = _validateIdentifier(identifier);
    final passwordError = _validatePassword(password);

    if (emailError != null || passwordError != null) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          emailError: emailError,
          passwordError: passwordError,
          clearEmailError: emailError == null,
          clearPasswordError: passwordError == null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: RequestStatus.loading,
        clearFormError: true,
        clearOutcome: true,
      ),
    );

    try {
      final outcome = await _authRepository.login(
        identifier: identifier,
        password: password,
      );
      if (isClosed) return;

      if (outcome is LoginAuthenticated) {
        await _sessionCubit.onAuthenticated(
          accessToken: outcome.session.accessToken,
          refreshToken: outcome.session.refreshToken,
        );
      }
      if (isClosed) return;
      emit(state.copyWith(status: RequestStatus.success, outcome: outcome));
    } on ApiException catch (e) {
      debugPrint('Login error: $e');
      if (isClosed) return;
      emit(state.copyWith(status: RequestStatus.failure, formError: e.l10nKey));
    } catch (e, stack) {
      debugPrint('Unexpected login error: $e\n$stack');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          formError: ApiException.unknown,
        ),
      );
    }
  }
}
