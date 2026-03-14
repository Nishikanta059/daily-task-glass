import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (uri?.host == 'complete') {
    final String? id = uri?.queryParameters['id'];
    if (id != null) {
      final taskProvider = TaskProvider();
      await taskProvider.fetchTasks();
      try {
        final task = taskProvider.tasks.firstWhere((t) => t.id == id);
        await taskProvider.toggleTaskStatus(task);
      } catch (e) {
        debugPrint('Error toggling task from widget: $e');
      }
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.registerBackgroundCallback(backgroundCallback);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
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
