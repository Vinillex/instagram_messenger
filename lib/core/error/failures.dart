import 'package:equatable/equatable.dart';

/// Base type for all recoverable failures surfaced to the presentation layer.
///
/// Data sources throw [Exception]s; repositories catch them and convert them
/// into a [Failure] so the domain/presentation layers never depend on
/// networking or storage details.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Showing cached data.',
  ]);
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure([
    super.message = 'Your Instagram session has expired. Please log in again.',
  ]);
}

class PermissionFailure extends Failure {
  const PermissionFailure([
    super.message =
        'Instagram did not grant messaging permission for this account.',
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local data.']);
}

class ConversationNotFoundFailure extends Failure {
  const ConversationNotFoundFailure([
    super.message = 'This conversation is no longer available.',
  ]);
}

class MessageSendFailure extends Failure {
  const MessageSendFailure([
    super.message = 'Message could not be sent. It will retry automatically.',
  ]);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([
    super.message =
        'Instagram is rate-limiting requests. Please wait a moment.',
  ]);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
