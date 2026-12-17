import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// A use case that returns a single result.
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// A use case that returns a stream of results.
abstract class StreamUseCase<T, Params> {
  Stream<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
