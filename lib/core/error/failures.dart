/// Domain-level failures returned by repositories and use cases.
///
/// Failures are part of the domain contract (the "expected" error path) and
/// are surfaced through [Result], whereas [Exception]s represent unexpected
/// programming/infrastructure errors.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A local database / persistence error.
class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'A database error occurred.']);
}

/// User input violated a domain rule (e.g. points out of range).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A requested entity could not be found.
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The requested item was not found.']);
}

/// The user has insufficient points to perform the action.
class InsufficientPointsFailure extends Failure {
  const InsufficientPointsFailure(this.shortfall)
      : super('Not enough points. You need $shortfall more.');

  /// How many additional points are required.
  final int shortfall;
}

/// Network error while talking to an AI provider.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

/// AI provider is not configured (missing/invalid API key).
class AiNotConfiguredFailure extends Failure {
  const AiNotConfiguredFailure([
    super.message = 'AI is not configured. Add an API key in Settings.',
  ]);
}

/// An error returned by the remote AI provider.
class AiProviderFailure extends Failure {
  const AiProviderFailure(super.message);
}
