import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

class GetConversations
    implements UseCase<List<Conversation>, GetConversationsParams> {
  final ConversationRepository repository;

  GetConversations(this.repository);

  @override
  Future<Either<Failure, List<Conversation>>> call(
      GetConversationsParams params) {
    return repository.getConversations(forceRefresh: params.forceRefresh);
  }
}

class GetConversationsParams extends Equatable {
  final bool forceRefresh;

  const GetConversationsParams({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}
