import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insta_messenger/core/error/failures.dart';
import 'package:insta_messenger/features/conversations/domain/entities/message.dart';
import 'package:insta_messenger/features/conversations/domain/repositories/conversation_repository.dart';
import 'package:insta_messenger/features/conversations/domain/usecases/get_messages.dart';
import 'package:insta_messenger/features/conversations/domain/usecases/mark_conversation_read.dart';
import 'package:insta_messenger/features/conversations/domain/usecases/send_message.dart';
import 'package:insta_messenger/features/conversations/presentation/bloc/chat/chat_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockConversationRepository extends Mock
    implements ConversationRepository {}

void main() {
  late MockConversationRepository repository;
  late GetMessages getMessages;
  late SendMessage sendMessage;
  late MarkConversationRead markConversationRead;

  final existingMessage = Message(
    id: 'm1',
    conversationId: 'convo_1',
    senderId: 'convo_1',
    isFromMe: false,
    text: 'hey',
    sentAt: DateTime(2026, 1, 1),
    status: MessageStatus.read,
  );

  setUp(() {
    repository = MockConversationRepository();
    getMessages = GetMessages(repository);
    sendMessage = SendMessage(repository);
    markConversationRead = MarkConversationRead(repository);

    when(() => repository.watchIncomingMessages())
        .thenAnswer((_) => const Stream<Message>.empty());
    when(() => repository.markConversationRead(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => repository.getMessages('convo_1'))
        .thenAnswer((_) async => Right([existingMessage]));
  });

  ChatBloc buildBloc() => ChatBloc(
        getMessages: getMessages,
        sendMessage: sendMessage,
        markConversationRead: markConversationRead,
        repository: repository,
      );

  blocTest<ChatBloc, ChatState>(
    'loads history and marks the conversation read on start',
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatStarted('convo_1')),
    expect: () => [
      const ChatLoading(),
      ChatLoaded([existingMessage]),
    ],
    verify: (_) =>
        verify(() => repository.markConversationRead('convo_1')).called(1),
  );

  blocTest<ChatBloc, ChatState>(
    'sending a message shows it optimistically then replaces it once sent',
    setUp: () {
      when(() => repository.sendMessage(conversationId: 'convo_1', text: 'yo'))
          .thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return Right(Message(
          id: 'real_id',
          conversationId: 'convo_1',
          senderId: 'me',
          isFromMe: true,
          text: 'yo',
          sentAt: DateTime(2026, 1, 2),
          status: MessageStatus.sent,
        ));
      });
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const ChatStarted('convo_1'));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      bloc.add(const ChatMessageSent('yo'));
    },
    wait: const Duration(milliseconds: 30),
    verify: (bloc) {
      final state = bloc.state as ChatLoaded;
      expect(state.messages.length, 2);
      expect(state.messages.last.status, MessageStatus.sent);
      expect(state.messages.last.id, 'real_id');
    },
  );

  blocTest<ChatBloc, ChatState>(
    'a failed send is marked failed and can be retried successfully',
    setUp: () {
      var attempt = 0;
      when(() => repository.sendMessage(
          conversationId: 'convo_1', text: 'retry me')).thenAnswer((_) async {
        attempt++;
        if (attempt == 1) {
          return const Left(MessageSendFailure('nope'));
        }
        return Right(Message(
          id: 'real_retry_id',
          conversationId: 'convo_1',
          senderId: 'me',
          isFromMe: true,
          text: 'retry me',
          sentAt: DateTime(2026, 1, 3),
          status: MessageStatus.sent,
        ));
      });
    },
    build: buildBloc,
    act: (bloc) async {
      bloc.add(const ChatStarted('convo_1'));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      bloc.add(const ChatMessageSent('retry me'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final failedId = (bloc.state as ChatLoaded)
          .messages
          .firstWhere((m) => m.status == MessageStatus.failed)
          .id;
      bloc.add(ChatMessageRetried(failedId));
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      final state = bloc.state as ChatLoaded;
      expect(
          state.messages.any((m) => m.status == MessageStatus.failed), isFalse);
      expect(state.messages.any((m) => m.id == 'real_retry_id'), isTrue);
    },
  );
}
