import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';

class SendMessage implements UseCase<Message, SendMessageParams> {
  final ConversationRepository repository;

  SendMessage(this.repository);

  @override
  Future<Either<Failure, Message>> call(SendMessageParams params) {
    return repository.sendMessage(
      conversationId: params.conversationId,
      text: params.text,
    );
  }
}

class SendMessageParams extends Equatable {
  final String conversationId;
  final String text;

  const SendMessageParams({required this.conversationId, required this.text});

  @override
  List<Object?> get props => [conversationId, text];
}
