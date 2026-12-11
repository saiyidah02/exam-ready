import 'package:flutter/material.dart';

import '../models/profile_model.dart';
import 'profile_setup_screen.dart';
import '../widgets/profile_photo_avatar.dart';
import '../services/settings_service.dart';
import '../services/biometric_service.dart';
import '../services/localization_service.dart';

class ProfileScreen extends StatelessWidget {
  final StudentProfile? profile;
  final int totalExams;
  final int revisionProgress;
  final ValueChanged<StudentProfile> onProfileUpdated;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.totalExams,
    required this.revisionProgress,
    required this.onProfileUpdated,
  });

  Future<void> editProfile(BuildContext context) async {
    final updatedProfile = await Navigator.push<StudentProfile>(
      context,

      MaterialPageRoute(
        builder: (context) => ProfileSetupScreen(existingProfile: profile),
      ),
    );

    if (updatedProfile != null && context.mounted) {
      onProfileUpdated(updatedProfile);
    }
  }

  Widget statCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget informationTile(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF244E68)
        : Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(24),
            ),

            child: Column(
              children: [
                const ProfilePhotoAvatar(),

                const SizedBox(height: 16),

                Text(
                  profile?.name ?? context.tr('Student', 'Pelajar'),

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  profile?.programme ??
                      context.tr(
                        'Complete your profile',
                        'Lengkapkan profil anda',
                      ),

                  textAlign: TextAlign.center,

                  style: const TextStyle(color: Colors.white70),
                ),

                if (profile != null)
                  Text(
                    'Semester ${profile!.semester}',

                    style: const TextStyle(color: Colors.white70),
                  ),

                const SizedBox(height: 18),

                OutlinedButton.icon(
                  onPressed: () => editProfile(context),

                  icon: const Icon(Icons.edit_outlined),

                  label: Text(
                    profile == null
                        ? context.tr('Create Profile', 'Cipta Profil')
                        : context.tr('Edit Profile', 'Edit Profil'),
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,

                    side: const BorderSide(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: statCard(
                  context,
                  Icons.calendar_month,
                  '$totalExams',
                  context.tr('Total Exams', 'Jumlah Peperiksaan'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: statCard(
                  context,
                  Icons.task_alt,
                  '$revisionProgress%',
                  context.tr('Revision Progress', 'Kemajuan Ulang Kaji'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Text(
            context.tr('Academic Information', 'Maklumat Akademik'),

            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(18),
            ),

            child: Column(
              children: [
                informationTile(
                  context,
                  Icons.person_outline,
                  context.tr('Full Name', 'Nama Penuh'),
                  profile?.name ?? context.tr('Not set', 'Belum ditetapkan'),
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.badge_outlined,
                  context.tr('Student ID', 'ID Pelajar'),
                  profile?.studentId ??
                      context.tr('Not set', 'Belum ditetapkan'),
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.school_outlined,
                  context.tr('Programme', 'Program'),
                  profile?.programme ??
                      context.tr('Not set', 'Belum ditetapkan'),
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.menu_book_outlined,
                  context.tr('Semester', 'Semester'),
                  profile?.semester ??
                      context.tr('Not set', 'Belum ditetapkan'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Text(
            context.tr('Settings', 'Tetapan'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: SettingsService.instance.darkMode,
                  builder: (context, isDark, child) => SwitchListTile(
                    secondary: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode_outlined,
                    ),
                    title: Text(context.tr('Dark Mode', 'Mod Gelap')),
                    subtitle: Text(
                      context.tr(
                        'Change app appearance',
                        'Tukar tema aplikasi',
                      ),
                    ),
                    value: isDark,
                    onChanged: (value) async {
                      await SettingsService.instance.saveDarkMode(value);
                    },
                  ),
                ),
                const Divider(height: 1),
                ValueListenableBuilder<String>(
                  valueListenable: SettingsService.instance.language,
                  builder: (context, language, child) => ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(context.tr('Language', 'Bahasa')),
                    subtitle: Text(
                      language == 'ms' ? 'Bahasa Melayu' : 'English',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final selected = await showDialog<String>(
                        context: context,
                        builder: (dialogContext) => SimpleDialog(
                          title: Text(
                            dialogContext.tr('Select Language', 'Pilih Bahasa'),
                          ),
                          children: [
                            SimpleDialogOption(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'en'),
                              child: Text(
                                language == 'en' ? '✓ English' : 'English',
                              ),
                            ),
                            SimpleDialogOption(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, 'ms'),
                              child: Text(
                                language == 'ms'
                                    ? '✓ Bahasa Melayu'
                                    : 'Bahasa Melayu',
                              ),
                            ),
                          ],
                        ),
                      );
                      if (selected != null) {
                        await SettingsService.instance.saveLanguage(selected);
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListenableBuilder(
                  listenable: Listenable.merge([
                    SettingsService.instance.biometricEnabled,
                    BiometricService.instance.busy,
                  ]),
                  builder: (context, child) => SwitchListTile(
                    secondary: const Icon(Icons.fingerprint),
                    title: Text(
                      context.tr('Biometric Lock', 'Kunci Biometrik'),
                    ),
                    subtitle: Text(
                      context.tr(
                        'Fingerprint or device screen lock',
                        'Cap jari atau kunci skrin peranti',
                      ),
                    ),
                    value: SettingsService.instance.biometricEnabled.value,
                    onChanged: BiometricService.instance.busy.value
                        ? null
                        : (value) async {
                            final success = await BiometricService.instance
                                .authenticate(
                                  context.tr(
                                    'Verify your identity to change app security',
                                    'Sahkan identiti untuk menukar keselamatan aplikasi',
                                  ),
                                );
                            if (!context.mounted) return;
                            if (success) {
                              try {
                                await SettingsService.instance
                                    .saveBiometricEnabled(value);
                              } catch (_) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context.tr(
                                        'Unable to save security setting',
                                        'Tetapan keselamatan gagal disimpan',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr(
                                      'Verification failed or cancelled. Set up a device PIN or fingerprint and try again.',
                                      'Pengesahan gagal atau dibatalkan. Tetapkan PIN atau cap jari peranti dan cuba lagi.',
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(
                    context.tr('About ExamReady', 'Tentang ExamReady'),
                  ),
                  subtitle: Text(context.tr('Version 1.0.0', 'Versi 1.0.0')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('ExamReady'),
                      content: Text(
                        dialogContext.tr(
                          'Version 1.0.0\n\nA mobile application for managing examination schedules, revision topics and study reminders. Developed using Flutter and Dart.',
                          'Versi 1.0.0\n\nAplikasi mudah alih untuk mengurus jadual peperiksaan, topik ulang kaji dan peringatan belajar. Dibangunkan menggunakan Flutter dan Dart.',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(dialogContext.tr('Close', 'Tutup')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          ValueListenableBuilder<bool>(
            valueListenable: SettingsService.instance.biometricEnabled,
            builder: (context, enabled, child) => SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: !enabled
                    ? null
                    : () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(
                              dialogContext.tr('Lock App', 'Kunci Aplikasi'),
                            ),
                            content: Text(
                              dialogContext.tr(
                                'Lock ExamReady now?',
                                'Kunci ExamReady sekarang?',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: Text(
                                  dialogContext.tr('Cancel', 'Batal'),
                                ),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: Text(dialogContext.tr('Lock', 'Kunci')),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && context.mounted) {
                          SettingsService.instance.appLocked.value = true;
                        }
                      },
                icon: const Icon(Icons.lock_outline),
                label: Text(context.tr('Lock App', 'Kunci Aplikasi')),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              context.tr(
                'ExamReady • Version 1.0.0',
                'ExamReady • Versi 1.0.0',
              ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
