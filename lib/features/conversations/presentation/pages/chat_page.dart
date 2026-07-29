import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/notifications/active_conversation_tracker.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../bloc/chat/chat_bloc.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatefulWidget {
  final Conversation conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scrollController = ScrollController();
  late final ChatBloc _bloc;

  @override
  void initState() {
    super.initState();
    sl<ActiveConversationTracker>().setActive(widget.conversation.id);
    _bloc = sl<ChatBloc>()..add(ChatStarted(widget.conversation.id));
  }

  @override
  void dispose() {
    sl<ActiveConversationTracker>().setActive(null);
    _scrollController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                    widget.conversation.participantAvatarUrl != null
                        ? CachedNetworkImageProvider(
                            widget.conversation.participantAvatarUrl!)
                        : null,
                child: widget.conversation.participantAvatarUrl == null
                    ? Text(widget
                        .conversation.participantFullName.characters.first)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.conversation.participantFullName,
                        style: const TextStyle(fontSize: 15)),
                    Text(
                      '@${widget.conversation.participantUsername}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: BlocConsumer<ChatBloc, ChatState>(
          listener: (context, state) {
            if (state is ChatLoaded) _scrollToBottom();
            if (state is ChatLoaded && state.bannerMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.bannerMessage!)),
              );
            }
          },
          builder: (context, state) {
            if (state is ChatLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ChatError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(state.message, textAlign: TextAlign.center),
                ),
              );
            }
            final loaded = state as ChatLoaded;
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: loaded.messages.length,
                    itemBuilder: (context, index) {
                      final message = loaded.messages[index];
                      return MessageBubble(
                        message: message,
                        onRetry: message.status == MessageStatus.failed
                            ? () => context
                                .read<ChatBloc>()
                                .add(ChatMessageRetried(message.id))
                            : null,
                      );
                    },
                  ),
                ),
                ChatInput(
                  onSend: (text) =>
                      context.read<ChatBloc>().add(ChatMessageSent(text)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
