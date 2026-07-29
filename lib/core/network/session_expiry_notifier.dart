import 'dart:async';

/// Bridges the networking layer and the auth layer without creating a
/// circular dependency: [DioClient] reports a 401 here, and
/// `AuthRepositoryImpl` listens on [stream] to force the app back to the
/// login screen and clear the stale session.
class SessionExpiryNotifier {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() => _controller.add(null);

  void dispose() => _controller.close();
}
