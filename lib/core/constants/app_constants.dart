// Core constants for the application
class ApiConstants {
  static const String baseUrl = 'https://api.escuelajs.co/api/v1';
  static const String loginEndpoint = '/auth/login';
  static const String refreshTokenEndpoint = '/auth/refresh-token';
  // Note: Task management is handled by Supabase, not Escuelajs API
  // Escuelajs only provides authentication endpoints (login, refresh-token)
  static const Duration apiTimeout = Duration(seconds: 30);
}

class StorageConstants {
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String tasksBoxName = 'tasks';
  static const String commentsBoxName = 'comments';
  static const String syncQueueBoxName = 'sync_queue';
}

class HiveTypeIds {
  static const int taskModel = 0;
  static const int commentModel = 1;
  static const int userModel = 2;
  static const int syncQueueModel = 3;
}
