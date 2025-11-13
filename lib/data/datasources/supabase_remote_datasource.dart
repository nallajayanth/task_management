import '../../core/errors/exceptions.dart';
import '../../core/services/supabase_service.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/entities/user_model.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/comment_entity.dart';

class SupabaseRemoteDataSource {
  final SupabaseService supabaseService;

  SupabaseRemoteDataSource({required this.supabaseService});

  // Auth operations
  Future<AuthEntity> signUp(String email, String password) {
    return supabaseService.signUpWithEmail(email, password);
  }

  Future<AuthEntity> signIn(String email, String password) {
    return supabaseService.signInWithEmail(email, password);
  }

  Future<void> signOut() {
    return supabaseService.signOut();
  }

  Future<UserModel?> getCurrentUser() {
    return supabaseService.getCurrentUser();
  }

  Future<bool> isAuthenticated() {
    return supabaseService.isAuthenticated();
  }

  // Task operations
  Future<List<TaskEntity>> fetchTasks() {
    return supabaseService.fetchTasks();
  }

  Future<TaskEntity> createTask(TaskEntity task) {
    return supabaseService.createTask(task);
  }

  Future<TaskEntity> updateTask(TaskEntity task) {
    return supabaseService.updateTask(task);
  }

  Future<void> deleteTask(String taskId) {
    return supabaseService.deleteTask(taskId);
  }

  // Comments operations
  Future<List<CommentEntity>> fetchComments(String taskId) async {
    try {
      final response =
          await supabaseService.client.from('comments').select().eq('task_id', taskId);

      return (response as List)
          .map((json) => CommentEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to fetch comments: $e');
    }
  }

  Future<CommentEntity> createComment(CommentEntity comment) async {
    try {
      final response = await supabaseService.client
          .from('comments')
          .insert(comment.toJson())
          .select();

      if (response.isEmpty) {
        throw ServerException(message: 'Failed to create comment');
      }

      return CommentEntity.fromJson(response.first);
    } catch (e) {
      throw ServerException(message: 'Failed to create comment: $e');
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await supabaseService.client.from('comments').delete().eq('id', commentId);
    } catch (e) {
      throw ServerException(message: 'Failed to delete comment: $e');
    }
  }

  // Real-time subscriptions
  void subscribeToTaskUpdates(String userId, Function(dynamic) onUpdate) {
    final channel = supabaseService.subscribeToTasks(userId);
    supabaseService.startRealtimeSubscription(channel);
  }

  void unsubscribeFromTaskUpdates(String userId) {
    // Implementation for unsubscribe
  }
}
