import 'dart:convert';

import '../../domain/entities/message.dart';
import 'shared_media_model.dart';

class MessageModel extends Message {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    required super.isFromMe,
    required super.sentAt,
    required super.status,
    super.text,
    super.sharedMedia,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      isFromMe: json['is_from_me'] as bool,
      text: json['text'] as String?,
      sharedMedia: json['shared_media'] != null
          ? SharedMediaModel.fromJson(
              json['shared_media'] as Map<String, dynamic>)
          : null,
      sentAt: DateTime.fromMillisecondsSinceEpoch(json['sent_at'] as int),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversation_id': conversationId,
        'sender_id': senderId,
        'is_from_me': isFromMe,
        'text': text,
        'shared_media': sharedMedia != null
            ? SharedMediaModel.fromEntity(sharedMedia!).toJson()
            : null,
        'sent_at': sentAt.millisecondsSinceEpoch,
        'status': status.name,
      };

  factory MessageModel.fromMap(Map<String, Object?> map) {
    final sharedMediaJson = map['shared_media_json'] as String?;
    return MessageModel(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      isFromMe: (map['is_from_me'] as int) == 1,
      text: map['text'] as String?,
      sharedMedia: sharedMediaJson != null
          ? SharedMediaModel.fromJson(
              jsonDecode(sharedMediaJson) as Map<String, dynamic>)
          : null,
      sentAt: DateTime.fromMillisecondsSinceEpoch(map['sent_at'] as int),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => MessageStatus.sent,
      ),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'conversation_id': conversationId,
        'sender_id': senderId,
        'is_from_me': isFromMe ? 1 : 0,
        'text': text,
        'shared_media_json': sharedMedia != null
            ? jsonEncode(SharedMediaModel.fromEntity(sharedMedia!).toJson())
            : null,
        'sent_at': sentAt.millisecondsSinceEpoch,
        'status': status.name,
      };

  factory MessageModel.fromEntity(Message message) {
    if (message is MessageModel) return message;
    return MessageModel(
      id: message.id,
      conversationId: message.conversationId,
      senderId: message.senderId,
      isFromMe: message.isFromMe,
      text: message.text,
      sharedMedia: message.sharedMedia,
      sentAt: message.sentAt,
      status: message.status,
    );
  }

  @override
  MessageModel copyWith({MessageStatus? status, String? id}) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId,
      senderId: senderId,
      isFromMe: isFromMe,
      text: text,
      sharedMedia: sharedMedia,
      sentAt: sentAt,
      status: status ?? this.status,
    );
  }
}
