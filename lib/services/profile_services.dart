import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_model.dart';

class ProfileService {
  static final ProfileService instance =
      ProfileService._();

  ProfileService._();

  Future<void> saveProfile(
    StudentProfile profile,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      'student_name',
      profile.name,
    );

    await prefs.setString(
      'student_id',
      profile.studentId,
    );

    await prefs.setString(
      'student_programme',
      profile.programme,
    );

    await prefs.setString(
      'student_semester',
      profile.semester,
    );
  }

  Future<StudentProfile?> getProfile() async {
    final prefs =
        await SharedPreferences.getInstance();

    final name = prefs.getString('student_name');

    if (name == null || name.trim().isEmpty) {
      return null;
    }

    return StudentProfile(
      name: name,
      studentId:
          prefs.getString('student_id') ?? '',
      programme:
          prefs.getString('student_programme') ?? '',
      semester:
          prefs.getString('student_semester') ?? '',
    );
  }
}