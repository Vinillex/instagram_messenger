import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'core/notifications/active_conversation_tracker.dart';
import 'core/notifications/notification_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/conversations/domain/entities/shared_media.dart';
import 'features/conversations/domain/repositories/conversation_repository.dart';
import 'features/conversations/domain/usecases/get_conversations.dart';
import 'features/conversations/presentation/pages/chat_page.dart';
import 'features/conversations/presentation/pages/conversation_list_page.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class InstaMessengerApp extends StatelessWidget {
  const InstaMessengerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'DM Companion',
        debugShowCheckedModeBanner: false,
        theme:
            ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.deepPurple,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const _NotificationGateway(child: ConversationListPage());
        }
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return const LoginPage();
      },
    );
  }
}

/// Bridges new-message events to the OS notification tray for as long as
/// the app process is alive, and routes a tapped notification straight to
/// the relevant chat. Skips the active conversation so you don't get
/// notified about a message you're already reading.
class _NotificationGateway extends StatefulWidget {
  final Widget child;

  const _NotificationGateway({required this.child});

  @override
  State<_NotificationGateway> createState() => _NotificationGatewayState();
}

class _NotificationGatewayState extends State<_NotificationGateway> {
  StreamSubscription? _subscription;
  Map<String, String> _displayNames = {};

  @override
  void initState() {
    super.initState();
    _bootstrapNotifications();
  }

  Future<void> _bootstrapNotifications() async {
    await sl<NotificationService>()
        .initialize(onTapped: _handleNotificationTap);
    await sl<NotificationService>().requestPermissions();
    await _refreshDisplayNames();

    _subscription =
        sl<ConversationRepository>().watchIncomingMessages().listen((message) {
      if (message.isFromMe) return;
      if (sl<ActiveConversationTracker>().isActive(message.conversationId)) {
        return;
      }

      final senderName = _displayNames[message.conversationId] ?? 'New message';
      final preview = message.sharedMedia != null
          ? 'Shared a ${message.sharedMedia!.type == SharedMediaType.reel ? 'reel' : 'post'}'
          : (message.text ?? '');

      sl<NotificationService>().showNewMessageNotification(
        conversationId: message.conversationId,
        senderName: senderName,
        preview: preview,
      );

      if (!_displayNames.containsKey(message.conversationId)) {
        _refreshDisplayNames();
      }
    });
  }

  Future<void> _refreshDisplayNames() async {
    final result = await sl<GetConversations>()(const GetConversationsParams());
    result.fold((_) {}, (conversations) {
      if (!mounted) return;
      setState(() {
        _displayNames = {
          for (final c in conversations) c.id: c.participantFullName
        };
      });
    });
  }

  Future<void> _handleNotificationTap(String? conversationId) async {
    if (conversationId == null) return;
    final result = await sl<GetConversations>()(const GetConversationsParams());
    result.fold((_) {}, (conversations) {
      for (final c in conversations) {
        if (c.id == conversationId) {
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => ChatPage(conversation: c)),
          );
          return;
        }
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
