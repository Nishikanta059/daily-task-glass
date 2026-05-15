import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'providers/task_provider.dart';
import 'providers/note_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    if (uri != null) {
      final String? id = uri.queryParameters['id'];
      final bool isCompleteAction = uri.host == 'complete' || 
                                   uri.path.contains('complete') || 
                                   uri.toString().contains('complete');
      
      if (id != null && isCompleteAction) {
        final taskProvider = TaskProvider();
        await taskProvider.fetchTasks();
        final task = taskProvider.tasks.firstWhere((t) => t.id == id);
        if (!task.isCompleted) {
          await taskProvider.toggleTaskStatus(task);
        }
      }
    }
  } catch (e) {
    debugPrint('Background callback error: $e');
  }
}

void main() async {
  // 1. Core initialization
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Wrap initialization in try-catch to prevent app crash on startup
  try {
    final notificationService = NotificationService();
    await notificationService.init();
    
    // 3. Register background callback (HomeWidget)
    await HomeWidget.registerBackgroundCallback(backgroundCallback);
  } catch (e) {
    // If initialization fails, log it but let the app run
    debugPrint('Startup initialization error: $e');
  }
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const DailyTaskGlassApp(),
    ),
  );
}

class DailyTaskGlassApp extends StatelessWidget {
  const DailyTaskGlassApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Task Glass',
      theme: AppTheme.modernTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const HomeScreen(),
    );
  }
}
