import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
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
