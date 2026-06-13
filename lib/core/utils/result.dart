import '../error/failures.dart';

/// A lightweight `Either`-style result type used as the return value of
/// repositories and use cases.
///
/// A [Result] is either a [Success] carrying a value of type [T] or a
/// [FailureResult] carrying a [Failure]. This makes the failure path explicit
/// in the type signature without throwing for expected errors.
sealed class Result<T> {
  const Result();

  /// Whether this result represents a success.
  bool get isSuccess => this is Success<T>;

  /// Whether this result represents a failure.
  bool get isFailure => this is FailureResult<T>;

  /// The value if this is a [Success], otherwise `null`.
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        FailureResult<T>() => null,
      };

  /// The failure if this is a [FailureResult], otherwise `null`.
  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        FailureResult<T>(:final failure) => failure,
      };

  /// Folds the result into a single value by handling both branches.
  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T value) onSuccess,
  ) =>
      switch (this) {
        Success<T>(:final value) => onSuccess(value),
        FailureResult<T>(:final failure) => onFailure(failure),
      };

  /// Maps a successful value through [transform], preserving failures.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Success<T>(:final value) => Success(transform(value)),
        FailureResult<T>(:final failure) => FailureResult(failure),
      };
}

/// A successful [Result] carrying a [value].
class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

/// A failed [Result] carrying a [failure].
class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}

/// Convenience constructors.
Result<T> success<T>(T value) => Success(value);
Result<T> failure<T>(Failure failure) => FailureResult(failure);
