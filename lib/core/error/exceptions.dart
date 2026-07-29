/// Exceptions thrown by data sources (remote/local). Repositories catch these
/// and translate them into [Failure]s before they reach the domain layer.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Network error']);
}

class AuthenticationException implements Exception {
  final String message;
  const AuthenticationException([this.message = 'Authentication error']);
}

class PermissionException implements Exception {
  final String message;
  const PermissionException([this.message = 'Permission error']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error']);
}

class ConversationNotFoundException implements Exception {
  final String message;
  const ConversationNotFoundException(
      [this.message = 'Conversation not found']);
}

class MessageSendException implements Exception {
  final String message;
  const MessageSendException([this.message = 'Message send failed']);
}

class RateLimitException implements Exception {
  final String message;
  const RateLimitException([this.message = 'Rate limited']);
}
