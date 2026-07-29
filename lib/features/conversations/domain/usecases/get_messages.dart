import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';

class GetMessages implements UseCase<List<Message>, GetMessagesParams> {
  final ConversationRepository repository;

  GetMessages(this.repository);

  @override
  Future<Either<Failure, List<Message>>> call(GetMessagesParams params) {
    return repository.getMessages(
      params.conversationId,
      forceRefresh: params.forceRefresh,
    );
  }
}

class GetMessagesParams extends Equatable {
  final String conversationId;
  final bool forceRefresh;

  const GetMessagesParams(
      {required this.conversationId, this.forceRefresh = false});

  @override
  List<Object?> get props => [conversationId, forceRefresh];
}
