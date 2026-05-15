import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../models/task.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Set<String> _selectedTaskIds = {};
  bool _isSelectionMode = false;

  void _toggleSelection(String taskId) {
    setState(() {
      if (_selectedTaskIds.contains(taskId)) {
        _selectedTaskIds.remove(taskId);
        if (_selectedTaskIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedTaskIds.add(taskId);
        _isSelectionMode = true;
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectedTaskIds.clear();
      _isSelectionMode = false;
    });
  }

  void _showDeleteConfirmation(BuildContext context, TaskProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all completed tasks? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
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

  void _showSelectedDeleteConfirmation(BuildContext context, TaskProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Delete Selected'),
        content: Text('Are you sure you want to delete ${_selectedTaskIds.length} selected tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTasks(_selectedTaskIds.toList());
              _exitSelectionMode();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Selected tasks deleted'), duration: Duration(seconds: 2)),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_isSelectionMode ? '${_selectedTaskIds.length} Selected' : 'History'),
          leading: IconButton(
            icon: Icon(_isSelectionMode ? Icons.close_rounded : Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              if (_isSelectionMode) {
                _exitSelectionMode();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            Consumer<TaskProvider>(
              builder: (context, provider, child) {
                if (_isSelectionMode) {
                  return IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: 'Delete Selected',
                    onPressed: () => _showSelectedDeleteConfirmation(context, provider),
                  );
                }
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

            if (tasks.isEmpty && !_isSelectionMode) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.history_rounded, size: 80, color: colorScheme.primary),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No history yet',
                      style: TextStyle(
                        color: theme.textTheme.titleLarge?.color,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Completed tasks will appear here.',
                      style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            // Grouping by completion date
            Map<String, List<Task>> grouped = {};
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
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    ...dayTasks.map((task) {
                      final isSelected = _selectedTaskIds.contains(task.id);
                      return GestureDetector(
                        onLongPress: () => _toggleSelection(task.id),
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleSelection(task.id);
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? colorScheme.primary.withOpacity(0.2)
                                : (isDark ? colorScheme.surface.withOpacity(0.4) : Colors.white.withOpacity(0.4)),
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected ? Border.all(color: colorScheme.primary, width: 1) : null,
                          ),
                          child: ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            leading: _isSelectionMode
                                ? Icon(
                                    isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                    color: isSelected ? colorScheme.primary : theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                                    size: 22,
                                  )
                                : const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 15,
                                decoration: TextDecoration.lineThrough,
                                color: theme.textTheme.bodyMedium?.color,
                              ),
                            ),
                            subtitle: Text(
                              'Completed at ${DateFormat('jm').format(task.completedDate!)}',
                              style: TextStyle(fontSize: 11, color: theme.textTheme.bodyMedium?.color),
                            ),
                          ),
                        ),
                      );
                    }),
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
