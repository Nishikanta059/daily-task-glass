import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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

            // Grouping by completion date for section headers
            Map<String, List> grouped = {};
            for (var task in tasks) {
              String dateKey = DateFormat('yyyy-MM-dd').format(task.completedDate!);
              if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
              grouped[dateKey]!.add(task);
            }

            final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 24, top: 10),
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                String dateStr = sortedKeys[index];
                DateTime date = DateTime.parse(dateStr);
                String headerText = DateFormat('EEEE, MMM d, yyyy').format(date);
                var dayTasks = grouped[dateStr]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                      child: Text(
                        headerText,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    ...dayTasks.map((task) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: AppTheme.glassDecoration().copyWith(
                        color: Colors.white.withOpacity(0.5),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 17,
                            decoration: TextDecoration.lineThrough,
                            color: AppTheme.textLightColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Assigned: ${DateFormat('MMM d').format(task.assignedDate)}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textLightColor),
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
