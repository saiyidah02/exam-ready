import 'package:flutter/material.dart';
import '../services/localization_service.dart';
import '../models/exam_model.dart';

class ExamScreen extends StatelessWidget {
  final List<Exam> exams;
  final Function(Exam) onEdit;
  final Function(Exam) onDelete;

  const ExamScreen({
    super.key,
    required this.exams,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF17324D);
    final secondaryTextColor = isDark ? const Color(0xFFB9C7D4) : Colors.grey;
    final cardColor = isDark ? const Color(0xFF152331) : Colors.white;
    final accentColor = isDark ? const Color(0xFF8FC5DF) : const Color(0xFF244E68);
    final accentBackground = isDark ? const Color(0xFF344657) : const Color(0xFFE6EEF3);
    if (exams.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 60,
              color: Color(0xFF8AA8B9),
            ),
            SizedBox(height: 12),
            Text(context.tr('No examinations added', 'Tiada peperiksaan ditambah')),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exams.length,
      itemBuilder: (context, index) {
        final exam = exams[index];

        final date = exam.examDate;
        final time = TimeOfDay.fromDateTime(date)
            .format(context);

        final countdown = exam.daysLeft < 0
            ? context.tr('Completed', 'Selesai')
            : exam.daysLeft == 0
                ? context.tr('Today', 'Hari ini')
                : context.tr('${exam.daysLeft} days left', '${exam.daysLeft} hari lagi');

        return Card(
          color: cardColor,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accentBackground,
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            exam.subjectCode,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryTextColor,
                            ),
                          ),
                          Text(exam.subjectName),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit(exam);
                        } else if (value == 'delete') {
                          onDelete(exam);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(context.tr('Edit', 'Edit')),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(context.tr('Delete', 'Padam')),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      size: 18,
                      color: secondaryTextColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${date.day}/${date.month}/${date.year}',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 18,
                      color: secondaryTextColor,
                    ),
                    const SizedBox(width: 8),
                    Text(time),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: secondaryTextColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(exam.venue)),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accentBackground,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    countdown,
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}