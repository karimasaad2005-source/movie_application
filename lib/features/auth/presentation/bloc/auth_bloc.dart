import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
    on<ResetPasswordSubmitted>(_onResetPassword);
    on<LogoutRequested>(_onLogout);
  }

  final AuthRepository _repository;

  Future<void> _onCheck(
      AuthCheckRequested event,
      Emitter<AuthState> emit,
      ) async {
    final loggedIn = await _repository.isLoggedIn();
    emit(loggedIn ? const AuthAuthenticated() : const AuthUnauthenticated());
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) {
    return _run(emit, () async {
      await _repository.login(email: event.email, password: event.password);
      return const AuthAuthenticated();
    });
  }

  Future<void> _onRegister(RegisterSubmitted event, Emitter<AuthState> emit) {
    return _run(emit, () async {
      final message = await _repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
        confirmPassword: event.confirmPassword,
        phone: event.phone,
        avaterId: event.avaterId,
      );
      return RegisterSuccess(message);
    });
  }

  Future<void> _onResetPassword(
      ResetPasswordSubmitted event,
      Emitter<AuthState> emit,
      ) {
    return _run(emit, () async {
      final message = await _repository.resetPassword(
        oldPassword: event.oldPassword,
        newPassword: event.newPassword,
      );
      return ResetPasswordSuccess(message);
    });
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    await _repository.logout();
    emit(const AuthUnauthenticated());
  }

  /// Runs an action with loading / error handling so each handler stays short.
  Future<void> _run(
      Emitter<AuthState> emit,
      Future<AuthState> Function() action,
      ) async {
    emit(const AuthLoading());
    try {
      emit(await action());
    } on ApiException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Unexpected error. Please try again.'));
    }
  }
}