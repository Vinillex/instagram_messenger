import 'package:equatable/equatable.dart';

import 'shared_media.dart';

enum MessageStatus { sending, sent, delivered, read, failed }

class Message extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final bool isFromMe;
  final String? text;
  final SharedMedia? sharedMedia;
  final DateTime sentAt;
  final MessageStatus status;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.isFromMe,
    required this.sentAt,
    required this.status,
    this.text,
    this.sharedMedia,
  });

  Message copyWith({MessageStatus? status, String? id}) {
    return Message(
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

  @override
  List<Object?> get props => [
        id,
        conversationId,
        senderId,
        isFromMe,
        text,
        sharedMedia,
        sentAt,
        status
      ];
}
