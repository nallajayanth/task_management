import 'package:hive_flutter/hive_flutter.dart';

class TaskCompletionService {
  static const String _boxName = 'task_completion_box';
  static final TaskCompletionService _instance = TaskCompletionService._internal();
  late Box<bool> _completionBox;
  bool _initialized = false;

  TaskCompletionService._internal();

  factory TaskCompletionService() {
    return _instance;
  }

  Future<void> init() async {
    if (_initialized) {
      print('✅ Task completion service already initialized');
      return;
    }
    
    try {
      _completionBox = await Hive.openBox<bool>(_boxName);
      _initialized = true;
      print('✅ Task completion service initialized');
    } catch (e) {
      print('❌ Error initializing task completion service: $e');
      _initialized = false;
    }
  }

  /// Check if a task is completed
  bool isTaskCompleted(String taskId) {
    try {
      if (!_initialized) {
        print('⚠️ Completion service not initialized');
        return false;
      }
      return _completionBox.get(taskId, defaultValue: false) ?? false;
    } catch (e) {
      print('❌ Error checking task completion: $e');
      return false;
    }
  }

  /// Mark task as completed
  Future<void> markTaskCompleted(String taskId) async {
    try {
      if (!_initialized) {
        print('⚠️ Completion service not initialized');
        return;
      }
      await _completionBox.put(taskId, true);
      print('✅ Task marked as completed: $taskId');
    } catch (e) {
      print('❌ Error marking task as completed: $e');
    }
  }

  /// Mark task as incomplete
  Future<void> markTaskIncomplete(String taskId) async {
    try {
      if (!_initialized) {
        print('⚠️ Completion service not initialized');
        return;
      }
      await _completionBox.put(taskId, false);
      print('✅ Task marked as incomplete: $taskId');
    } catch (e) {
      print('❌ Error marking task as incomplete: $e');
    }
  }

  /// Toggle task completion status
  Future<bool> toggleTaskCompletion(String taskId) async {
    try {
      if (!_initialized) {
        print('⚠️ Completion service not initialized');
        return false;
      }
      final currentStatus = isTaskCompleted(taskId);
      await _completionBox.put(taskId, !currentStatus);
      print('✅ Task toggled: $taskId - new status: ${!currentStatus}');
      return !currentStatus;
    } catch (e) {
      print('❌ Error toggling task completion: $e');
      return false;
    }
  }

  /// Delete completion status for a task
  Future<void> deleteTaskCompletion(String taskId) async {
    try {
      if (!_initialized) return;
      await _completionBox.delete(taskId);
      print('✅ Task completion deleted: $taskId');
    } catch (e) {
      print('❌ Error deleting task completion: $e');
    }
  }

  /// Clear all completion data
  Future<void> clearAll() async {
    try {
      if (!_initialized) return;
      await _completionBox.clear();
      print('✅ All task completion data cleared');
    } catch (e) {
      print('❌ Error clearing task completion data: $e');
    }
  }

  /// Get all completed task IDs
  List<String> getCompletedTaskIds() {
    try {
      if (!_initialized) return [];
      return _completionBox.keys
          .where((key) => _completionBox.get(key, defaultValue: false) ?? false)
          .cast<String>()
          .toList();
    } catch (e) {
      print('❌ Error getting completed task IDs: $e');
      return [];
    }
  }

  /// Get completion status for multiple tasks
  Map<String, bool> getTasksCompletionStatus(List<String> taskIds) {
    try {
      if (!_initialized) return {};
      final result = <String, bool>{};
      for (final taskId in taskIds) {
        result[taskId] = isTaskCompleted(taskId);
      }
      return result;
    } catch (e) {
      print('❌ Error getting tasks completion status: $e');
      return {};
    }
  }
}
