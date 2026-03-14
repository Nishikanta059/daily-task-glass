import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  final DatabaseService _dbService = DatabaseService();

  List<Task> get tasks => _tasks;

  List<Task> get incompleteTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks
        .where((task) => !task.isCompleted)
        .toList()
      ..sort((a, b) => a.assignedDate.compareTo(b.assignedDate));
  }

  List<Task> get completedTasks {
    return _tasks.where((task) => task.isCompleted).toList()
      ..sort((a, b) => (b.completedDate ?? b.assignedDate)
          .compareTo(a.completedDate ?? a.assignedDate));
  }

  Future<void> fetchTasks() async {
    _tasks = await _dbService.getTasks();
    await _rolloverTasks();
    notifyListeners();
  }

  Future<void> _rolloverTasks() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool updated = false;

    for (int i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (!task.isCompleted && task.assignedDate.isBefore(today)) {
        final updatedTask = task.copyWith(assignedDate: today);
        await _dbService.updateTask(updatedTask);
        _tasks[i] = updatedTask;
        updated = true;
      }
    }
    if (updated) notifyListeners();
  }

  Future<void> addTasks(String input, DateTime assignedDate) async {
    final titles = input.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    final date = DateTime(assignedDate.year, assignedDate.month, assignedDate.day);
    final now = DateTime.now();

    for (var title in titles) {
      final newTask = Task(
        title: title,
        assignedDate: date,
        createdDate: now,
      );
      await _dbService.insertTask(newTask);
      _tasks.add(newTask);
    }
    notifyListeners();
  }

  Future<void> toggleTaskStatus(Task task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedDate: !task.isCompleted ? DateTime.now() : null,
    );
    await _dbService.updateTask(updatedTask);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await _dbService.deleteTask(id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _dbService.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  // Keep for backward compatibility if needed, though we updated addTasks to handle multiple
  Future<void> addTask(String title, DateTime assignedDate) async {
    await addTasks(title, assignedDate);
  }
}
