import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import 'message_model.dart';

class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.participantUsername,
    required super.participantFullName,
    required super.unreadCount,
    required super.updatedAt,
    super.participantAvatarUrl,
    super.lastMessage,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      participantUsername: json['participant_username'] as String,
      participantFullName: json['participant_full_name'] as String,
      participantAvatarUrl: json['participant_avatar_url'] as String?,
      unreadCount: json['unread_count'] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at'] as int),
      lastMessage: json['last_message'] != null
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
    );
  }

  factory ConversationModel.fromMap(Map<String, Object?> map) {
    return ConversationModel(
      id: map['id'] as String,
      participantUsername: map['participant_username'] as String,
      participantFullName: map['participant_full_name'] as String,
      participantAvatarUrl: map['participant_avatar_url'] as String?,
      unreadCount: map['unread_count'] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      lastMessage: map['last_message_id'] != null
          ? MessageModel.fromMap({
              'id': map['last_message_id'],
              'conversation_id': map['id'],
              'sender_id': map['last_message_sender_id'],
              'is_from_me': map['last_message_is_from_me'],
              'text': map['last_message_text'],
              'shared_media_json': map['last_message_shared_media_json'],
              'sent_at': map['last_message_sent_at'],
              'status': map['last_message_status'],
            })
          : null,
    );
  }

  Map<String, Object?> toMap() {
    final lm =
        lastMessage != null ? MessageModel.fromEntity(lastMessage!) : null;
    final lmMap = lm?.toMap();
    return {
      'id': id,
      'participant_username': participantUsername,
      'participant_full_name': participantFullName,
      'participant_avatar_url': participantAvatarUrl,
      'unread_count': unreadCount,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'last_message_id': lmMap?['id'],
      'last_message_sender_id': lmMap?['sender_id'],
      'last_message_is_from_me': lmMap?['is_from_me'],
      'last_message_text': lmMap?['text'],
      'last_message_shared_media_json': lmMap?['shared_media_json'],
      'last_message_sent_at': lmMap?['sent_at'],
      'last_message_status': lmMap?['status'],
    };
  }

  factory ConversationModel.fromEntity(Conversation conversation) {
    if (conversation is ConversationModel) return conversation;
    return ConversationModel(
      id: conversation.id,
      participantUsername: conversation.participantUsername,
      participantFullName: conversation.participantFullName,
      participantAvatarUrl: conversation.participantAvatarUrl,
      unreadCount: conversation.unreadCount,
      updatedAt: conversation.updatedAt,
      lastMessage: conversation.lastMessage,
    );
  }

  @override
  ConversationModel copyWith({
    Message? lastMessage,
    int? unreadCount,
    DateTime? updatedAt,
  }) {
    return ConversationModel(
      id: id,
      participantUsername: participantUsername,
      participantFullName: participantFullName,
      participantAvatarUrl: participantAvatarUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
