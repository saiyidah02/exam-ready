import 'package:flutter/material.dart';

import '../services/biometric_service.dart';
import '../services/settings_service.dart';
import '../services/localization_service.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _failed = false;
  Future<void> _unlock() async {
    setState(() => _failed = false);
    final success = await BiometricService.instance.authenticate(
      context.tr(
        'Verify your identity to unlock ExamReady',
        'Sahkan identiti untuk membuka ExamReady',
      ),
    );
    if (!mounted) return;
    if (success) {
      SettingsService.instance.appLocked.value = false;
    } else {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/examready_logo.png',
                  width: 96,
                  height: 96,
                ),
                const SizedBox(height: 20),
                const Text(
                  'ExamReady',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Icon(Icons.fingerprint, size: 72, color: colors.primary),
                const SizedBox(height: 16),
                Text(
                  context.tr('Application Locked', 'Aplikasi Dikunci'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    'Verify your identity using your device security.',
                    'Sahkan identiti menggunakan keselamatan peranti.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder<bool>(
                  valueListenable: BiometricService.instance.busy,
                  builder: (context, busy, child) => FilledButton.icon(
                    onPressed: busy ? null : _unlock,
                    icon: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lock_open),
                    label: Text(
                      context.tr('Unlock Application', 'Buka Kunci Aplikasi'),
                    ),
                  ),
                ),
                if (_failed) ...[
                  const SizedBox(height: 16),
                  Text(
                    context.tr(
                      'Verification cancelled, failed or unavailable. Check your device screen lock settings and try again.',
                      'Pengesahan dibatalkan, gagal atau tidak tersedia. Semak tetapan kunci skrin peranti dan cuba lagi.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
