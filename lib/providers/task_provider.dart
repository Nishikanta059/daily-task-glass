import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/firestore_service.dart';
import '../services/audio_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  final DatabaseService _dbService = DatabaseService();
  final NotificationService _notificationService = NotificationService();
  final FirestoreService _firestoreService = FirestoreService();
  final AudioService _audioService = AudioService();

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

  void clearData() {
    _tasks = [];
    notifyListeners();
  }

  Future<void> clearAllLocalData() async {
    await _dbService.deleteAllData();
    _tasks = [];
    notifyListeners();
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
        
        try {
          await _firestoreService.syncTask(updatedTask);
        } catch (e) {
          debugPrint('Firestore rollover sync error: $e');
        }
        
        _tasks[i] = updatedTask;
        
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
        
        try {
          await _firestoreService.syncTask(newTask);
        } catch (e) {
          debugPrint('Firestore add sync error: $e');
        }
        
        _tasks.add(newTask);
        
        if (newTask.hasTime) {
          await _notificationService.scheduleTaskNotification(newTask);
        }
      }
    }
    await updateWidget();
    notifyListeners();
  }

  Future<void> toggleTaskStatus(Task task) async {
    final isBecomingCompleted = !task.isCompleted;
    final updatedTask = task.copyWith(
      isCompleted: isBecomingCompleted,
      completedDate: isBecomingCompleted ? DateTime.now() : null,
    );
    await _dbService.updateTask(updatedTask);
    
    try {
      await _firestoreService.syncTask(updatedTask);
    } catch (e) {
      debugPrint('Firestore toggle sync error: $e');
    }

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      
      if (updatedTask.isCompleted) {
        await _notificationService.cancelTaskNotification(updatedTask);
        
        // --- NEW: Check "Fahhhh" setting before playing sound ---
        final prefs = await SharedPreferences.getInstance();
        final isFahhhhEnabled = prefs.getBool('isFahhhhEnabled') ?? false;
        if (isFahhhhEnabled) {
          await _audioService.playCompletionSound();
        }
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
      
      try {
        await _firestoreService.deleteTask(id);
      } catch (e) {
        debugPrint('Firestore delete sync error: $e');
      }
      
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
      try {
        await _firestoreService.deleteTask(task.id);
      } catch (e) {
        debugPrint('Firestore multi-delete error: $e');
      }
      await _notificationService.cancelTaskNotification(task);
    }
    
    _tasks.removeWhere((t) => setIds.contains(t.id));
    
    await updateWidget();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    final completed = _tasks.where((task) => task.isCompleted).toList();
    await _dbService.clearCompletedTasks();
    
    for (var task in completed) {
      try {
        await _firestoreService.deleteTask(task.id);
      } catch (e) {
        debugPrint('Firestore clear history error: $e');
      }
      await _notificationService.cancelTaskNotification(task);
    }
    
    _tasks.removeWhere((task) => task.isCompleted);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _dbService.updateTask(task);
    
    try {
      await _firestoreService.syncTask(task);
    } catch (e) {
      debugPrint('Firestore update sync error: $e');
    }
    
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      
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
      try {
        await _firestoreService.syncTask(task);
      } catch (e) {
        debugPrint('Firestore upload error: $e');
      }
    }
  }

  Future<void> syncFromFirestore() async {
    try {
      final cloudTasks = await _firestoreService.getTasksStream().first;
      for (var task in cloudTasks) {
        await _dbService.insertTask(task);
        if (task.hasTime && !task.isCompleted) {
          await _notificationService.scheduleTaskNotification(task);
        }
      }
      await fetchTasks();
    } catch (e) {
      debugPrint('Error syncing tasks from cloud: $e');
    }
  }
}
