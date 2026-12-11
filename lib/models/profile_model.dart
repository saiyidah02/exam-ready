class StudentProfile {
  final String name;
  final String studentId;
  final String programme;
  final String semester;

  const StudentProfile({
    required this.name,
    required this.studentId,
    required this.programme,
    required this.semester,
  });

  String get firstName {
    final fullName = name.trim();

    if (fullName.isEmpty) return 'Student';

    return fullName.split(RegExp(r'\s+')).first;
  }
}
