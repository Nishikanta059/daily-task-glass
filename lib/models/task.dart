import 'package:uuid/uuid.dart';

class Task {
  final String id;
  final String title;
  final DateTime assignedDate;
  final DateTime createdDate;
  final DateTime? completedDate;
  final bool isCompleted;

  Task({
    String? id,
    required this.title,
    required this.assignedDate,
    required this.createdDate,
    this.completedDate,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();

  Task copyWith({
    String? title,
    DateTime? assignedDate,
    DateTime? createdDate,
    DateTime? completedDate,
    bool? isCompleted,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      assignedDate: assignedDate ?? this.assignedDate,
      createdDate: createdDate ?? this.createdDate,
      completedDate: completedDate ?? this.completedDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'assignedDate': assignedDate.toIso8601String(),
      'createdDate': createdDate.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      assignedDate: DateTime.parse(map['assignedDate']),
      createdDate: DateTime.parse(map['createdDate']),
      completedDate: map['completedDate'] != null
          ? DateTime.parse(map['completedDate'])
          : null,
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
