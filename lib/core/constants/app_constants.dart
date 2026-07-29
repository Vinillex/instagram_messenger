class AppConstants {
  AppConstants._();

  /// Shared between the mock auth and conversation data sources so a
  /// message's `senderId` can be checked against "me" consistently.
  static const String mockCurrentUserId = 'me_17841400000000000';

  static const String newMessageNotificationChannelId = 'dm_messages';
  static const String newMessageNotificationChannelName = 'Direct messages';
  static const String newMessageNotificationChannelDescription =
      'Notifications for new Instagram direct messages';
}
