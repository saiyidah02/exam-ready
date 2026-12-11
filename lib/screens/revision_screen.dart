import 'package:flutter/material.dart';

import '../services/localization_service.dart';
import '../models/exam_model.dart';
import '../models/revision_model.dart';
import '../services/speech_service.dart';

class RevisionScreen extends StatelessWidget {
  final List<Exam> exams;
  final List<RevisionTopic> topics;
  final ValueChanged<RevisionTopic> onAdd;
  final ValueChanged<RevisionTopic> onEdit;
  final ValueChanged<RevisionTopic> onToggle;
  final ValueChanged<RevisionTopic> onDelete;

  const RevisionScreen({
    super.key,
    required this.exams,
    required this.topics,
    required this.onAdd,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  Future<void> addTopic(
    BuildContext context, {
    RevisionTopic? existingTopic,
  }) async {
    if (exams.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Please add an examination first',
              'Sila tambah peperiksaan dahulu',
            ),
          ),
        ),
      );
      return;
    }

    Exam selectedExam = existingTopic?.exam ?? exams.first;

    final topicController = TextEditingController(
      text: existingTopic?.topicName,
    );
    final formKey = GlobalKey<FormState>();
    final speech = SpeechService.instance;

    bool dialogActive = true;

    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<RevisionTopic>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final colors = Theme.of(context).colorScheme;
            return AlertDialog(
              title: Text(
                existingTopic == null
                    ? context.tr(
                        'Add Revision Topic',
                        'Tambah Topik Ulang Kaji',
                      )
                    : context.tr(
                        'Edit Revision Topic',
                        'Edit Topik Ulang Kaji',
                      ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<Exam>(
                        initialValue: selectedExam,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: context.tr(
                            'Select Subject',
                            'Pilih Subjek',
                          ),
                        ),
                        items: exams.map((exam) {
                          return DropdownMenuItem(
                            value: exam,
                            child: Text(exam.subjectCode),
                          );
                        }).toList(),
                        onChanged: existingTopic != null
                            ? null
                            : (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    selectedExam = value;
                                  });
                                }
                              },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: topicController,
                        validator: (value) {
                          final name = value?.trim().toLowerCase() ?? '';
                          if (name.isEmpty) {
                            return context.tr(
                              'Please enter a topic name',
                              'Sila masukkan nama topik',
                            );
                          }
                          if (topics.any(
                            (t) =>
                                t.id != existingTopic?.id &&
                                t.exam.id == selectedExam.id &&
                                t.topicName.trim().toLowerCase() == name,
                          )) {
                            return context.tr(
                              'This topic already exists',
                              'Topik ini sudah wujud',
                            );
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: context.tr('Topic Name', 'Nama Topik'),
                          hintText: context.tr(
                            'Type or use microphone',
                            'Taip atau gunakan mikrofon',
                          ),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.mic_rounded,
                              color: colors.primary,
                            ),
                            onPressed: () async {
                              try {
                                if (speech.isListening) {
                                  await speech.stopListening();
                                  return;
                                }

                                final available = await speech.initialize();

                                if (!dialogActive ||
                                    !dialogContext.mounted ||
                                    ModalRoute.of(dialogContext)?.isCurrent !=
                                        true) {
                                  return;
                                }

                                if (available) {
                                  await speech.startListening((recognizedText) {
                                    if (dialogActive && dialogContext.mounted) {
                                      topicController.text = recognizedText;

                                      topicController.selection =
                                          TextSelection.collapsed(
                                            offset: recognizedText.length,
                                          );
                                    }
                                  });
                                } else {
                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            context.tr(
                                              'Speech recognition unavailable',
                                              'Pengecaman suara tidak tersedia',
                                            ),
                                          ),
                                        ),
                                      );
                                }
                              } catch (_) {
                                if (!dialogActive || !context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context.tr(
                                        'Voice input failed. Try again or type the topic.',
                                        'Input suara gagal. Cuba lagi atau taip topik.',
                                      ),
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
                              context.tr(
                                'Tap the microphone to enter a topic using your voice.',
                                'Tekan mikrofon untuk memasukkan topik menggunakan suara.',
                              ),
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
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    dialogActive = false;
                    Navigator.pop(dialogContext);
                  },
                  child: Text(context.tr('Cancel', 'Batal')),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() != true) {
                      return;
                    }

                    dialogActive = false;

                    Navigator.pop(
                      dialogContext,
                      RevisionTopic(
                        id: existingTopic?.id,
                        isCompleted: existingTopic?.isCompleted ?? false,
                        exam: selectedExam,
                        topicName: topicController.text.trim(),
                      ),
                    );
                  },
                  child: Text(
                    existingTopic == null
                        ? context.tr('Add', 'Tambah')
                        : context.tr('Save Changes', 'Simpan Perubahan'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    final topic = await navigator.push(route);

    // The route result arrives before its closing animation finishes.
    // Ignore late speech results and keep the controller alive until
    // the dialog has been removed from the overlay.
    dialogActive = false;
    try {
      await speech.cancelListening();
    } catch (error) {
      debugPrint('Unable to cancel speech recognition: $error');
    } finally {
      await route.completed;
      topicController.dispose();
    }

    if (topic != null && context.mounted) {
      if (existingTopic == null) {
        onAdd(topic);
      } else {
        onEdit(topic);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final completed = topics.where((topic) => topic.isCompleted).length;

    final progress = topics.isEmpty ? 0.0 : completed / topics.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('My Revision Plan', 'Rancangan Ulang Kaji Saya'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Track your examination preparation.',
              'Pantau persediaan peperiksaan anda.',
            ),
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
                Text(
                  context.tr(
                    'Overall Revision Progress',
                    'Kemajuan Keseluruhan Ulang Kaji',
                  ),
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
                  context.tr(
                    '$completed of ${topics.length} topics completed',
                    '$completed daripada ${topics.length} topik selesai',
                  ),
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
              label: Text(
                context.tr('Add Revision Topic', 'Tambah Topik Ulang Kaji'),
              ),
            ),
          ),

          const SizedBox(height: 24),

          if (topics.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  context.tr(
                    'No revision topics added yet.',
                    'Tiada topik ulang kaji ditambah.',
                  ),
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

            final subjectProgress = subjectCompleted / subjectTopics.length;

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
                      context.tr(
                        '$subjectCompleted / ${subjectTopics.length} completed',
                        '$subjectCompleted / ${subjectTopics.length} selesai',
                      ),
                    ),
                    const Divider(),

                    ...subjectTopics.map((topic) {
                      return Row(
                        children: [
                          Expanded(
                            child: CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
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
                            tooltip: context.tr('Edit Topic', 'Edit Topik'),
                            onPressed: () =>
                                addTopic(context, existingTopic: topic),
                            icon: Icon(
                              Icons.edit_outlined,
                              color: colors.primary,
                            ),
                          ),
                          IconButton(
                            tooltip: context.tr('Delete Topic', 'Padam Topik'),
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
