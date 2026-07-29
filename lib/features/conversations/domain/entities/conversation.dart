import 'package:equatable/equatable.dart';

import 'message.dart';

/// A DM thread between the signed-in user and one other Instagram account.
/// This app never lets you open a thread with someone who hasn't already
/// messaged you, and never exposes that person's profile beyond the name
/// and avatar Instagram already shows inside the inbox.
class Conversation extends Equatable {
  final String id;
  final String participantUsername;
  final String participantFullName;
  final String? participantAvatarUrl;
  final Message? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  const Conversation({
    required this.id,
    required this.participantUsername,
    required this.participantFullName,
    required this.unreadCount,
    required this.updatedAt,
    this.participantAvatarUrl,
    this.lastMessage,
  });

  Conversation copyWith({
    Message? lastMessage,
    int? unreadCount,
    DateTime? updatedAt,
  }) {
    return Conversation(
      id: id,
      participantUsername: participantUsername,
      participantFullName: participantFullName,
      participantAvatarUrl: participantAvatarUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        participantUsername,
        participantFullName,
        participantAvatarUrl,
        lastMessage,
        unreadCount,
        updatedAt,
      ];
}
