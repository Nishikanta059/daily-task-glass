import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late AnimationController _hintController;
  late Animation<double> _hintAnimation;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _hintController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _hintAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _hintController, curve: Curves.easeInOut),
    );

    _checkHintStatus();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      await NotificationService().requestPermissions();
    });
  }

  Future<void> _checkHintStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool hasSeenInfoHint = prefs.getBool('has_seen_info_hint') ?? false;
    if (mounted) {
      setState(() {
        _showHint = !hasSeenInfoHint;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hintController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    }
  }

  Future<void> _hideHint() async {
    if (_showHint) {
      setState(() {
        _showHint = false;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_info_hint', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: const Text('Daily Tasks', style: TextStyle(fontSize: 24)),
              toolbarHeight: 56,
              leading: IconButton(
                icon: Icon(Icons.info_outline_rounded, color: colorScheme.primary),
                onPressed: () {
                  _hideHint();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InfoScreen()),
                  );
                },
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
          // Tooltip Hint Bubble
          if (_showHint)
            AnimatedBuilder(
              animation: _hintAnimation,
              builder: (context, child) {
                return Positioned(
                  top: MediaQuery.of(context).padding.top + 52 + _hintAnimation.value,
                  left: 12,
                  child: child!,
                );
              },
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 18),
                      child: CustomPaint(
                        painter: _BubbleTriangle(color: colorScheme.primary),
                        size: const Size(12, 8),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              _hideHint();
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const InfoScreen()),
                              );
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.lightbulb_outline_rounded, color: Colors.white, size: 14),
                                SizedBox(width: 6),
                                Text(
                                  'How to use?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1,
                            height: 16,
                            color: Colors.white24,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: _hideHint,
                            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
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

class _BubbleTriangle extends CustomPainter {
  final Color color;
  _BubbleTriangle({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
