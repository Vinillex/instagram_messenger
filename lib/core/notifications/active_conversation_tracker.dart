/// Tracks which conversation (if any) is currently on screen, so the
/// notification listener can skip raising a notification for a chat the
/// user is already looking at.
class ActiveConversationTracker {
  String? _activeConversationId;

  void setActive(String? conversationId) {
    _activeConversationId = conversationId;
  }

  bool isActive(String conversationId) =>
      _activeConversationId == conversationId;
}
