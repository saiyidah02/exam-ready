import 'package:flutter/material.dart';
import '../services/localization_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/exam_model.dart';
import '../models/revision_model.dart';
import '../services/notification_service.dart';

class ReminderScreen extends StatefulWidget {
  final List<Exam> exams;
  final List<RevisionTopic> topics;

  const ReminderScreen({
    super.key,
    required this.exams,
    required this.topics,
  });

  @override
  State<ReminderScreen> createState() =>
      _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final service = NotificationService.instance;

  List<PendingNotificationRequest> reminders = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReminders();
  }

  Future<void> loadReminders() async {
    try {
     final result = await service.getPendingReminders();

result.sort((a, b) {
  final dateA = DateTime.tryParse(a.payload ?? '');
  final dateB = DateTime.tryParse(b.payload ?? '');

  if (dateA == null && dateB == null) return 0;
  if (dateA == null) return 1;
  if (dateB == null) return -1;

  return dateA.compareTo(dateB);
});

      if (!mounted) return;

      setState(() {
        reminders = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      if (!mounted) return;
       showMessage(context.tr('Error: $e', 'Ralat: $e'));
    }
  }
   String formatReminderDate(String? payload) {
  if (payload == null || payload.isEmpty) {
    return context.tr('Date not available', 'Tarikh tidak tersedia');
  }

  final date = DateTime.tryParse(payload);

  if (date == null) {
    return context.tr('Date not available', 'Tarikh tidak tersedia');
  }

  return '${date.day}/${date.month}/${date.year}';
}

String formatReminderTime(String? payload) {
  if (payload == null || payload.isEmpty) {
    return context.tr('Time not available', 'Masa tidak tersedia');
  }

  final date = DateTime.tryParse(payload);

  if (date == null) {
    return context.tr('Time not available', 'Masa tidak tersedia');
  }

  return TimeOfDay.fromDateTime(date).format(context);
}

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> addReminder() async {
    if (widget.exams.isEmpty) {
      showMessage(context.tr('Please add an examination first', 'Sila tambah peperiksaan dahulu'));
      return;
    }

    Exam selectedExam = widget.exams.first;

    RevisionTopic? selectedTopic;

    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final availableTopics = widget.topics
                .where((topic) => topic.exam.id == selectedExam.id)
                .toList();
            return AlertDialog(
              title: Text(context.tr('Add Study Reminder', 'Tambah Peringatan Belajar')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Exam>(
                      initialValue: selectedExam,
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
                            selectedTopic = null;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<RevisionTopic>(
                      key: ValueKey(selectedExam.id),
                      initialValue: selectedTopic,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.tr('Select Revision Topic', 'Pilih Topik Ulang Kaji'),
                        border: OutlineInputBorder(),
                      ),
                      hint: Text(context.tr('Select Topic', 'Pilih Topik')),
                      items: availableTopics.map((topic) {
                        return DropdownMenuItem<RevisionTopic>(
                          value: topic,
                          child: Text(
                            topic.topicName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: availableTopics.isEmpty
                          ? null
                          : (value) {
                              setDialogState(() {
                                selectedTopic = value;
                              });
                            },
                    ),
                    if (availableTopics.isEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr('No revision topics available. Please add a revision topic first.', 'Tiada topik ulang kaji. Sila tambah topik dahulu.'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    ListTile(
                      leading: const Icon(
                        Icons.calendar_month,
                      ),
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
                              selectedDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if (date != null &&
                            dialogContext.mounted) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.access_time,
                      ),
                      title: Text(
                        selectedTime == null
                            ? context.tr('Select Time', 'Pilih Masa')
                            : selectedTime!.format(context),
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime:
                              selectedTime ?? TimeOfDay.now(),
                        );

                        if (time != null &&
                            dialogContext.mounted) {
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
                  onPressed: selectedTopic == null ||
                          !availableTopics.contains(selectedTopic) ||
                          selectedDate == null || selectedTime == null
                      ? null
                      : () {
                          Navigator.pop(dialogContext, true);
                        },
                  child: Text(context.tr('Schedule', 'Jadualkan')),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted || selectedTopic == null ||
        selectedDate == null || selectedTime == null) return;

    final scheduledDate = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (!scheduledDate.isAfter(DateTime.now())) {
      showMessage(context.tr('Please select a future time', 'Sila pilih masa akan datang'));
      return;
    }

    final usedIds = reminders.map((r) => r.id).toSet();

    int id = 1;

    while (usedIds.contains(id)) {
      id++;
    }

    try {
      await service.scheduleNotification(
        id: id,
        subject: selectedExam.subjectCode,
        topic: selectedTopic!.topicName.trim(),
        dateTime: scheduledDate,
         language: Localizations.localeOf(context).languageCode,
      );

      await loadReminders();

      if (!mounted) return;
       showMessage(context.tr('Study reminder scheduled!', 'Peringatan belajar telah dijadualkan!'));
    } catch (e) {
      if (!mounted) return;
       showMessage(context.tr('Unable to schedule: $e', 'Gagal menjadualkan: $e'));
    }
  }

  Future<void> deleteReminder(int id) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.tr('Cancel Reminder', 'Batalkan Peringatan')),
      content: Text(
        context.tr('Are you sure you want to cancel this study reminder?', 'Adakah anda pasti mahu membatalkan peringatan belajar ini?'),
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

  if (confirmed != true || !mounted) return;

  try {
    await service.cancelNotification(id);
    await loadReminders();

    if (!mounted) return;
     showMessage(context.tr('Reminder cancelled successfully', 'Peringatan berjaya dibatalkan'));
  } catch (e) {
    if (!mounted) return;
       showMessage(context.tr('Error: $e', 'Ralat: $e'));
  }
}

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF17324D);
    final secondaryTextColor = isDark ? const Color(0xFFB9C7D4) : Colors.grey;
    final cardColor = isDark ? const Color(0xFF152331) : Colors.white;
    final accentColor = isDark ? const Color(0xFF8FC5DF) : const Color(0xFF244E68);
    final accentBackground = isDark ? const Color(0xFF344657) : const Color(0xFFE6EEF3);
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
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
            context.tr('Plan your study sessions and stay on track.', 'Rancang sesi belajar dan kekal fokus.'),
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
                  context.tr('Keep preparing for your exams!', 'Teruskan persediaan peperiksaan anda!'),
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: addReminder,
            icon: const Icon(Icons.add),
            label: Text(context.tr('Add Study Reminder', 'Tambah Peringatan Belajar')),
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
                  context.tr('No study reminders yet.', 'Tiada peringatan belajar lagi.'),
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
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title ?? context.tr('Study Reminder', 'Peringatan Belajar'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reminder.body ?? '',
                      style: TextStyle(
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {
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
              Text(
                formatReminderDate(reminder.payload),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 20,
                color: accentColor,
              ),
              const SizedBox(width: 10),
              Text(
                formatReminderTime(reminder.payload),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF234537) : const Color(0xFFE5F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.tr('Scheduled', 'Dijadualkan'),
              style: TextStyle(
                color: isDark ? const Color(0xFFA7E4BE) : const Color(0xFF237A43),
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