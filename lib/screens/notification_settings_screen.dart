import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final NotificationService _notificationService = NotificationService();
  bool _notificationsEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      // Adding a small timeout to ensure it doesn't hang forever
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw Exception('Timeout'),
      );
      
      if (mounted) {
        setState(() {
          _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
      if (mounted) {
        setState(() {
          _isLoading = false; // Stop loading even if there's an error
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load saved settings. Using defaults.')),
        );
      }
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() {
      _notificationsEnabled = value;
    });
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', value);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Notification Settings', style: TextStyle(fontSize: 20)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _isLoading 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Loading settings...', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                ],
              ),
            )
          : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              decoration: AppTheme.glassDecoration(context),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Task Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Receive alerts for tasks with a set time'),
                    value: _notificationsEnabled,
                    activeColor: AppTheme.primaryColor,
                    onChanged: _toggleNotifications,
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16, color: colorScheme.onSurface.withOpacity(0.1)),
                  ListTile(
                    title: const Text('Request Permissions', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Ensure the app can show notifications'),
                    trailing: Icon(Icons.security_rounded, color: colorScheme.primary),
                    onTap: () async {
                      await _notificationService.requestPermissions();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Permissions requested. If no popup appeared, please check system settings.')),
                        );
                      }
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16, color: colorScheme.onSurface.withOpacity(0.1)),
                  ListTile(
                    title: const Text('Send Test Notification', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Verify that reminders are working'),
                    trailing: Icon(Icons.notification_important_rounded, color: colorScheme.primary),
                    onTap: () async {
                      if (!_notificationsEnabled) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enable "Task Reminders" first')),
                        );
                        return;
                      }
                      await _notificationService.showTestNotification();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Test notification sent!')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'Note: If notifications are not appearing even after enabling them here, please check your Android System Settings for "Daily Task Glass" to ensure notifications and "Alarms & Reminders" are allowed.',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
