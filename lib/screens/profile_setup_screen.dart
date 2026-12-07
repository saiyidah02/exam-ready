import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../services/profile_services.dart';

class ProfileSetupScreen extends StatefulWidget {
  final StudentProfile? existingProfile;

  const ProfileSetupScreen({
    super.key,
    this.existingProfile,
  });

  @override
  State<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState
    extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _programmeController =
      TextEditingController();

  String? selectedSemester;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final profile = widget.existingProfile;

    if (profile != null) {
      _nameController.text = profile.name;
      _idController.text = profile.studentId;
      _programmeController.text = profile.programme;
      selectedSemester = profile.semester;
    }
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isSaving = true);

    final profile = StudentProfile(
      name: _nameController.text.trim(),
      studentId: _idController.text.trim(),
      programme: _programmeController.text.trim(),
      semester: selectedSemester!,
    );

    try {
      await ProfileService.instance
          .saveProfile(profile);

      if (!mounted) return;

      Navigator.pop(context, profile);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save profile: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _programmeController.dispose();
    super.dispose();
  }

  Widget buildInput({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType =
        TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: (value) {
        if (value == null ||
            value.trim().isEmpty) {
          return 'Please enter $label';
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing =
        widget.existingProfile != null;

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Edit Profile'
              : 'Profile Setup',
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Center(
                  child: Container(
                    width: 90,
                    height: 90,

                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF244E68)
                          : colors.primary,

                      borderRadius:
                          BorderRadius.circular(24),
                    ),

                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  isEditing
                      ? 'Update Your Information'
                      : 'Welcome to ExamReady!',

                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  isEditing
                      ? 'Keep your profile up to date.'
                      : 'Personalize your study experience.',

                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 30),

                buildInput(
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  controller: _nameController,
                ),

                const SizedBox(height: 16),

                buildInput(
                  label: 'Student ID',
                  icon: Icons.badge_outlined,
                  controller: _idController,
                ),

                const SizedBox(height: 16),

                buildInput(
                  label: 'Programme',
                  icon: Icons.school_outlined,
                  controller: _programmeController,
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: selectedSemester,

                  decoration: const InputDecoration(
                    labelText: 'Semester',
                    prefixIcon:
                        Icon(Icons.menu_book_outlined),
                  ),

                  items: List.generate(
                    12,
                    (index) {
                      final semester =
                          '${index + 1}';

                      return DropdownMenuItem(
                        value: semester,
                        child: Text(
                          'Semester $semester',
                        ),
                      );
                    },
                  ),

                  onChanged: (value) {
                    setState(() {
                      selectedSemester = value;
                    });
                  },

                  validator: (value) {
                    if (value == null) {
                      return 'Please select semester';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: FilledButton.icon(
                    onPressed:
                        isSaving ? null : saveProfile,

                    icon: const Icon(
                      Icons.check_circle_outline,
                    ),

                    label: Text(
                      isSaving
                          ? 'Saving...'
                          : isEditing
                              ? 'Save Changes'
                              : 'Get Started',
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    'Your profile is stored locally '
                    'on this device.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}