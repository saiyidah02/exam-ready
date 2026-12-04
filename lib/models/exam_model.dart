class Exam {
  int? id;
  final String subjectCode;
  final String subjectName;
  final DateTime examDate;
  final String venue;

  Exam({
    this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.examDate,
    required this.venue,
  });

  int get daysLeft {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final date = DateTime(
      examDate.year,
      examDate.month,
      examDate.day,
    );

    return date.difference(today).inDays;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'examDate': examDate.toIso8601String(),
      'venue': venue,
    };
  }

  factory Exam.fromMap(Map<String, dynamic> map) {
    return Exam(
      id: map['id'] as int,
      subjectCode: map['subjectCode'] as String,
      subjectName: map['subjectName'] as String,
      examDate: DateTime.parse(
        map['examDate'] as String,
      ),
      venue: map['venue'] as String,
    );
  }
}