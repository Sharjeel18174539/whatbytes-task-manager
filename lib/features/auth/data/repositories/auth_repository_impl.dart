import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  }) => _run(() => _remote.signIn(email, password));

  @override
  Future<Either<Failure, AppUser>> signUp({
    required String email,
    required String password,
  }) => _run(() => _remote.signUp(email, password));

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) =>
      _run(() async {
        await _remote.sendPasswordReset(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> signOut() => _run(() async {
    await _remote.signOut();
    return unit;
  });

  Future<Either<Failure, T>> _run<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    }
  }
}
