import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const ConversationTile(
      {super.key, required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        backgroundImage: conversation.participantAvatarUrl != null
            ? CachedNetworkImageProvider(conversation.participantAvatarUrl!)
            : null,
        child: conversation.participantAvatarUrl == null
            ? Text(conversation.participantFullName.characters.first)
            : null,
      ),
      title: Text(
        conversation.participantFullName,
        style: TextStyle(
            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500),
      ),
      subtitle: Text(
        _preview(conversation.lastMessage),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: hasUnread
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatTimestamp(conversation.updatedAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          if (hasUnread)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${conversation.unreadCount}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _preview(Message? message) {
    if (message == null) return 'No messages yet';
    final prefix = message.isFromMe ? 'You: ' : '';
    if (message.sharedMedia != null) {
      final label = message.sharedMedia!.type.name == 'reel' ? 'Reel' : 'post';
      return '$prefix Shared a $label';
    }
    return '$prefix${message.text ?? ''}';
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final isToday = now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day;
    if (isToday) return DateFormat.jm().format(dateTime);
    final diff = now.difference(dateTime).inDays;
    if (diff < 7) return DateFormat.E().format(dateTime);
    return DateFormat.yMd().format(dateTime);
  }
}
