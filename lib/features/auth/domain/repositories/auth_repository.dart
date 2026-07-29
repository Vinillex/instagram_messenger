import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/instagram_user.dart';

abstract class AuthRepository {
  /// Runs the Instagram OAuth login flow and persists the resulting
  /// session. Only ever returns the logged-in user's own profile.
  Future<Either<Failure, InstagramUser>> loginWithInstagram();

  /// Returns the currently cached session's user without hitting the
  /// network, or [AuthenticationFailure] if there is none.
  Future<Either<Failure, InstagramUser>> getCurrentUser();

  /// True if a (not necessarily still-valid) session token is stored.
  Future<bool> hasStoredSession();

  /// Clears the stored session and any locally cached message data.
  Future<Either<Failure, void>> logout();

  /// Emits whenever the session becomes invalid (e.g. token revoked),
  /// so the UI can drop back to the login screen.
  Stream<void> get onSessionExpired;
}
