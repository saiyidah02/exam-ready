import 'package:flutter_test/flutter_test.dart';
import 'package:exam_ready/models/exam_model.dart';

void main() {
  test('Exam model stores examination details', () {
    final exam = Exam(
      subjectCode: 'CSC661',
      subjectName: 'Advanced Mobile',
      examDate: DateTime(2027, 1, 15),
      venue: 'Exam Hall',
    );

    expect(exam.subjectCode, 'CSC661');
    expect(exam.subjectName, 'Advanced Mobile');
    expect(exam.venue, 'Exam Hall');
  });
}