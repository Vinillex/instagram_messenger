import 'dart:async';
import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/shared_media.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../models/shared_media_model.dart';

/// Talks to the Instagram Graph API's `/me/conversations` and
/// `/{conversation-id}/messages` endpoints. Swap [MockConversationRemoteDataSource]
/// for a real implementation backed by [DioClient] once a Business/Creator
/// account with Instagram Messaging access is available — the repository
/// and everything above it is written against this interface only.
abstract class ConversationRemoteDataSource {
  Future<List<ConversationModel>> getConversations();

  Future<List<MessageModel>> getMessages(String conversationId);

  Future<MessageModel> sendMessage({
    required String conversationId,
    required String text,
  });

  /// Real-time feed of new messages for the signed-in user (in production
  /// this would be driven by the Graph API webhook subscription).
  Stream<MessageModel> get incomingMessages;

  void dispose();
}

class MockConversationRemoteDataSource implements ConversationRemoteDataSource {
  final _uuid = const Uuid();
  final _random = Random();
  final _incomingController = StreamController<MessageModel>.broadcast();
  Timer? _simulationTimer;

  late final Map<String, ConversationModel> _conversations;
  late final Map<String, List<MessageModel>> _messagesByConversation;

  MockConversationRemoteDataSource() {
    _seed();
    _startIncomingMessageSimulation();
  }

  @override
  Stream<MessageModel> get incomingMessages => _incomingController.stream;

