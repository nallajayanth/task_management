import '../../core/errors/exceptions.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_model.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

abstract class AuthRepository {
  Future<AuthEntity> login(String email, String password);
  Future<AuthEntity> refreshToken(String refreshToken);
  Future<UserModel> getUserProfile(String userId);
  Future<void> logout();
  Future<bool> isAuthenticated();
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthEntity> login(String email, String password) async {
    try {
      final authEntity = await remoteDataSource.login(email, password);
      
      // Cache tokens locally
      await localDataSource.cacheAccessToken(authEntity.accessToken);
      await localDataSource.cacheRefreshToken(authEntity.refreshToken);
      
      return authEntity;
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuthEntity> refreshToken(String refreshToken) async {
    try {
      final authEntity = await remoteDataSource.refreshToken(refreshToken);
      
      // Update cached tokens
      await localDataSource.cacheAccessToken(authEntity.accessToken);
      await localDataSource.cacheRefreshToken(authEntity.refreshToken);
      
      return authEntity;
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getUserProfile(String userId) async {
    try {
      final user = await remoteDataSource.getUserProfile(userId);
      await localDataSource.cacheUserId(user.id);
      return user;
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearAll();
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    try {
      return await localDataSource.hasValidAccessToken();
    } catch (e) {
      return false;
    }
  }
}
