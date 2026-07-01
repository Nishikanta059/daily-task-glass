import 'dart:convert';
import 'package:uuid/uuid.dart';

class ChecklistItem {
  final String id;
  final String title;
  final bool isDone;

  ChecklistItem({
    String? id,
    required this.title,
    this.isDone = false,
  }) : id = id ?? const Uuid().v4();

  ChecklistItem copyWith({
    String? title,
    bool? isDone,
  }) {
    return ChecklistItem(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] ?? false,
    );
  }
}

class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdDate;
  final DateTime modifiedDate;
  final bool isLocked;
  final List<ChecklistItem>? checklist;

  Note({
    String? id,
    required this.title,
    required this.content,
    required this.createdDate,
    required this.modifiedDate,
    this.isLocked = false,
    this.checklist,
  }) : id = id ?? const Uuid().v4();

  Note copyWith({
    String? title,
    String? content,
    DateTime? modifiedDate,
    bool? isLocked,
    List<ChecklistItem>? checklist,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdDate: createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      isLocked: isLocked ?? this.isLocked,
      checklist: checklist ?? this.checklist,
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
      'checklist': checklist != null ? jsonEncode(checklist!.map((e) => e.toMap()).toList()) : null,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    List<ChecklistItem>? checklist;
    if (map['checklist'] != null && map['checklist'] is String && (map['checklist'] as String).isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(map['checklist']);
        checklist = decoded.map((e) => ChecklistItem.fromMap(e)).toList();
      } catch (e) {
        checklist = null;
      }
    }

    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdDate: DateTime.parse(map['createdDate']),
      modifiedDate: DateTime.parse(map['modifiedDate']),
      isLocked: map['isLocked'] == 1,
      checklist: checklist,
    );
  }
}
