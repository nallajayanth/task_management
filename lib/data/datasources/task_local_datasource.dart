import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/task_entity.dart';

class TaskLocalDataSource {
  late Box<TaskEntity> tasksBox;

  Future<void> init() async {
    try {
      // Register adapter manually
      if (!Hive.isAdapterRegistered(HiveTypeIds.taskModel)) {
        Hive.registerAdapter(TaskEntityAdapter());
      }
      tasksBox = await Hive.openBox<TaskEntity>(
        StorageConstants.tasksBoxName,
      );
    } catch (e) {
      throw CacheException('Failed to initialize tasks box: $e');
    }
  }

  Future<List<TaskEntity>> getAllTasks() async {
    try {
      final tasks = tasksBox.values.toList();
      return tasks.cast<TaskEntity>();
    } catch (e) {
      throw CacheException('Failed to get tasks: $e');
    }
  }

  Future<TaskEntity?> getTaskById(String id) async {
    try {
      for (var task in tasksBox.values) {
        if (task.id == id) {
          return task;
        }
      }
      return null;
    } catch (e) {
      throw CacheException('Failed to get task: $e');
    }
  }

  Future<void> saveTask(TaskEntity task) async {
    try {
      await tasksBox.put(task.id, task);
    } catch (e) {
      throw CacheException('Failed to save task: $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await tasksBox.delete(id);
    } catch (e) {
      throw CacheException('Failed to delete task: $e');
    }
  }

  Future<void> saveTasks(List<TaskEntity> tasks) async {
    try {
      for (var task in tasks) {
        await tasksBox.put(task.id, task);
      }
    } catch (e) {
      throw CacheException('Failed to save tasks: $e');
    }
  }

  Future<void> clearAllTasks() async {
    try {
      await tasksBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear tasks: $e');
    }
  }
}

// Manual adapter for TaskEntity
class TaskEntityAdapter extends TypeAdapter<TaskEntity> {
  @override
  final int typeId = HiveTypeIds.taskModel;

  @override
  TaskEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return TaskEntity(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      priority: fields[3] as int,
      category: fields[4] as String,
      dueDate: fields[5] as DateTime?,
      completed: fields[6] as bool,
      assignedToUserId: fields[7] as String?,
      createdBy: fields[8] as String,
      createdAt: fields[9] as DateTime,
      updatedAt: fields[10] as DateTime,
      order: fields[11] as int,
      isSynced: fields[12] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, TaskEntity obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.priority)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.dueDate)
      ..writeByte(6)
      ..write(obj.completed)
      ..writeByte(7)
      ..write(obj.assignedToUserId)
      ..writeByte(8)
      ..write(obj.createdBy)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.updatedAt)
      ..writeByte(11)
      ..write(obj.order)
      ..writeByte(12)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;
}
