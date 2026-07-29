import '../../../../core/usecase/usecase.dart';
import '../entities/message.dart';
import '../repositories/conversation_repository.dart';

class WatchIncomingMessages implements StreamUseCase<Message, NoParams> {
  final ConversationRepository repository;

  WatchIncomingMessages(this.repository);

  @override
  Stream<Message> call(NoParams params) => repository.watchIncomingMessages();
}
