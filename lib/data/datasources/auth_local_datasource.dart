import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';

class AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;

  AuthLocalDataSource(this.secureStorage);

  Future<void> cacheAccessToken(String token) async {
    try {
      await secureStorage.write(
        key: StorageConstants.accessTokenKey,
        value: token,
      );
    } catch (e) {
      throw CacheException('Failed to cache access token: $e');
    }
  }

  Future<void> cacheRefreshToken(String token) async {
    try {
      await secureStorage.write(
        key: StorageConstants.refreshTokenKey,
        value: token,
      );
    } catch (e) {
      throw CacheException('Failed to cache refresh token: $e');
    }
  }

  Future<void> cacheUserId(String userId) async {
    try {
      await secureStorage.write(
        key: StorageConstants.userIdKey,
        value: userId,
      );
    } catch (e) {
      throw CacheException('Failed to cache user ID: $e');
    }
  }

  Future<String?> getAccessToken() async {
    try {
      return await secureStorage.read(key: StorageConstants.accessTokenKey);
    } catch (e) {
      throw CacheException('Failed to retrieve access token: $e');
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      return await secureStorage.read(key: StorageConstants.refreshTokenKey);
    } catch (e) {
      throw CacheException('Failed to retrieve refresh token: $e');
    }
  }

  Future<String?> getUserId() async {
    try {
      return await secureStorage.read(key: StorageConstants.userIdKey);
    } catch (e) {
      throw CacheException('Failed to retrieve user ID: $e');
    }
  }

  Future<bool> hasValidAccessToken() async {
    try {
      final token = await getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      await secureStorage.deleteAll();
    } catch (e) {
      throw CacheException('Failed to clear tokens: $e');
    }
  }
}