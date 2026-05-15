import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../theme/app_theme.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _canCheckBiometrics = false;
  List<BiometricType>? _availableBiometrics;
  bool _isDeviceSupported = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
    } catch (e) {
      canCheckBiometrics = false;
    }

    bool isDeviceSupported;
    try {
      isDeviceSupported = await auth.isDeviceSupported();
    } catch (e) {
      isDeviceSupported = false;
    }

    List<BiometricType> availableBiometrics;
    try {
      availableBiometrics = await auth.getAvailableBiometrics();
    } catch (e) {
      availableBiometrics = <BiometricType>[];
    }

    if (!mounted) return;

    setState(() {
      _canCheckBiometrics = canCheckBiometrics;
      _isDeviceSupported = isDeviceSupported;
      _availableBiometrics = availableBiometrics;
    });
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
          title: const Text('Security Settings', style: TextStyle(fontSize: 20)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.glassDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Biometric Authentication',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isDeviceSupported 
                      ? 'Your device supports biometric authentication.' 
                      : 'Biometric authentication is not supported on this device.',
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Hardware available', style: TextStyle(fontWeight: FontWeight.w500)),
                      Icon(
                        _canCheckBiometrics ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: _canCheckBiometrics ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                  Divider(height: 32, color: colorScheme.onSurface.withOpacity(0.1)),
                  const Text(
                    'Available methods:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  if (_availableBiometrics == null || _availableBiometrics!.isEmpty)
                    Text('None', style: TextStyle(color: theme.textTheme.bodyMedium?.color))
                  else
                    ..._availableBiometrics!.map((type) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('• ${type.toString().split('.').last}', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                    )),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'Biometrics are used to protect your notes when you tap the lock icon on a note.',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
