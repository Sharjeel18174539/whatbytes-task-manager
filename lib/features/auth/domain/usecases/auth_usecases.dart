import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class Credentials extends Equatable {
  const Credentials({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class WatchAuthState {
  const WatchAuthState(this._repository);
  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}

class SignIn implements UseCase<AppUser, Credentials> {
  const SignIn(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(Credentials params) =>
      _repository.signIn(email: params.email.trim(), password: params.password);
}

class SignUp implements UseCase<AppUser, Credentials> {
  const SignUp(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(Credentials params) =>
      _repository.signUp(email: params.email.trim(), password: params.password);
}

class SendPasswordReset implements UseCase<Unit, String> {
  const SendPasswordReset(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repository.sendPasswordReset(email.trim());
}

class SignOut implements UseCase<Unit, NoParams> {
  const SignOut(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signOut();
}
