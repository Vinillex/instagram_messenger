part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  final String conversationId;

  const ChatStarted(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}

class ChatMessageSent extends ChatEvent {
  final String text;

  const ChatMessageSent(this.text);

  @override
  List<Object?> get props => [text];
}

class ChatMessageRetried extends ChatEvent {
  final String tempMessageId;

  const ChatMessageRetried(this.tempMessageId);

  @override
  List<Object?> get props => [tempMessageId];
}

class _ChatMessageArrived extends ChatEvent {
  final Message message;

  const _ChatMessageArrived(this.message);

  @override
  List<Object?> get props => [message];
}
