import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _showDeleteConfirmation(BuildContext context, TaskProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all completed tasks? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.clearHistory();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.mainGradient(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('History'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            Consumer<TaskProvider>(
              builder: (context, provider, child) {
                if (provider.completedTasks.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: 'Clear History',
                  onPressed: () => _showDeleteConfirmation(context, provider),
                );
              },
            ),
          ],
        ),
        body: Consumer<TaskProvider>(
          builder: (context, provider, child) {
            final tasks = provider.completedTasks;

            if (tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.history_rounded, size: 80, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'No history yet',
                      style: TextStyle(
                        color: AppTheme.textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Completed tasks will appear here.',
                      style: TextStyle(color: AppTheme.textLightColor, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            // Grouping by completion date
            Map<String, List> grouped = {};
            for (var task in tasks) {
              String dateKey = DateFormat('yyyy-MM-dd').format(task.completedDate!);
              if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
              grouped[dateKey]!.add(task);
            }

            final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 24, top: 4),
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                String dateStr = sortedKeys[index];
                DateTime date = DateTime.parse(dateStr);
                String headerText = DateFormat('EEEE, MMM d').format(date);
                var dayTasks = grouped[dateStr]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Text(
                        headerText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    ...dayTasks.map((task) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                        leading: const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
                        title: Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 15,
                            decoration: TextDecoration.lineThrough,
                            color: AppTheme.textLightColor,
                          ),
                        ),
                        subtitle: Text(
                          'Completed at ${DateFormat('jm').format(task.completedDate!)}',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textLightColor),
                        ),
                      ),
                    )),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
