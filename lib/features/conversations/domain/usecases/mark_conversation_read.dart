import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/conversation_repository.dart';

class MarkConversationRead implements UseCase<void, String> {
  final ConversationRepository repository;

  MarkConversationRead(this.repository);

  @override
  Future<Either<Failure, void>> call(String conversationId) {
    return repository.markConversationRead(conversationId);
  }
}
