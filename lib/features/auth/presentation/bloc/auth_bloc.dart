import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._watchAuthState,
    required this._signIn,
    required this._signUp,
    required this._sendPasswordReset,
    required this._signOut,
  }) : super(const AuthState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<SignInRequested>(_onSignIn);
    on<SignUpRequested>(_onSignUp);
    on<PasswordResetRequested>(_onPasswordReset);
    on<SignOutRequested>(_onSignOut);
    on<AuthMessageCleared>(
      (_, emit) => emit(state.copyWith(clearMessages: true)),
    );
  }

  final WatchAuthState _watchAuthState;
  final SignIn _signIn;
  final SignUp _signUp;
  final SendPasswordReset _sendPasswordReset;
  final SignOut _signOut;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) {
    return emit.forEach<AppUser?>(
      _watchAuthState(),
      onData: (user) => user == null
          ? state.copyWith(
              status: AuthStatus.unauthenticated,
              clearUser: true,
              isSubmitting: false,
            )
          : state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              isSubmitting: false,
              clearMessages: true,
            ),
    );
  }

  Future<void> _onSignIn(SignInRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    final result = await _signIn(
      Credentials(email: event.email, password: event.password),
    );
    result.fold(
      (f) => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      // The auth stream moves us to [AuthStatus.authenticated].
      (_) => emit(state.copyWith(isSubmitting: false)),
    );
  }

  Future<void> _onSignUp(SignUpRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    final result = await _signUp(
      Credentials(email: event.email, password: event.password),
    );
    result.fold(
      (f) => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) => emit(state.copyWith(isSubmitting: false)),
    );
  }

  Future<void> _onPasswordReset(
    PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    final result = await _sendPasswordReset(event.email);
    result.fold(
      (f) => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) => emit(
        state.copyWith(
          isSubmitting: false,
          infoMessage: 'Password reset link sent to ${event.email.trim()}.',
        ),
      ),
    );
  }

  Future<void> _onSignOut(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _signOut(const NoParams());
    result.fold((f) => emit(state.copyWith(errorMessage: f.message)), (_) {});
  }
}
