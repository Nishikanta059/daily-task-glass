import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/task_provider.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final Set<DateTime> _selectedDays = {
    DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)
  };
  DateTime _focusedDay = DateTime.now();
  TimeOfDay? _selectedTime;

  void _showCalendar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkSurfaceColor : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Select Days',
                  style: TextStyle(
                    color: isDark ? AppTheme.darkTextColor : AppTheme.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                TableCalendar(
                  firstDay: DateTime.now().subtract(const Duration(days: 365)),
                  lastDay: DateTime.now().add(const Duration(days: 365 * 2)),
                  focusedDay: _focusedDay,
                  calendarFormat: CalendarFormat.month,
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                        color: isDark ? AppTheme.darkTextColor : AppTheme.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    leftChevronIcon: Icon(Icons.chevron_left, color: colorScheme.primary),
                    rightChevronIcon: Icon(Icons.chevron_right, color: colorScheme.primary),
                  ),
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                          BorderSide(color: AppTheme.primaryColor, width: 1)),
                    ),
                    todayTextStyle: const TextStyle(color: AppTheme.primaryColor),
                    defaultTextStyle: TextStyle(color: isDark ? AppTheme.darkTextColor : AppTheme.textColor),
                    weekendTextStyle: const TextStyle(color: Colors.redAccent),
                    outsideTextStyle: TextStyle(color: (isDark ? Colors.white : Colors.black).withOpacity(0.3)),
                  ),
                  selectedDayPredicate: (day) {
                    return _selectedDays.any((selectedDay) =>
                        isSameDay(selectedDay, day));
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setModalState(() {
                      _focusedDay = focusedDay;
                      final normalizedDay = DateTime(
                          selectedDay.year, selectedDay.month, selectedDay.day);
                      if (_selectedDays.any((d) => isSameDay(d, normalizedDay))) {
                        if (_selectedDays.length > 1) {
                          _selectedDays.removeWhere((d) => isSameDay(d, normalizedDay));
                        }
                      } else {
                        _selectedDays.add(normalizedDay);
                      }
                    });
                    setState(() {}); // Update the main screen UI
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppTheme.primaryColor,
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: isDark ? AppTheme.darkTextColor : AppTheme.textColor,
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _getSelectedDaysText() {
    if (_selectedDays.isEmpty) return 'No days selected';
    if (_selectedDays.length == 1) {
      return DateFormat('EEEE, MMM dd').format(_selectedDays.first);
    }
    return '${_selectedDays.length} days selected';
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
          title: const Text('New Task'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      style: TextStyle(
                          color: isDark ? AppTheme.darkTextColor : AppTheme.textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'What needs to be done?',
                        hintStyle: TextStyle(
                            color: (isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor).withOpacity(0.5)),
                        border: InputBorder.none,
                        prefixIcon: const Icon(Icons.edit_note_rounded,
                            color: AppTheme.primaryColor),
                        fillColor: Colors.transparent,
                      ),
                      autofocus: true,
                    ),
                    Divider(height: 32, color: colorScheme.onSurface.withOpacity(0.1)),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month_rounded,
                          color: AppTheme.primaryColor),
                      title: Text('Assigned Days',
                          style: TextStyle(
                              color: isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor, fontSize: 14)),
                      subtitle: Text(
                        _getSelectedDaysText(),
                        style: TextStyle(
                            color: isDark ? AppTheme.darkTextColor : AppTheme.textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      onTap: () => _showCalendar(context),
                      trailing: Icon(Icons.chevron_right_rounded,
                          color: isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor),
                    ),
                    Divider(height: 32, color: colorScheme.onSurface.withOpacity(0.1)),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time_rounded,
                          color: AppTheme.primaryColor),
                      title: Text('Time (Optional)',
                          style: TextStyle(
                              color: isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor, fontSize: 14)),
                      subtitle: Text(
                        _selectedTime?.format(context) ?? 'No time set',
                        style: TextStyle(
                            color: _selectedTime != null 
                                ? (isDark ? AppTheme.darkTextColor : AppTheme.textColor) 
                                : (isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor),
                            fontSize: 16,
                            fontWeight: _selectedTime != null ? FontWeight.bold : FontWeight.normal),
                      ),
                      onTap: () => _selectTime(context),
                      trailing: _selectedTime != null 
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.redAccent),
                            onPressed: () => setState(() => _selectedTime = null),
                          )
                        : Icon(Icons.chevron_right_rounded, color: isDark ? AppTheme.darkTextLightColor : AppTheme.textLightColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 8,
                    shadowColor: AppTheme.primaryColor.withOpacity(0.4),
                  ),
                  onPressed: () async {
                    if (_titleController.text.trim().isNotEmpty &&
                        _selectedDays.isNotEmpty) {
                      await context.read<TaskProvider>().addTasks(
                            _titleController.text.trim(),
                            _selectedDays.toList(),
                            time: _selectedTime,
                          );
                      if (mounted) Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    'Create Task',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
