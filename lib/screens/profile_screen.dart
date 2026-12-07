import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import 'profile_setup_screen.dart';
import '../services/settings_service.dart';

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

  Future<void> editProfile(
    BuildContext context,
  ) async {
    final updatedProfile =
        await Navigator.push<StudentProfile>(
      context,

      MaterialPageRoute(
        builder: (context) => ProfileSetupScreen(
          existingProfile: profile,
        ),
      ),
    );

    if (updatedProfile != null &&
        context.mounted) {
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
          Icon(
            icon,
            color: Theme.of(context)
                .colorScheme.primary,
            size: 28,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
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
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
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
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: primary,
              borderRadius:
                  BorderRadius.circular(24),
            ),

            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,

                  child: Icon(
                    Icons.person_rounded,
                    size: 45,
                    color: Color(0xFF214C63),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  profile?.name ?? 'Student',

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
                      'Complete your profile',

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),

                if (profile != null)
                  Text(
                    'Semester ${profile!.semester}',

                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                const SizedBox(height: 18),

                OutlinedButton.icon(
                  onPressed: () =>
                      editProfile(context),

                  icon: const Icon(
                    Icons.edit_outlined,
                  ),

                  label: Text(
                    profile == null
                        ? 'Create Profile'
                        : 'Edit Profile',
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,

                    side: const BorderSide(
                      color: Colors.white70,
                    ),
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
                  'Total Exams',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: statCard(
                  context,
                  Icons.task_alt,
                  '$revisionProgress%',
                  'Revision Progress',
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            'Academic Information',

            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: Column(
              children: [
                informationTile(
                  context,
                  Icons.person_outline,
                  'Full Name',
                  profile?.name ?? 'Not set',
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.badge_outlined,
                  'Student ID',
                  profile?.studentId ?? 'Not set',
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.school_outlined,
                  'Programme',
                  profile?.programme ?? 'Not set',
                ),

                const Divider(height: 1),

                informationTile(
                  context,
                  Icons.menu_book_outlined,
                  'Semester',
                  profile?.semester ?? 'Not set',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const SizedBox(height: 24),

const Text(
  'Settings',
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 12),

Card(
  child: ValueListenableBuilder<bool>(
    valueListenable:
        SettingsService.instance.darkMode,
    builder: (context, isDark, child) {
      return SwitchListTile(
        secondary: Icon(
          isDark
              ? Icons.dark_mode
              : Icons.light_mode_outlined,
        ),
        title: const Text('Dark Mode'),
        subtitle: const Text(
          'Change app appearance',
        ),
        value: isDark,
        onChanged: (value) async {
          await SettingsService.instance
              .saveDarkMode(value);
        },
      );
    },
  ),
),

const SizedBox(height: 24),

          Center(
            child: Text(
              'ExamReady • Version 1.0.0',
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