import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
import '../models/note.dart';

class FirestoreService {
  // Use getters to prevent eager initialization errors
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Sync Task
  Future<void> syncTask(Task task) async {
    final userId = _userId;
    if (userId == null) return;
    await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(task.id)
        .set(task.toMap());
  }

  // Delete Task
  Future<void> deleteTask(String taskId) async {
    final userId = _userId;
    if (userId == null) return;
    await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // Sync Note
  Future<void> syncNote(Note note) async {
    final userId = _userId;
    if (userId == null) return;
    await _db
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(note.id)
        .set(note.toMap());
  }

  // Delete Note
  Future<void> deleteNote(String noteId) async {
    final userId = _userId;
    if (userId == null) return;
    await _db
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(noteId)
        .delete();
  }

  // Stream of Tasks
  Stream<List<Task>> getTasksStream() {
    final userId = _userId;
    if (userId == null) return Stream.value([]);
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList());
  }

  // Stream of Notes
  Stream<List<Note>> getNotesStream() {
    final userId = _userId;
    if (userId == null) return Stream.value([]);
    return _db
        .collection('users')
        .doc(userId)
        .collection('notes')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Note.fromMap(doc.data())).toList());
  }
}
