import 'package:uuid/uuid.dart';

class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdDate;
  final DateTime modifiedDate;
  final bool isLocked;

  Note({
    String? id,
    required this.title,
    required this.content,
    required this.createdDate,
    required this.modifiedDate,
    this.isLocked = false,
  }) : id = id ?? const Uuid().v4();

  Note copyWith({
    String? title,
    String? content,
    DateTime? modifiedDate,
    bool? isLocked,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdDate: createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdDate': createdDate.toIso8601String(),
      'modifiedDate': modifiedDate.toIso8601String(),
      'isLocked': isLocked ? 1 : 0,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdDate: DateTime.parse(map['createdDate']),
      modifiedDate: DateTime.parse(map['modifiedDate']),
      isLocked: map['isLocked'] == 1,
    );
  }
}
