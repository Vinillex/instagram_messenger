/// Central place for the Instagram Graph API surface this app is built
/// against. The app currently talks to a mocked remote data source (see
/// `MockAuthRemoteDataSource` / `MockConversationRemoteDataSource`), but the
/// [DioClient] and repositories are already shaped around these real
/// endpoints so a production backend can be dropped in without touching
/// domain or presentation code.
///
/// Requirements for the real integration (documented, not implemented here):
/// - Instagram account must be converted to a Business or Creator account.
/// - The account must be linked to a Facebook Page.
/// - A Meta Developer App with Instagram Business Login configured and the
///   `instagram_manage_messages` / `instagram_business_basic` permissions
///   approved via App Review.
/// - A webhook subscribed to `messages` for real-time delivery, with the
///   24h-since-last-customer-message send window enforced server-side.
class ApiEndpoints {
  ApiEndpoints._();

  static const String graphApiBase = 'https://graph.instagram.com/v22.0';
  static const String oauthAuthorize =
      'https://www.instagram.com/oauth/authorize';
  static const String oauthAccessToken =
      'https://api.instagram.com/oauth/access_token';

  static const String me = '/me';
  static const String conversations = '/me/conversations';
  static String conversationMessages(String conversationId) =>
      '/$conversationId/messages';
  static String sendMessage(String igUserId) => '/$igUserId/messages';
  static String mediaDetails(String mediaId) => '/$mediaId';
}
