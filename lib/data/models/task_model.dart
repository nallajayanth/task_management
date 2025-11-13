import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
  int priority;

  @HiveField(5)
  String? assignedToUserId;

  @HiveField(6)
  bool completed;

  @HiveField(7)
  int order;

  @HiveField(8)
  DateTime updatedAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.priority = 1,
    this.assignedToUserId,
    this.completed = false,
    this.order = 0,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();
}

// Manual adapter so you don't need build_runner
class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final fieldKey = reader.readByte();
      fields[fieldKey] = reader.read();
    }
    return TaskModel(
      id: fields[0] ?? '',
      title: fields[1] ?? '',
      description: fields[2] as String? ?? '',
      dueDate: fields[3] as DateTime?,
      priority: fields[4] as int? ?? 1,
      assignedToUserId: fields[5] as String?,
      completed: fields[6] as bool? ?? false,
      order: fields[7] as int? ?? 0,
      updatedAt: fields[8] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(9) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.dueDate)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.assignedToUserId)
      ..writeByte(6)
      ..write(obj.completed)
      ..writeByte(7)
      ..write(obj.order)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }
}