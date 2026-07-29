import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../providers/theme_provider.dart';
import '../providers/task_provider.dart';
import '../providers/note_provider.dart';
import 'notification_settings_screen.dart';
import 'security_settings_screen.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme;
    final currentUser = _auth.currentUser;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Settings', style: TextStyle(fontSize: 24)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSettingsSection(
              context,
              title: 'Account & Sync',
              children: [
                _buildSettingsTile(
                  context,
                  icon: currentUser != null ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                  title: 'Cloud Status',
                  subtitle: currentUser != null 
                      ? 'Synced as ${currentUser.email}' 
                      : 'Not logged in (Local only)',
                  onTap: () {
                    if (currentUser == null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    }
                  },
                  trailing: currentUser != null
                      ? TextButton(
                          onPressed: () async {
                            // 1. Sign out from Firebase
                            await _auth.signOut();
                            // 2. Wipe local database and memory
                            await taskProvider.clearAllLocalData();
                            await noteProvider.clearAllLocalData();
                            
                            if (mounted) setState(() {}); 
                          },
                          child: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSettingsSection(
              context,
              title: 'General',
              children: [
                _buildSettingsTile(
                  context,
                  icon: Icons.palette_outlined,
                  title: 'Theme',
                  subtitle: themeProvider.isDarkMode ? 'Dark Mode' : 'Light Mode',
                  onTap: () {
                    themeProvider.toggleTheme();
                  },
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) => themeProvider.toggleTheme(),
                    activeColor: AppTheme.primaryColor,
                  ),
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.volume_up_rounded,
                  title: 'Fahhhh',
                  subtitle: 'Play sound on task completion',
                  onTap: () {
                    themeProvider.toggleFahhhh(!themeProvider.isFahhhhEnabled);
                  },
                  trailing: Switch(
                    value: themeProvider.isFahhhhEnabled,
                    onChanged: (value) => themeProvider.toggleFahhhh(value),
                    activeColor: AppTheme.primaryColor,
                  ),
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.color_lens_outlined,
                  title: 'Colour Widget',
                  subtitle: 'Change home screen widget color',
                  onTap: () {
                    _showWidgetColorDialog(context);
                  },
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.notifications_active_rounded,
                  title: 'Notifications',
                  subtitle: 'Manage task reminders',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
                    );
                  },
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric Lock',
                  subtitle: 'Secure your notes with biometrics',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SecuritySettingsScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSettingsSection(
              context,
              title: 'About',
              children: [
                _buildSettingsTile(
                  context,
                  icon: Icons.info_outline_rounded,
                  title: 'Version',
                  subtitle: '1.0.0',
                ),
                _buildSettingsTile(
                  context,
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  onTap: () {
                    _showTermsOfService(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showWidgetColorDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Map<String, dynamic>> colors = [
      {'name': 'Default White', 'color': Colors.white, 'hex': '#FFFFFF'},
      {'name': 'Soft Yellow', 'color': const Color(0xFFFFF9C4), 'hex': '#FFF9C4'},
      {'name': 'Sky Blue', 'color': const Color(0xFFE3F2FD), 'hex': '#E3F2FD'},
      {'name': 'Mint Green', 'color': const Color(0xFFF1F8E9), 'hex': '#F1F8E9'},
      {'name': 'Rose Pink', 'color': const Color(0xFFFCE4EC), 'hex': '#FCE4EC'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurfaceColor : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Widget Colour', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: colors.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: colors[index]['color'],
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                ),
                title: Text(colors[index]['name']),
                onTap: () async {
                  await HomeWidget.saveWidgetData('widget_bg_color', colors[index]['hex']);
                  await HomeWidget.updateWidget(
                    name: 'TaskWidgetProvider',
                    androidName: 'TaskWidgetProvider',
                  );
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${colors[index]['name']} applied to widget!')),
                    );
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurfaceColor : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Terms of Service', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(
            'Daily Task Glass is a minimal task manager. '
            'All your data is stored locally on your device. '
            'We do not collect any personal information or task data. '
            '\n\nBy using this app, you agree that we are not responsible for any lost data due to app uninstallation or device failure.',
            style: TextStyle(fontSize: 14, color: theme.textTheme.bodyLarge?.color),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, {required String title, required List<Widget> children}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ),
        Container(
          decoration: AppTheme.glassDecoration(context),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      onTap: onTap,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded, size: 20) : null),
    );
  }
}
