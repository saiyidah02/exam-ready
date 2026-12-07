import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/revision_model.dart';
import '../services/speech_service.dart';

class RevisionScreen extends StatelessWidget {
  final List<Exam> exams;
  final List<RevisionTopic> topics;
  final ValueChanged<RevisionTopic> onAdd;
  final ValueChanged<RevisionTopic> onToggle;
  final ValueChanged<RevisionTopic> onDelete;

  const RevisionScreen({
    super.key,
    required this.exams,
    required this.topics,
    required this.onAdd,
    required this.onToggle,
    required this.onDelete,
  });

  Future<void> addTopic(BuildContext context) async {
  if (exams.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please add an examination first'),
      ),
    );
    return;
  }

  Exam selectedExam = exams.first;

  final topicController = TextEditingController();
  final speech = SpeechService.instance;

  bool dialogActive = true;

  final topic = await showDialog<RevisionTopic>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final colors = Theme.of(context).colorScheme;
          return AlertDialog(
            title: const Text('Add Revision Topic'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Exam>(
                    initialValue: selectedExam,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Subject',
                    ),
                    items: exams.map((exam) {
                      return DropdownMenuItem(
                        value: exam,
                        child: Text(exam.subjectCode),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedExam = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: topicController,
                    decoration: InputDecoration(
                      labelText: 'Topic Name',
                      hintText: 'Type or use microphone',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          Icons.mic_rounded,
                          color: colors.primary,
                        ),
                        onPressed: () async {
                          if (speech.isListening) {
                            await speech.stopListening();
                            return;
                          }

                          final available =
                              await speech.initialize();

                          if (!dialogActive ||
                              !dialogContext.mounted) {
                            return;
                          }

                          if (available) {
                            await speech.startListening(
                              (recognizedText) {
                                if (dialogActive) {
                                  topicController.text =
                                      recognizedText;

                                  topicController.selection =
                                      TextSelection.collapsed(
                                    offset:
                                        recognizedText.length,
                                  );
                                }
                              },
                            );
                          } else {
                            ScaffoldMessenger.of(
                              dialogContext,
                            ).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Speech recognition unavailable',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tap the microphone to add '
                          'a topic using your voice.',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  dialogActive = false;
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (topicController.text.trim().isEmpty) {
                    return;
                  }

                  dialogActive = false;

                  Navigator.pop(
                    dialogContext,
                    RevisionTopic(
                      exam: selectedExam,
                      topicName:
                          topicController.text.trim(),
                    ),
                  );
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      );
    },
  );

  dialogActive = false;
  await speech.cancelListening();
  topicController.dispose();

  if (topic != null && context.mounted) {
    onAdd(topic);
  }
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final completed = topics
        .where((topic) => topic.isCompleted)
        .length;

    final progress = topics.isEmpty
        ? 0.0
        : completed / topics.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Revision Plan',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your examination preparation.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),

          // Overall revision progress
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF244E68),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall Revision Progress',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.white30,
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 12),
                Text(
                  '$completed of ${topics.length} topics completed',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: () => addTopic(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Revision Topic'),
            ),
          ),

          const SizedBox(height: 24),

          if (topics.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'No revision topics added yet.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ),

          // Display topics by examination
          ...exams.map((exam) {
            final subjectTopics = topics
                .where((topic) => topic.exam == exam)
                .toList();

            if (subjectTopics.isEmpty) {
              return const SizedBox.shrink();
            }

            final subjectCompleted = subjectTopics
                .where((topic) => topic.isCompleted)
                .length;

            final subjectProgress =
                subjectCompleted / subjectTopics.length;

            return Card(
              color: theme.cardTheme.color,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam.subjectCode,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(exam.subjectName),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: subjectProgress,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$subjectCompleted / ${subjectTopics.length} completed',
                    ),
                    const Divider(),

                    ...subjectTopics.map((topic) {
                      return Row(
                        children: [
                          Expanded(
                            child: CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              value: topic.isCompleted,
                              title: Text(
                                topic.topicName,
                                style: TextStyle(
                                  decoration: topic.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              onChanged: (_) {
                                onToggle(topic);
                              },
                            ),
                          ),
                          IconButton(
                            onPressed: () => onDelete(topic),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}