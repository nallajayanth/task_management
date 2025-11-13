import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_model.dart';
import '../../domain/entities/task_entity.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  late SupabaseClient _client;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  Future<void> initialize(String url, String anonKey) async {
    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      _client = Supabase.instance.client;
    } catch (e) {
      throw ServerException(message: 'Failed to initialize Supabase: $e');
    }
  }

  SupabaseClient get client => _client;

  // Auth Methods
  Future<AuthEntity> signUpWithEmail(String email, String password) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw ServerException(message: 'Sign up failed');
      }

      // Store tokens
      await _secureStorage.write(
        key: 'access_token',
        value: response.session?.accessToken ?? '',
      );
      await _secureStorage.write(
        key: 'refresh_token',
        value: response.session?.refreshToken ?? '',
      );

      return AuthEntity(
        accessToken: response.session?.accessToken ?? '',
        refreshToken: response.session?.refreshToken ?? '',
        expiresIn: response.session?.expiresIn ?? 3600,
        refreshExpiresIn: 604800,
      );
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Sign up failed: $e');
    }
  }

  Future<AuthEntity> signInWithEmail(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null || response.session == null) {
        throw ServerException(message: 'Sign in failed');
      }

      // Store tokens
      await _secureStorage.write(
        key: 'access_token',
        value: response.session!.accessToken,
      );
      await _secureStorage.write(
        key: 'refresh_token',
        value: response.session!.refreshToken ?? '',
      );

      return AuthEntity(
        accessToken: response.session!.accessToken,
        refreshToken: response.session!.refreshToken ?? '',
        expiresIn: response.session!.expiresIn ?? 3600,
        refreshExpiresIn: 604800,
      );
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: 'Sign in failed: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      await _secureStorage.deleteAll();
    } catch (e) {
      throw ServerException(message: 'Sign out failed: $e');
    }
  }

  Future<bool> isAuthenticated() async {
    try {
      final session = _client.auth.currentSession;
      return session != null;
    } catch (e) {
      return false;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      return UserModel(
        id: user.id,
        email: user.email ?? '',
        name: user.userMetadata?['name'] ?? user.email ?? 'User',
        avatar: user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(user.createdAt.toString()),
      );
    } catch (e) {
      throw ServerException(message: 'Failed to get user: $e');
    }
  }

  // Tasks Methods
  Future<List<TaskEntity>> fetchTasks() async {
    try {
      final response = await _client.from('task').select();

      return (response as List)
          .map((json) => TaskEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to fetch tasks: $e');
    }
  }

  Future<TaskEntity> createTask(TaskEntity task) async {
    try {
      final response = await _client.from('task').insert(task.toJson()).select();

      if (response.isEmpty) {
        throw ServerException(message: 'Failed to create task');
      }

      return TaskEntity.fromJson(response.first);
    } catch (e) {
      throw ServerException(message: 'Failed to create task: $e');
    }
  }

  Future<TaskEntity> updateTask(TaskEntity task) async {
    try {
      final response = await _client
          .from('task')
          .update(task.toJson())
          .eq('id', task.id)
          .select();

      if (response.isEmpty) {
        throw ServerException(message: 'Failed to update task');
      }

      return TaskEntity.fromJson(response.first);
    } catch (e) {
      throw ServerException(message: 'Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _client.from('task').delete().eq('id', taskId);
    } catch (e) {
      throw ServerException(message: 'Failed to delete task: $e');
    }
  }

  // Real-time subscription
  RealtimeChannel subscribeToTasks(String userId) {
    final channel = _client.channel('tasks:$userId');
    // Real-time subscription will be implemented based on new Supabase v2 API
    // For now, tasks will sync on demand
    return channel;
  }

  Future<void> startRealtimeSubscription(RealtimeChannel channel) async {
    try {
      await channel.subscribe();
    } catch (e) {
      // Real-time subscription failed, tasks will sync on demand
      rethrow;
    }
  }

  Future<void> stopRealtimeSubscription(RealtimeChannel channel) async {
    await channel.unsubscribe();
  }
}
