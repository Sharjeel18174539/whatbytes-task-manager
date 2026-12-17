import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/error/failures.dart';
import 'package:task_manager/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_manager/features/auth/domain/entities/app_user.dart';
import 'package:task_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:task_manager/features/auth/domain/usecases/auth_usecases.dart';
import 'package:task_manager/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  const user = AppUser(uid: 'u1', email: 'laura@gmail.com');

  setUp(() => repo = MockAuthRepository());

  AuthBloc build() => AuthBloc(
    watchAuthState: WatchAuthState(repo),
    signIn: SignIn(repo),
    signUp: SignUp(repo),
    sendPasswordReset: SendPasswordReset(repo),
    signOut: SignOut(repo),
  );

  blocTest<AuthBloc, AuthState>(
    'follows the auth stream',
    setUp: () => when(
      () => repo.authStateChanges(),
    ).thenAnswer((_) => Stream.fromIterable([null, user])),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated),
      const AuthState(status: AuthStatus.authenticated, user: user),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'shows the error for invalid credentials',
    setUp: () =>
        when(
          () => repo.signIn(email: 'laura@gmail.com', password: 'wrong'),
        ).thenAnswer(
          (_) async => const Left(AuthFailure('Incorrect email or password.')),
        ),
    build: build,
    act: (b) => b.add(const SignInRequested(' laura@gmail.com ', 'wrong')),
    expect: () => [
      const AuthState(isSubmitting: true),
      const AuthState(errorMessage: 'Incorrect email or password.'),
    ],
  );

  test('maps Firebase error codes to readable messages', () {
    expect(
      FirebaseAuthDataSource.messageForCode('invalid-credential'),
      'Incorrect email or password.',
    );
    expect(
      FirebaseAuthDataSource.messageForCode('email-already-in-use'),
      'An account already exists with this email.',
    );
    expect(
      FirebaseAuthDataSource.messageForCode('weak-password'),
      contains('6 characters'),
    );
  });
}
