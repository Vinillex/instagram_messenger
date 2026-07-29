import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/instagram_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_with_instagram.dart';
import '../../domain/usecases/logout_user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginWithInstagram loginWithInstagram;
  final LogoutUser logoutUser;
  final GetCurrentUser getCurrentUser;
  final AuthRepository authRepository;

  StreamSubscription<void>? _sessionExpirySub;

  AuthBloc({
    required this.loginWithInstagram,
    required this.logoutUser,
    required this.getCurrentUser,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);

    _sessionExpirySub = authRepository.onSessionExpired.listen((_) {
      add(const AuthSessionExpired());
    });
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final hasSession = await authRepository.hasStoredSession();
    if (!hasSession) {
      emit(const AuthUnauthenticated());
      return;
    }
    final result = await getCurrentUser(const NoParams());
    result.fold(
      (failure) => emit(AuthUnauthenticated(message: failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await loginWithInstagram(const NoParams());
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await logoutUser(const NoParams());
    emit(const AuthUnauthenticated());
  }

  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await logoutUser(const NoParams());
    emit(const AuthUnauthenticated(
      message: 'Your Instagram session expired. Please log in again.',
    ));
  }

  @override
  Future<void> close() {
    _sessionExpirySub?.cancel();
    return super.close();
  }
}
