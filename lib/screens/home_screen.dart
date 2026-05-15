import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';
import 'history_screen.dart';
import 'notes_screen.dart';
import 'info_screen.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      await NotificationService().requestPermissions();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Daily Tasks', style: TextStyle(fontSize: 24)),
          toolbarHeight: 56,
          leading: IconButton(
            icon: Icon(Icons.info_outline_rounded, color: colorScheme.primary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InfoScreen()),
            ),
          ),
          actions: [
            IconButton(
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: colorScheme.surface.withOpacity(0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: Icon(Icons.note_alt_rounded, color: colorScheme.primary, size: 22),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotesScreen()),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.surface.withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(Icons.history_rounded, color: colorScheme.primary, size: 22),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
              ),
            ),
          ],
        ),
        body: Consumer<TaskProvider>(
          builder: (context, provider, child) {
            final tasks = provider.incompleteTasks;

            if (tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.auto_awesome_rounded, size: 60, color: colorScheme.primary),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'All caught up!',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.titleLarge?.color,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            Map<String, List> grouped = {};
            for (var task in tasks) {
              String dateKey = DateFormat('yyyy-MM-dd').format(task.assignedDate);
              if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
              grouped[dateKey]!.add(task);
            }

            final sortedKeys = grouped.keys.toList()..sort();

            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 0),
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                String dateStr = sortedKeys[index];
                DateTime date = DateTime.parse(dateStr);
                String headerText = _getHeaderText(date);
                var dayTasks = grouped[dateStr]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Text(
                        headerText,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    ...dayTasks.map((task) => TaskTile(
                      task: task,
                      onToggle: (_) => provider.toggleTaskStatus(task),
                      onDelete: () => provider.deleteTask(task.id),
                      onLongPress: () => _showEditTaskDialog(context, task),
                    )),
                  ],
                );
              },
            );
          },
        ),
        floatingActionButton: SizedBox(
          height: 48,
          child: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()),
            ),
            elevation: 4,
            label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            icon: const Icon(Icons.add_rounded, size: 22),
          ),
        ),
      ),
    );
  }

  String _getHeaderText(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (date.isAtSameMomentAs(today)) return 'Today';
    return DateFormat('EEEE, MMM d').format(date);
  }

  void _showEditTaskDialog(BuildContext context, dynamic task) {
    final controller = TextEditingController(text: task.title);
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        title: const Text('Edit Task', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Task Title',
            filled: true,
            fillColor: colorScheme.brightness == Brightness.light ? AppTheme.backgroundColor : Colors.black26,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel', 
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color, 
                fontSize: 14
              )
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<TaskProvider>(context, listen: false).updateTask(
                  task.copyWith(title: controller.text),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Save', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
