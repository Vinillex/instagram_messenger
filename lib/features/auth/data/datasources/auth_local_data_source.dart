import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../models/instagram_user_model.dart';

/// Persists the session (access token + profile snapshot) in the platform
/// secure keystore so it survives app restarts without ever touching disk
/// in plaintext.
abstract class AuthLocalDataSource {
  Future<void> cacheSession({
    required String accessToken,
    required InstagramUserModel user,
  });

  Future<String?> getAccessToken();

  Future<InstagramUserModel?> getCachedUser();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _tokenKey = 'ig_access_token';
  static const _userKey = 'ig_cached_user';

  final FlutterSecureStorage secureStorage;

  AuthLocalDataSourceImpl(this.secureStorage);

  @override
  Future<void> cacheSession({
    required String accessToken,
    required InstagramUserModel user,
  }) async {
    try {
      await secureStorage.write(key: _tokenKey, value: accessToken);
      await secureStorage.write(
          key: _userKey, value: jsonEncode(user.toJson()));
    } catch (_) {
      throw const CacheException('Could not save your session locally.');
    }
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      return await secureStorage.read(key: _tokenKey);
    } catch (_) {
      throw const CacheException('Could not read your session.');
    }
  }

  @override
  Future<InstagramUserModel?> getCachedUser() async {
    try {
      final raw = await secureStorage.read(key: _userKey);
      if (raw == null) return null;
      return InstagramUserModel.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      throw const CacheException('Could not read your cached profile.');
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await secureStorage.delete(key: _tokenKey);
      await secureStorage.delete(key: _userKey);
    } catch (_) {
      throw const CacheException('Could not clear your session.');
    }
  }
}
