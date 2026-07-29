import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/repositories/conversation_repository.dart';
import '../../../domain/usecases/get_messages.dart';
import '../../../domain/usecases/mark_conversation_read.dart';
import '../../../domain/usecases/send_message.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetMessages getMessages;
  final SendMessage sendMessage;
  final MarkConversationRead markConversationRead;
  final ConversationRepository repository;

  final _uuid = const Uuid();
  late final String conversationId;
  StreamSubscription<Message>? _incomingSub;

  ChatBloc({
    required this.getMessages,
    required this.sendMessage,
    required this.markConversationRead,
    required this.repository,
  }) : super(const ChatLoading()) {
    on<ChatStarted>(_onStarted);
    on<ChatMessageSent>(_onMessageSent);
    on<ChatMessageRetried>(_onMessageRetried);
    on<_ChatMessageArrived>(_onMessageArrived);
  }

  Future<void> _onStarted(ChatStarted event, Emitter<ChatState> emit) async {
    conversationId = event.conversationId;
    emit(const ChatLoading());

    _incomingSub = repository.watchIncomingMessages().listen((message) {
      if (message.conversationId == conversationId) {
        add(_ChatMessageArrived(message));
      }
    });

    final result =
        await getMessages(GetMessagesParams(conversationId: conversationId));
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (messages) => emit(ChatLoaded(messages)),
    );

    await markConversationRead(conversationId);
  }

  Future<void> _onMessageSent(
      ChatMessageSent event, Emitter<ChatState> emit) async {
    final current = state;
    if (current is! ChatLoaded) return;

    final tempId = 'temp_${_uuid.v4()}';
    final optimistic = Message(
      id: tempId,
      conversationId: conversationId,
      senderId: AppConstants.mockCurrentUserId,
      isFromMe: true,
      text: event.text,
      sentAt: DateTime.now(),
      status: MessageStatus.sending,
    );

    emit(ChatLoaded([...current.messages, optimistic]));

    final result = await sendMessage(
      SendMessageParams(conversationId: conversationId, text: event.text),
    );

    final latest = state;
    if (latest is! ChatLoaded) return;

    result.fold(
      (failure) {
        emit(ChatLoaded(
          _replace(latest.messages, tempId,
              optimistic.copyWith(status: MessageStatus.failed)),
          bannerMessage: failure.message,
        ));
      },
      (sent) {
        emit(ChatLoaded(_replace(latest.messages, tempId, sent)));
      },
    );
  }

  Future<void> _onMessageRetried(
    ChatMessageRetried event,
    Emitter<ChatState> emit,
  ) async {
    final current = state;
    if (current is! ChatLoaded) return;
    Message? failedMessage;
    for (final m in current.messages) {
      if (m.id == event.tempMessageId) {
        failedMessage = m;
        break;
      }
    }
    if (failedMessage == null || failedMessage.text == null) return;
    final Message originalMessage = failedMessage;

    emit(ChatLoaded(_replace(
      current.messages,
      event.tempMessageId,
      originalMessage.copyWith(status: MessageStatus.sending),
    )));

    final result = await sendMessage(
      SendMessageParams(
          conversationId: conversationId, text: originalMessage.text!),
    );

    final latest = state;
    if (latest is! ChatLoaded) return;

    result.fold(
      (failure) => emit(ChatLoaded(
        _replace(
          latest.messages,
          event.tempMessageId,
          originalMessage.copyWith(status: MessageStatus.failed),
        ),
        bannerMessage: failure.message,
      )),
      (sent) => emit(
          ChatLoaded(_replace(latest.messages, event.tempMessageId, sent))),
    );
  }

  void _onMessageArrived(_ChatMessageArrived event, Emitter<ChatState> emit) {
    final current = state;
    if (current is! ChatLoaded) return;
    if (current.messages.any((m) => m.id == event.message.id)) return;
    emit(ChatLoaded([...current.messages, event.message]));
    markConversationRead(conversationId);
  }

  List<Message> _replace(
      List<Message> messages, String id, Message replacement) {
    return messages.map((m) => m.id == id ? replacement : m).toList();
  }

  @override
  Future<void> close() {
    _incomingSub?.cancel();
    return super.close();
  }
}
