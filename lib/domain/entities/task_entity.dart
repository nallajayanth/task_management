import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

@HiveType(typeId: HiveTypeIds.taskModel)
class TaskEntity extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final int priority; // 1-5

  @HiveField(4)
  final String category;

  @HiveField(5)
  final DateTime? dueDate;

  @HiveField(6)
  final bool completed;

  @HiveField(7)
  final String? assignedToUserId;

  @HiveField(8)
  final String createdBy;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final DateTime updatedAt;

  @HiveField(11)
  final int order;

  @HiveField(12)
  final bool isSynced;

  // Convenience getter for UI
  String? get assignedTo => assignedToUserId;

  TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    this.dueDate,
    required this.completed,
    this.assignedToUserId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.order,
    this.isSynced = false,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    int? priority,
    String? category,
    DateTime? dueDate,
    bool? completed,
    String? assignedToUserId,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? order,
    bool? isSynced,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
      assignedToUserId: assignedToUserId ?? this.assignedToUserId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      order: order ?? this.order,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  factory TaskEntity.fromJson(Map<String, dynamic> json) {
    return TaskEntity(
      id: json['id'].toString(),
      title: json['task'] ?? json['title'] ?? '',
      description: '',
      priority: 3,
      category: 'General',
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      completed: false,
      assignedToUserId: json['team_member'],
      createdBy: '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: DateTime.now(),
      order: 0,
      isSynced: true,
    );
  }

  Map<String, dynamic> toJson() {
    // Convert ID to int for database (since DB expects int8)
    int? intId;
    try {
      intId = int.parse(id);
    } catch (e) {
      intId = null;
    }
    
    return {
      'id': intId ?? id,  // Send as int if possible, otherwise string
      'task': title,
      'due_date': dueDate?.toIso8601String(),
      'team_member': assignedToUserId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        priority,
        category,
        dueDate,
        completed,
        assignedToUserId,
        createdBy,
        createdAt,
        updatedAt,
        order,
        isSynced,
      ];
}
