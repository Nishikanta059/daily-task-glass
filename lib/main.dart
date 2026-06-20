import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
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
    
    // 1. Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 2. Initialize Notification Service (required because toggleTaskStatus uses it)
    final notificationService = NotificationService();
    await notificationService.init();

    if (uri != null) {
      final String? id = uri.queryParameters['id'];
      final bool isCompleteAction = uri.host == 'complete' || 
                                   uri.path.contains('complete') || 
                                   uri.toString().contains('complete');
      
      if (id != null && isCompleteAction) {
        final taskProvider = TaskProvider();
        // fetchTasks also calls updateWidget, which refreshes the UI
        await taskProvider.fetchTasks();
        
        final taskIndex = taskProvider.tasks.indexWhere((t) => t.id == id);
        if (taskIndex != -1) {
          final task = taskProvider.tasks[taskIndex];
          if (!task.isCompleted) {
            await taskProvider.toggleTaskStatus(task);
          }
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
  
  // 2. Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  
  // 3. Wrap other initialization in try-catch
  try {
    final notificationService = NotificationService();
    await notificationService.init();
    
    // 4. Register background callback (HomeWidget)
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
