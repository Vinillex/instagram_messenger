import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/conversation.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/repositories/conversation_repository.dart';
import '../../../domain/usecases/get_conversations.dart';

part 'conversation_list_event.dart';
part 'conversation_list_state.dart';

class ConversationListBloc
    extends Bloc<ConversationListEvent, ConversationListState> {
  final GetConversations getConversations;
  final ConversationRepository repository;

  StreamSubscription<Message>? _incomingSub;

  ConversationListBloc({
    required this.getConversations,
    required this.repository,
  }) : super(const ConversationListInitial()) {
    on<ConversationListStarted>(_onStarted);
    on<ConversationListRefreshed>(_onRefreshed);
    on<_ConversationListMessageArrived>(_onMessageArrived);

    _incomingSub = repository.watchIncomingMessages().listen((message) {
      add(_ConversationListMessageArrived(message));
    });
  }

  Future<void> _onStarted(
    ConversationListStarted event,
    Emitter<ConversationListState> emit,
  ) async {
    emit(const ConversationListLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    ConversationListRefreshed event,
    Emitter<ConversationListState> emit,
  ) async {
    await _load(emit, forceRefresh: true);
  }

  Future<void> _load(
    Emitter<ConversationListState> emit, {
    bool forceRefresh = false,
  }) async {
    final result = await getConversations(
        GetConversationsParams(forceRefresh: forceRefresh));
    result.fold(
      (failure) {
        final current = state;
        if (current is ConversationListLoaded) {
          emit(ConversationListLoaded(current.conversations,
              bannerMessage: failure.message));
        } else {
          emit(ConversationListError(failure.message));
        }
      },
      (conversations) => emit(ConversationListLoaded(conversations)),
    );
  }

  void _onMessageArrived(
    _ConversationListMessageArrived event,
    Emitter<ConversationListState> emit,
  ) {
    final current = state;
    if (current is! ConversationListLoaded) return;

    final message = event.message;
    final updated = current.conversations.map((c) {
      if (c.id != message.conversationId) return c;
      return c.copyWith(
        lastMessage: message,
        updatedAt: message.sentAt,
        unreadCount: message.isFromMe ? c.unreadCount : c.unreadCount + 1,
      );
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    emit(ConversationListLoaded(updated));
  }

  @override
  Future<void> close() {
    _incomingSub?.cancel();
    return super.close();
  }
}
