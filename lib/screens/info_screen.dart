import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('How to Use', style: TextStyle(fontSize: 24)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.settings_outlined, color: colorScheme.primary),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildInfoCard(
              context,
              icon: Icons.format_quote_rounded,
              title: 'Add Multiple Tasks',
              description: 'Type tasks separated by a comma (e.g., "Gym, Groceries, Read") to add them all at once.',
            ),
            _buildInfoCard(
              context,
              icon: Icons.access_time_rounded,
              title: 'Optional Time',
              description: 'Setting a time is optional. If set, you\'ll receive a notification. If not, it stays as a simple daily to-do.',
            ),
            _buildInfoCard(
              context,
              icon: Icons.calendar_month_rounded,
              title: 'Multi-Day Assignment',
              description: 'Select multiple dates in the calendar when adding a task to assign it to several days (like your "Gym" schedule).',
            ),
            _buildInfoCard(
              context,
              icon: Icons.auto_awesome_rounded,
              title: 'Auto-Rollover',
              description: 'Didn\'t finish a task today? No worries. It will automatically move to your "Today" list the next morning.',
            ),
            _buildInfoCard(
              context,
              icon: Icons.swipe_left_rounded,
              title: 'Easy Delete',
              description: 'Simply swipe left on any task card to delete it instantly.',
            ),
            _buildInfoCard(
              context,
              icon: Icons.lock_outline_rounded,
              title: 'Lock Your Notes',
              description: 'Keep your thoughts private. Tap the lock icon on a note to secure it with your device biometrics.',
            ),
            _buildInfoCard(
              context,
              icon: Icons.cloud_done_rounded,
              title: 'Cloud Backup',
              description: 'Welcome to the cloud age! Sign in to sync your tasks and notes safely across all your devices.',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                icon: const Icon(Icons.login_rounded),
                label: const Text(
                  'Go to Login',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 4,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required IconData icon, required String title, required String description}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colorScheme.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodyMedium?.color,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
