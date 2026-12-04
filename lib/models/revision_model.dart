import 'exam_model.dart';

class RevisionTopic {
  int? id;
  Exam exam;
  final String topicName;
  bool isCompleted;

  RevisionTopic({
    this.id,
    required this.exam,
    required this.topicName,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'examId': exam.id,
      'topicName': topicName,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory RevisionTopic.fromMap(
    Map<String, dynamic> map,
    Exam exam,
  ) {
    return RevisionTopic(
      id: map['id'] as int,
      exam: exam,
      topicName: map['topicName'] as String,
      isCompleted: map['isCompleted'] == 1,
    );
  }
}