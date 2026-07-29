import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/conversation.dart';
import '../entities/message.dart';

abstract class ConversationRepository {
  /// Returns the signed-in user's conversation list. Falls back to the
  /// local cache when offline instead of failing outright.
  Future<Either<Failure, List<Conversation>>> getConversations({
    bool forceRefresh = false,
  });

  /// Returns full message history for one conversation, cache-first.
  Future<Either<Failure, List<Message>>> getMessages(
    String conversationId, {
    bool forceRefresh = false,
  });

  /// Sends a text message. Returns the message in its final (sent/failed)
  /// state; the bloc is responsible for showing an optimistic "sending"
  /// bubble immediately.
  Future<Either<Failure, Message>> sendMessage({
    required String conversationId,
    required String text,
  });

  Future<Either<Failure, void>> markConversationRead(String conversationId);

  /// Live stream of every new message that arrives for the signed-in user,
  /// across all conversations. Consumers filter by conversationId as
  /// needed. Every emitted message has already been written to the local
  /// cache before it reaches this stream.
  Stream<Message> watchIncomingMessages();
}
