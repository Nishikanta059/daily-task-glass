import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/firestore_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  final DatabaseService _dbService = DatabaseService();
  final NotificationService _notificationService = NotificationService();
  final FirestoreService _firestoreService = FirestoreService();

  List<Task> get tasks => _tasks;

  List<Task> get incompleteTasks {
    return _tasks
        .where((task) => !task.isCompleted)
        .toList()
      ..sort((a, b) => a.assignedDate.compareTo(b.assignedDate));
  }

  List<Task> get todayIncompleteTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks
        .where((task) => 
            !task.isCompleted && 
            task.assignedDate.year == today.year &&
            task.assignedDate.month == today.month &&
            task.assignedDate.day == today.day)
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
    await updateWidget();
    notifyListeners();
  }

  Future<void> _rolloverTasks() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool updated = false;

    for (int i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (!task.isCompleted && (task.assignedDate.year < today.year || 
          (task.assignedDate.year == today.year && task.assignedDate.month < today.month) ||
          (task.assignedDate.year == today.year && task.assignedDate.month == today.month && task.assignedDate.day < today.day))) {
        
        DateTime updatedDate;
        if (task.hasTime) {
          updatedDate = DateTime(today.year, today.month, today.day, task.assignedDate.hour, task.assignedDate.minute);
        } else {
          updatedDate = today;
        }

        final updatedTask = task.copyWith(assignedDate: updatedDate);
        await _dbService.updateTask(updatedTask);
        _tasks[i] = updatedTask;
        
        // Reschedule notification for the rolled over task
        if (updatedTask.hasTime) {
          await _notificationService.scheduleTaskNotification(updatedTask);
        }
        
        updated = true;
      }
    }
    if (updated) {
       await updateWidget();
       notifyListeners();
    }
  }

  Future<void> addTasks(String input, List<DateTime> assignedDates, {TimeOfDay? time}) async {
    final titles = input.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    final now = DateTime.now();

    for (var date in assignedDates) {
      DateTime finalDate;
      if (time != null) {
        finalDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      } else {
        finalDate = DateTime(date.year, date.month, date.day);
      }

      for (var title in titles) {
        final newTask = Task(
          title: title,
          assignedDate: finalDate,
          createdDate: now,
          hasTime: time != null,
        );
        await _dbService.insertTask(newTask);
        _tasks.add(newTask);
        
        // Schedule notification if it has time
        if (newTask.hasTime) {
          await _notificationService.scheduleTaskNotification(newTask);
        }
      }
    }
    await updateWidget();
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
      
      // Update notification status
      if (updatedTask.isCompleted) {
        await _notificationService.cancelTaskNotification(updatedTask);
      } else if (updatedTask.hasTime) {
        await _notificationService.scheduleTaskNotification(updatedTask);
      }
      
      await updateWidget();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == id);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      await _dbService.deleteTask(id);
      _tasks.removeAt(taskIndex);
      await _notificationService.cancelTaskNotification(task);
      await updateWidget();
      notifyListeners();
    }
  }

  Future<void> deleteTasks(List<String> ids) async {
    final setIds = ids.toSet();
    final tasksToRemove = _tasks.where((t) => setIds.contains(t.id)).toList();
    
    for (var task in tasksToRemove) {
      await _dbService.deleteTask(task.id);
      await _notificationService.cancelTaskNotification(task);
    }
    
    _tasks.removeWhere((t) => setIds.contains(t.id));
    
    await updateWidget();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    final completed = _tasks.where((task) => task.isCompleted).toList();
    await _dbService.clearCompletedTasks();
    _tasks.removeWhere((task) => task.isCompleted);
    
    for (var task in completed) {
      await _notificationService.cancelTaskNotification(task);
    }
    
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _dbService.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      
      // Reschedule notification
      if (task.hasTime && !task.isCompleted) {
        await _notificationService.scheduleTaskNotification(task);
      } else {
        await _notificationService.cancelTaskNotification(task);
      }
      
      await updateWidget();
      notifyListeners();
    }
  }

  Future<void> updateWidget() async {
    final todayTasks = todayIncompleteTasks;
    for (int i = 0; i < 20; i++) {
      if (i < todayTasks.length) {
        await HomeWidget.saveWidgetData<String>('task_$i', todayTasks[i].title);
        await HomeWidget.saveWidgetData<String>('id_$i', todayTasks[i].id);
      } else {
        await HomeWidget.saveWidgetData<String>('task_$i', '');
        await HomeWidget.saveWidgetData<String>('id_$i', '');
      }
    }
    await HomeWidget.updateWidget(
      name: 'TaskWidgetProvider',
      androidName: 'TaskWidgetProvider',
    );
  }

  Future<void> addTask(String title, DateTime assignedDate) async {
    await addTasks(title, [assignedDate]);
  }

  Future<void> uploadLocalDataToFirestore() async {
    for (var task in _tasks) {
      await _firestoreService.syncTask(task);
    }
  }
}
