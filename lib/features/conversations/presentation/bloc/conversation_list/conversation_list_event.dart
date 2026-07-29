part of 'conversation_list_bloc.dart';

abstract class ConversationListEvent extends Equatable {
  const ConversationListEvent();

  @override
  List<Object?> get props => [];
}

class ConversationListStarted extends ConversationListEvent {
  const ConversationListStarted();
}

class ConversationListRefreshed extends ConversationListEvent {
  const ConversationListRefreshed();
}

class _ConversationListMessageArrived extends ConversationListEvent {
  final Message message;

  const _ConversationListMessageArrived(this.message);

  @override
  List<Object?> get props => [message];
}