  @override
  Future<List<ConversationModel>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 700));
    _maybeThrowTransient();
    return _conversations.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _maybeThrowTransient();
    final messages = _messagesByConversation[conversationId];
    if (messages == null) {
      throw const ConversationNotFoundException();
    }
    return List.unmodifiable(messages);
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (!_conversations.containsKey(conversationId)) {
      throw const ConversationNotFoundException();
    }
    if (_random.nextDouble() < 0.08) {
      throw const MessageSendException();
    }

    final message = MessageModel(
      id: _uuid.v4(),
      conversationId: conversationId,
      senderId: AppConstants.mockCurrentUserId,
      isFromMe: true,
      text: text,
      sentAt: DateTime.now(),
      status: MessageStatus.sent,
    );

    _messagesByConversation.putIfAbsent(conversationId, () => []).add(message);
    final convo = _conversations[conversationId]!;
    _conversations[conversationId] =
        convo.copyWith(lastMessage: message, updatedAt: message.sentAt);

    return message;
  }

  void _maybeThrowTransient() {
    if (_random.nextDouble() < 0.03) {
      throw const ServerException('Instagram is temporarily unavailable.');
    }
  }

  void _startIncomingMessageSimulation() {
    _simulationTimer = Timer.periodic(const Duration(seconds: 40), (_) {
      if (_conversations.isEmpty) return;
      final convoList = _conversations.values.toList();
      final convo = convoList[_random.nextInt(convoList.length)];

      final replies = [
        "haha that's wild",
        'omg no way',
        'sending this to the group chat',
        'did you see the game last night?',
        'lmk when you land',
        'ok but actually thank you',
      ];
      final message = MessageModel(
        id: _uuid.v4(),
        conversationId: convo.id,
        senderId: convo.id,
        isFromMe: false,
        text: replies[_random.nextInt(replies.length)],
        sentAt: DateTime.now(),
        status: MessageStatus.delivered,
      );

      _messagesByConversation.putIfAbsent(convo.id, () => []).add(message);
      _conversations[convo.id] = convo.copyWith(
        lastMessage: message,
        updatedAt: message.sentAt,
        unreadCount: convo.unreadCount + 1,
      );

      if (!_incomingController.isClosed) {
        _incomingController.add(message);
      }
    });
  }

  void _seed() {
    final now = DateTime.now();

    final sharedReel = SharedMediaModel(
      mediaId: 'reel_18000000000000001',
      type: SharedMediaType.reel,
      thumbnailUrl: 'https://picsum.photos/seed/reel1/400/700',
      ownerUsername: 'travel.diaries',
      permalink: 'https://www.instagram.com/reel/Cxxxxxxxxxx/',
      caption: 'this is exactly the vibe for our trip 😭',
    );
    final sharedPost = SharedMediaModel(
      mediaId: 'post_18000000000000002',
      type: SharedMediaType.post,
      thumbnailUrl: 'https://picsum.photos/seed/post1/500/500',
      ownerUsername: 'foodie.picks',
      permalink: 'https://www.instagram.com/p/Cyyyyyyyyyy/',
      caption: 'we need to try this place',
    );

    final conversations = <String, ConversationModel>{};
    final messages = <String, List<MessageModel>>{};

    void addConversation({
      required String id,
      required String username,
      required String fullName,
      required List<MessageModel> convoMessages,
      required int unread,
    }) {
      messages[id] = convoMessages;
      conversations[id] = ConversationModel(
        id: id,
        participantUsername: username,
        participantFullName: fullName,
        participantAvatarUrl: 'https://i.pravatar.cc/150?u=$id',
        unreadCount: unread,
        updatedAt: convoMessages.last.sentAt,
        lastMessage: convoMessages.last,
      );
    }

    addConversation(
      id: 'convo_priya',
      username: 'priya.k',
      fullName: 'Priya Kapoor',
      unread: 2,
      convoMessages: [
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_priya',
          senderId: 'convo_priya',
          isFromMe: false,
          text: 'are we still on for saturday?',
          sentAt: now.subtract(const Duration(hours: 5)),
          status: MessageStatus.read,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_priya',
          senderId: AppConstants.mockCurrentUserId,
          isFromMe: true,
          text: 'yes! also check this out',
          sentAt: now.subtract(const Duration(hours: 4, minutes: 55)),
          status: MessageStatus.read,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_priya',
          senderId: AppConstants.mockCurrentUserId,
          isFromMe: true,
          sharedMedia: sharedReel,
          sentAt: now.subtract(const Duration(hours: 4, minutes: 54)),
          status: MessageStatus.read,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_priya',
          senderId: 'convo_priya',
          isFromMe: false,
          text: 'stopppp I need to go',
          sentAt: now.subtract(const Duration(minutes: 20)),
          status: MessageStatus.delivered,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_priya',
          senderId: 'convo_priya',
          isFromMe: false,
          text: 'book it rn',
          sentAt: now.subtract(const Duration(minutes: 19)),
          status: MessageStatus.delivered,
        ),
      ],
    );

    addConversation(
      id: 'convo_arjun',
      username: 'arjun.codes',
      fullName: 'Arjun Mehta',
      unread: 0,
      convoMessages: [
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_arjun',
          senderId: 'convo_arjun',
          isFromMe: false,
          sharedMedia: sharedPost,
          sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          status: MessageStatus.read,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_arjun',
          senderId: AppConstants.mockCurrentUserId,
          isFromMe: true,
          text: "let's go this weekend",
          sentAt: now.subtract(const Duration(days: 1, hours: 1)),
          status: MessageStatus.read,
        ),
      ],
    );

    addConversation(
      id: 'convo_neha',
      username: 'neha.writes',
      fullName: 'Neha Verma',
      unread: 1,
      convoMessages: [
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_neha',
          senderId: 'convo_neha',
          isFromMe: false,
          text: 'loved your last post!',
          sentAt: now.subtract(const Duration(days: 3)),
          status: MessageStatus.read,
        ),
        MessageModel(
          id: _uuid.v4(),
          conversationId: 'convo_neha',
          senderId: 'convo_neha',
          isFromMe: false,
          text: 'when are you posting the next one?',
          sentAt: now.subtract(const Duration(minutes: 3)),
          status: MessageStatus.delivered,
        ),
      ],
    );

    _conversations = conversations;
    _messagesByConversation = messages;
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _incomingController.close();
  }
}
