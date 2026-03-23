import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'providers/task_provider.dart';
import 'providers/note_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (uri != null) {
    // Handle both homeWidgetExample://complete?id=... and homeWidgetExample:///complete?id=...
    final String? id = uri.queryParameters['id'];
    final bool isCompleteAction = uri.host == 'complete' || 
                                 uri.path.contains('complete') || 
                                 uri.toString().contains('complete');
    
    if (id != null && isCompleteAction) {
      final taskProvider = TaskProvider();
      await taskProvider.fetchTasks();
      try {
        final task = taskProvider.tasks.firstWhere((t) => t.id == id);
        // Toggle if not completed, or just toggle. Widget only shows incomplete tasks.
        if (!task.isCompleted) {
          await taskProvider.toggleTaskStatus(task);
        }
      } catch (e) {
        debugPrint('Error toggling task from widget: $e');
      }
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Notification Service
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.requestPermissions();
  
  // Register the background callback for widget interactions
  await HomeWidget.registerBackgroundCallback(backgroundCallback);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
      ],
      child: const DailyTaskGlassApp(),
    ),
  );
}

class DailyTaskGlassApp extends StatelessWidget {
  const DailyTaskGlassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Task Glass',
      theme: AppTheme.modernTheme,
      home: const HomeScreen(),
    );
  }
}
