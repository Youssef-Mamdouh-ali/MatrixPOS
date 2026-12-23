import 'failure.dart';

sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Ok<T>;
  const factory Result.failure(Failure failure) = Err<T>;

  bool get isSuccess => this is Ok<T>;
  bool get isFailure => this is Err<T>;

  T? get dataOrNull => switch (this) {
    Ok<T>(:final data) => data,
    Err<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Ok<T>() => null,
    Err<T>(:final failure) => failure,
  };

  String? get errorOrNull => failureOrNull?.message;
}

final class Ok<T> extends Result<T> {
  final T data;
  const Ok(this.data);
}

final class Err<T> extends Result<T> {
  final Failure failure;
  const Err(this.failure);
}