import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';

class NoteProvider with ChangeNotifier {
  List<Note> _notes = [];
  final DatabaseService _dbService = DatabaseService();
  final FirestoreService _firestoreService = FirestoreService();

  List<Note> get notes => _notes;

  Future<void> fetchNotes() async {
    _notes = await _dbService.getNotes();
    notifyListeners();
  }

  Future<void> addNote(String title, String content, {bool isLocked = false, List<ChecklistItem>? checklist}) async {
    final now = DateTime.now();
    final newNote = Note(
      title: title,
      content: content,
      createdDate: now,
      modifiedDate: now,
      isLocked: isLocked,
      checklist: checklist,
    );
    await _dbService.insertNote(newNote);
    // Sync to Firebase
    await _firestoreService.syncNote(newNote);
    
    _notes.insert(0, newNote);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final updatedNote = note.copyWith(
      modifiedDate: DateTime.now(),
    );
    await _dbService.updateNote(updatedNote);
    // Sync to Firebase
    await _firestoreService.syncNote(updatedNote);

    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = updatedNote;
      // Re-sort by modified date
      _notes.sort((a, b) => b.modifiedDate.compareTo(a.modifiedDate));
      notifyListeners();
    }
  }

  Future<void> toggleNoteLock(Note note) async {
    final updatedNote = note.copyWith(
      isLocked: !note.isLocked,
    );
    await _dbService.updateNote(updatedNote);
    // Sync to Firebase
    await _firestoreService.syncNote(updatedNote);

    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = updatedNote;
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    await _dbService.deleteNote(id);
    // Sync to Firebase
    await _firestoreService.deleteNote(id);
    
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  Future<void> uploadLocalDataToFirestore() async {
    for (var note in _notes) {
      await _firestoreService.syncNote(note);
    }
  }

  Future<void> syncFromFirestore() async {
    try {
      final cloudNotes = await _firestoreService.getNotesStream().first;
      for (var note in cloudNotes) {
        await _dbService.insertNote(note);
      }
      await fetchNotes();
    } catch (e) {
      debugPrint('Error syncing notes from cloud: $e');
    }
  }
}
