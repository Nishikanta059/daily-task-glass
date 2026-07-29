import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../providers/task_provider.dart';
import '../providers/note_provider.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> with SingleTickerProviderStateMixin {
  late AnimationController _hintController;
  late Animation<double> _hintAnimation;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _hintController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _hintAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _hintController, curve: Curves.easeInOut),
    );

    _checkHintStatus();
  }

  Future<void> _checkHintStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool hasSeenSettingsHint = prefs.getBool('has_seen_settings_hint') ?? false;
    if (mounted) {
      setState(() {
        _showHint = !hasSeenSettingsHint;
      });
    }
  }

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  Future<void> _hideHint() async {
    if (_showHint) {
      setState(() {
        _showHint = false;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_settings_hint', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authService = AuthService();

    return Container(
      decoration: AppTheme.mainGradient(context),
      child: Stack(
        children: [
          Scaffold(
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
                  onPressed: () {
                    _hideHint();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: StreamBuilder<User?>(
              stream: authService.authStateChanges,
              builder: (context, snapshot) {
                final user = snapshot.data;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildAuthSection(context, user),
                    const SizedBox(height: 24),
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
                      description: 'Welcome to the cloud age! Sign in to keep your tasks and notes safe and accessible on all your devices.',
                    ),
                    const SizedBox(height: 40),
                  ],
                );
              }
            ),
          ),
          // Settings Hint Bubble
          if (_showHint)
            AnimatedBuilder(
              animation: _hintAnimation,
              builder: (context, child) {
                return Positioned(
                  top: MediaQuery.of(context).padding.top + 52 + _hintAnimation.value,
                  right: 12,
                  child: child!,
                );
              },
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 18),
                      child: CustomPaint(
                        painter: _BubbleTriangle(color: colorScheme.primary),
                        size: const Size(12, 8),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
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
                          IconButton(
                            onPressed: _hideHint,
                            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 1,
                            height: 16,
                            color: Colors.white24,
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              _hideHint();
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              );
                            },
                            child: const Row(
                              children: [
                                Text(
                                  'App Settings',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(Icons.settings_rounded, color: Colors.white, size: 14),
                              ],
                            ),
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

  Widget _buildAuthSection(BuildContext context, User? user) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    if (user != null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: AppTheme.glassDecoration(context).copyWith(
          border: Border.all(color: colorScheme.primary.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_rounded, color: colorScheme.primary, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    user.email ?? 'Explorer',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                await AuthService().signOut();
                await taskProvider.clearAllLocalData();
                await noteProvider.clearAllLocalData();
              },
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
              tooltip: 'Logout',
            ),
          ],
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primary.withOpacity(0.8),
                colorScheme.primary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Login or Sign Up',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: -10,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Text(
              'RECOMMENDED',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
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
