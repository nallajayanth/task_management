import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_model.dart';

class AuthRemoteDataSource {
  final Dio dio;
  final FlutterSecureStorage secureStorage;

  AuthRemoteDataSource({
    required this.dio,
    required this.secureStorage,
  });

  Future<AuthEntity> login(String email, String password) async {
    try {
      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}',
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          contentType: 'application/json',
          validateStatus: (status) => status! < 500,
        ),
      ).timeout(ApiConstants.apiTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthEntity.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: response.data['message'] ?? 'Login failed',
          statusCode: response.statusCode.toString(),
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Network error occurred',
        statusCode: e.response?.statusCode.toString(),
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  Future<AuthEntity> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.refreshTokenEndpoint}',
        data: {'refreshToken': refreshToken},
        options: Options(
          validateStatus: (status) => status! < 500,
        ),
      ).timeout(ApiConstants.apiTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthEntity.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw UnauthorizedException('Token refresh failed');
      }
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Network error occurred',
        statusCode: e.response?.statusCode.toString(),
      );
    }
  }

  Future<UserModel> getUserProfile(String userId) async {
    try {
      // For demo purposes, create a basic user model
      return UserModel(
        id: userId,
        email: 'user@example.com',
        name: 'User',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw ServerException(message: 'Failed to get user profile: $e');
    }
  }

  Future<void> logout() async {
    try {
      await secureStorage.deleteAll();
    } catch (e) {
      throw ServerException(message: 'Logout failed: $e');
    }
  }
}