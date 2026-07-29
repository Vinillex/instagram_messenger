import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/instagram_user_model.dart';
import '../../domain/entities/instagram_user.dart';

/// Result of a successful login: the access token to persist plus the
/// profile of the account that just authenticated.
class LoginResult {
  final String accessToken;
  final InstagramUserModel user;

  const LoginResult({required this.accessToken, required this.user});
}

/// Talks to Instagram's OAuth + Graph API to authenticate the current
/// device owner. Swap [MockAuthRemoteDataSource] for a real implementation
/// backed by [DioClient] + `ApiEndpoints.oauthAuthorize` once a Meta
/// Developer App with Instagram Business Login is configured — no other
/// layer needs to change.
abstract class AuthRemoteDataSource {
  Future<LoginResult> loginWithInstagram();
}

/// Simulates the Instagram Business Login OAuth handshake: the user
/// approves access in a webview, Instagram redirects back with a code, and
/// the backend exchanges it for a long-lived access token. Only the
/// authenticated user's own profile is ever returned — there is no
/// endpoint here for looking up anyone else.
class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<LoginResult> loginWithInstagram() async {
    await Future.delayed(const Duration(milliseconds: 900));

    // Simulate an occasional OAuth failure (user cancels consent, network
    // hiccup during the token exchange, etc.) so callers exercise the
    // error path too.
    if (Random().nextDouble() < 0.05) {
      throw const AuthenticationException(
        'Instagram login was cancelled or denied.',
      );
    }

    final token =
        'mock_long_lived_token_${DateTime.now().millisecondsSinceEpoch}';
    const user = InstagramUserModel(
      id: AppConstants.mockCurrentUserId,
      username: 'vinit.codes',
      fullName: 'Vinit Shettigar',
      accountType: AccountType.creator,
      profilePictureUrl: null,
    );

    return LoginResult(accessToken: token, user: user);
  }
}
