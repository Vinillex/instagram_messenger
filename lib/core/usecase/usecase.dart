import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// A use case that takes [Params] and returns [Either] a [Failure] or [T].
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// A use case that exposes a live [Stream], used for things like watching
/// incoming messages instead of one-shot requests.
abstract class StreamUseCase<T, Params> {
  Stream<T> call(Params params);
}

/// Marker type for use cases that take no parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
