import 'package:flutter/material.dart';

import '../services/localization_service.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/exam_model.dart';
import '../models/revision_model.dart';
import '../services/notification_service.dart';

class ReminderScreen extends StatefulWidget {
  final List<Exam> exams;
  final List<RevisionTopic> topics;

  const ReminderScreen({super.key, required this.exams, required this.topics});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final service = NotificationService.instance;

  List<PendingNotificationRequest> reminders = [];

  bool isLoading = true;
  bool loadFailed = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadReminders();
  }

  Future<void> loadReminders() async {
    try {
      final result = await service.getPendingReminders();

      result.sort((a, b) {
        final dateA = NotificationService.reminderDate(a.payload);
        final dateB = NotificationService.reminderDate(b.payload);

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateA.compareTo(dateB);
      });

      if (!mounted) return;

      setState(() {
        reminders = result;
        loadFailed = false;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadFailed = true;
      });
      if (!mounted) return;
      showMessage(context.tr('Error: $e', 'Ralat: $e'));
    }
  }

  String formatReminderDate(String? payload) {
    if (payload == null || payload.isEmpty) {
      return context.tr('Date not available', 'Tarikh tidak tersedia');
    }

    final date = NotificationService.reminderDate(payload);

    if (date == null) {
      return context.tr('Date not available', 'Tarikh tidak tersedia');
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  String formatReminderTime(String? payload) {
    if (payload == null || payload.isEmpty) {
      return context.tr('Time not available', 'Masa tidak tersedia');
    }

    final date = NotificationService.reminderDate(payload);

    if (date == null) {
      return context.tr('Time not available', 'Masa tidak tersedia');
    }

    return TimeOfDay.fromDateTime(date).format(context);
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> addReminder() => openReminderEditor();

  Future<void> openReminderEditor([
    PendingNotificationRequest? previous,
  ]) async {
    if (isSaving) return;
    final editing = previous != null;
    if (widget.exams.isEmpty) {
      showMessage(
        context.tr(
          'Please add an examination first',
          'Sila tambah peperiksaan dahulu',
        ),
      );
      return;
    }

    Exam selectedExam = widget.exams.first;

    RevisionTopic? selectedTopic;

    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    bool subjectMissing = false;
    if (previous != null) {
      final metadata = NotificationService.reminderMetadata(previous.payload);
      final matches = widget.exams
          .where(
            (exam) => metadata['examId'] != null
                ? exam.id == metadata['examId']
                : previous.title == 'Time to revise ${exam.subjectCode}!' ||
                      previous.title ==
                          'Masa untuk ulang kaji ${exam.subjectCode}!',
          )
          .toList();
      if (matches.length == 1) {
        selectedExam = matches.single;
        final matchingTopics = widget.topics
            .where(
              (topic) =>
                  topic.exam.id == selectedExam.id &&
                  (metadata['topicId'] != null
                      ? topic.id == metadata['topicId']
                      : topic.topicName.trim() == previous.body),
            )
            .toList();
        if (matchingTopics.length == 1) selectedTopic = matchingTopics.single;
      } else {
        subjectMissing = true;
      }
      final oldDate = NotificationService.reminderDate(previous.payload);
      if (oldDate != null) {
        selectedDate = oldDate.toLocal();
        selectedTime = TimeOfDay.fromDateTime(selectedDate);
      }
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final availableTopics = widget.topics
                .where((topic) => topic.exam.id == selectedExam.id)
                .toList();
            return AlertDialog(
              title: Text(
                editing
                    ? context.tr(
                        'Edit Study Reminder',
                        'Edit Peringatan Belajar',
                      )
                    : context.tr(
                        'Add Study Reminder',
                        'Tambah Peringatan Belajar',
                      ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Exam>(
                      initialValue: subjectMissing ? null : selectedExam,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.tr('Select Subject', 'Pilih Subjek'),
                      ),
                      items: widget.exams.map((exam) {
                        return DropdownMenuItem(
                          value: exam,
                          child: Text(exam.subjectCode),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedExam = value;
                            subjectMissing = false;
                            selectedTopic = null;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<RevisionTopic>(
                      key: ValueKey(subjectMissing ? null : selectedExam.id),
                      initialValue: selectedTopic,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.tr(
                          'Select Revision Topic',
                          'Pilih Topik Ulang Kaji',
                        ),
                        border: OutlineInputBorder(),
                      ),
                      hint: Text(context.tr('Select Topic', 'Pilih Topik')),
                      items:
                          (subjectMissing ? <RevisionTopic>[] : availableTopics)
                              .map((topic) {
                                return DropdownMenuItem<RevisionTopic>(
                                  value: topic,
                                  child: Text(
                                    topic.topicName,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              })
                              .toList(),
                      onChanged: subjectMissing || availableTopics.isEmpty
                          ? null
                          : (value) {
                              setDialogState(() {
                                selectedTopic = value;
                              });
                            },
                    ),
                    if (editing && selectedTopic == null) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr(
                          'Select a current subject and topic if the original is unavailable.',
                          'Pilih subjek dan topik semasa jika pilihan asal tidak tersedia.',
                        ),
                      ),
                    ],
                    if (!subjectMissing && availableTopics.isEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr(
                          'No revision topics available. Please add a revision topic first.',
                          'Tiada topik ulang kaji. Sila tambah topik dahulu.',
                        ),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    ListTile(
                      leading: const Icon(Icons.calendar_month),
                      title: Text(
                        selectedDate == null
                            ? context.tr('Select Date', 'Pilih Tarikh')
                            : '${selectedDate!.day}/'
                                  '${selectedDate!.month}/'
                                  '${selectedDate!.year}',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate:
                              selectedDate != null &&
                                  !DateUtils.dateOnly(selectedDate!).isBefore(
                                    DateUtils.dateOnly(DateTime.now()),
                                  ) &&
                                  !selectedDate!.isAfter(DateTime(2100))
                              ? selectedDate!
                              : DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if (date != null && dialogContext.mounted) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),

                    ListTile(
                      leading: const Icon(Icons.access_time),
                      title: Text(
                        selectedTime == null
                            ? context.tr('Select Time', 'Pilih Masa')
                            : selectedTime!.format(context),
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime ?? TimeOfDay.now(),
                        );

                        if (time != null && dialogContext.mounted) {
                          setDialogState(() {
                            selectedTime = time;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: Text(context.tr('Cancel', 'Batal')),
                ),
                FilledButton(
                  onPressed:
                      subjectMissing ||
                          selectedTopic == null ||
                          !availableTopics.contains(selectedTopic) ||
                          selectedDate == null ||
                          selectedTime == null
                      ? null
                      : () {
                          Navigator.pop(dialogContext, true);
                        },
                  child: Text(
                    editing
                        ? context.tr('Save Changes', 'Simpan Perubahan')
                        : context.tr('Schedule', 'Jadualkan'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true ||
        !mounted ||
        selectedTopic == null ||
        selectedDate == null ||
        selectedTime == null) {
      return;
    }

    final scheduledDate = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (!scheduledDate.isAfter(DateTime.now())) {
      showMessage(
        context.tr(
          'Please select a future time',
          'Sila pilih masa akan datang',
        ),
      );
      return;
    }

    final language = Localizations.localeOf(context).languageCode;
    setState(() => isSaving = true);
    try {
      final pending = await service.getPendingReminders();
      final duplicate = pending.any((r) {
        if (r.id == previous?.id) return false;
        final meta = NotificationService.reminderMetadata(r.payload);
        return meta['examId'] == selectedExam.id &&
            meta['topicId'] == selectedTopic!.id &&
            NotificationService.reminderDate(r.payload) == scheduledDate;
      });
      if (duplicate) {
        if (mounted) {
          showMessage(
            context.tr(
              'This reminder already exists',
              'Peringatan ini sudah wujud',
            ),
          );
        }
        return;
      }
      final usedIds = pending.map((r) => r.id).toSet();
      int id = previous?.id ?? 1;
      if (previous == null) {
        while (usedIds.contains(id)) {
          id++;
        }
      }
      await service.scheduleNotification(
        id: id,
        subject: selectedExam.subjectCode,
        topic: selectedTopic!.topicName.trim(),
        dateTime: scheduledDate,
        language: language,
        previous: previous,
        examId: selectedExam.id,
        topicId: selectedTopic!.id,
      );
      await loadReminders();
      if (!mounted || loadFailed) return;
      showMessage(
        editing
            ? context.tr(
                'Reminder updated!',
                'Peringatan berjaya dikemas kini!',
              )
            : context.tr(
                'Study reminder scheduled!',
                'Peringatan belajar telah dijadualkan!',
              ),
      );
    } catch (e) {
      await loadReminders();
      if (!mounted) return;
      showMessage(
        context.tr(
          'Unable to save reminder: $e',
          'Gagal menyimpan peringatan: $e',
        ),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> deleteReminder(int id) async {
    if (isSaving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Cancel Reminder', 'Batalkan Peringatan')),
        content: Text(
          context.tr(
            'Are you sure you want to cancel this study reminder?',
            'Adakah anda pasti mahu membatalkan peringatan belajar ini?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: Text(context.tr('Keep', 'Kekalkan')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: Text(
              context.tr('Cancel Reminder', 'Batalkan Peringatan'),
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isSaving) return;
    setState(() => isSaving = true);

    try {
      await service.cancelNotification(id);
      await loadReminders();

      if (!mounted) return;
      showMessage(
        context.tr(
          'Reminder cancelled successfully',
          'Peringatan berjaya dibatalkan',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showMessage(context.tr('Error: $e', 'Ralat: $e'));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF17324D);
    final secondaryTextColor = isDark ? const Color(0xFFB9C7D4) : Colors.grey;
    final cardColor = isDark ? const Color(0xFF152331) : Colors.white;
    final accentColor = isDark
        ? const Color(0xFF8FC5DF)
        : const Color(0xFF244E68);
    final accentBackground = isDark
        ? const Color(0xFF344657)
        : const Color(0xFFE6EEF3);
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr(
                  'Unable to load reminders.',
                  'Gagal memuatkan peringatan.',
                ),
              ),
              FilledButton.icon(
                onPressed: isSaving ? null : loadReminders,
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Retry', 'Cuba Lagi')),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: loadReminders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr('Never Miss a Revision', 'Jangan Terlepas Ulang Kaji'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryTextColor,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            context.tr(
              'Plan your study sessions and stay on track.',
              'Rancang sesi belajar dan kekal fokus.',
            ),
            style: TextStyle(color: secondaryTextColor),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF244E68),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.notifications_active,
                  size: 32,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('Upcoming Reminders', 'Peringatan Akan Datang'),
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  '${reminders.length}',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  context.tr(
                    'Keep preparing for your exams!',
                    'Teruskan persediaan peperiksaan anda!',
                  ),
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: isSaving ? null : addReminder,
            icon: const Icon(Icons.add),
            label: Text(
              context.tr('Add Study Reminder', 'Tambah Peringatan Belajar'),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            context.tr('Scheduled Reminders', 'Peringatan Berjadual'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryTextColor,
            ),
          ),

          const SizedBox(height: 12),

          if (reminders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  context.tr(
                    'No study reminders yet.',
                    'Tiada peringatan belajar lagi.',
                  ),
                  style: TextStyle(color: secondaryTextColor),
                ),
              ),
            ),

          ...reminders.map((reminder) {
            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: accentBackground,
                          child: Icon(
                            Icons.notifications_active,
                            color: accentColor,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reminder.title ??
                                    context.tr(
                                      'Study Reminder',
                                      'Peringatan Belajar',
                                    ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: primaryTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                reminder.body ?? '',
                                style: TextStyle(color: secondaryTextColor),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          tooltip: context.tr(
                            'Edit Reminder',
                            'Edit Peringatan',
                          ),
                          onPressed: isSaving
                              ? null
                              : () => openReminderEditor(reminder),
                          icon: Icon(Icons.edit_outlined, color: accentColor),
                        ),
                        IconButton(
                          tooltip: context.tr(
                            'Cancel Reminder',
                            'Batalkan Peringatan',
                          ),
                          onPressed: isSaving
                              ? null
                              : () {
                                  deleteReminder(reminder.id);
                                },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 24),

                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month,
                          size: 20,
                          color: accentColor,
                        ),
                        const SizedBox(width: 10),
                        Text(formatReminderDate(reminder.payload)),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Icon(Icons.access_time, size: 20, color: accentColor),
                        const SizedBox(width: 10),
                        Text(formatReminderTime(reminder.payload)),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF234537)
                            : const Color(0xFFE5F5E9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.tr('Scheduled', 'Dijadualkan'),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFA7E4BE)
                              : const Color(0xFF237A43),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
