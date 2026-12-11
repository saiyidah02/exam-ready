import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../services/notification_service.dart';

import 'package:flutter/material.dart';

import '../services/localization_service.dart';
import '../models/exam_model.dart';
import 'add_exam_screen.dart';
import 'exam_screen.dart';
import '../models/revision_model.dart';
import 'revision_screen.dart';
import '../database/database_helper.dart';
import 'reminder_screen.dart';
import '../models/profile_model.dart';
import '../services/profile_services.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Exam> _exams = [];
  final List<RevisionTopic> _revisionTopics = [];

  int _selectedIndex = 0;
  StudentProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _databaseError;

  @override
  void initState() {
    super.initState();
    loadData();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final profile = await ProfileService.instance.getProfile();

    if (!mounted) return;

    setState(() {
      _profile = profile;
    });
  }

  void updateProfile(StudentProfile profile) {
    setState(() {
      _profile = profile;
    });
  }

  Future<void> loadData() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final exams = await DatabaseHelper.instance.getExams();

      final topics = await DatabaseHelper.instance.getRevisionTopics(exams);

      if (!mounted) return;

      setState(() {
        _exams.clear();
        _exams.addAll(exams);

        _revisionTopics.clear();
        _revisionTopics.addAll(topics);

        _isLoading = false;
        _databaseError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _databaseError = e.toString();
      });
    }
  }

  Future<void> saveChange(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isLoading || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await action();
      await loadData();
      if (mounted && _databaseError == null && successMessage != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMessage)));
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Database error: $e', 'Ralat pangkalan data: $e'),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  int get revisionProgress {
    if (_revisionTopics.isEmpty) return 0;

    final completed = _revisionTopics
        .where((topic) => topic.isCompleted)
        .length;

    return (completed / _revisionTopics.length * 100).round();
  }

  Future<void> addRevisionTopic(RevisionTopic topic) async {
    await saveChange(() async {
      await DatabaseHelper.instance.insertRevision(topic);
    }, successMessage: context.tr('Topic added', 'Topik ditambah'));
  }

  Future<void> editRevisionTopic(RevisionTopic topic) async {
    await saveChange(() async {
      final updated = await DatabaseHelper.instance.updateRevision(topic);
      if (updated != 1) {
        throw StateError('Revision topic not found');
      }
    }, successMessage: context.tr('Topic updated', 'Topik dikemas kini'));
  }

  Future<void> toggleRevisionTopic(RevisionTopic topic) async {
    final updatedTopic = RevisionTopic(
      id: topic.id,
      exam: topic.exam,
      topicName: topic.topicName,
      isCompleted: !topic.isCompleted,
    );

    await saveChange(() async {
      await DatabaseHelper.instance.updateRevision(updatedTopic);
    });
  }

  Future<void> deleteRevisionTopic(RevisionTopic topic) async {
    await safeDelete(topic.exam, topic: topic);
  }

  Future<void> addExam() async {
    if (_isLoading || _isSaving) return;

    final exam = await Navigator.push<Exam>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExamScreen(existingExams: List.of(_exams)),
      ),
    );

    if (exam != null && mounted) {
      await saveChange(
        () async {
          await DatabaseHelper.instance.insertExam(exam);
        },
        successMessage: context.tr('Examination added', 'Peperiksaan ditambah'),
      );
    }
  }

  void sortExams() {
    _exams.sort((a, b) => a.examDate.compareTo(b.examDate));
  }

  Future<void> editExam(Exam exam) async {
    if (_isLoading || _isSaving) return;

    final updatedExam = await Navigator.push<Exam>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddExamScreen(existingExam: exam, existingExams: List.of(_exams)),
      ),
    );

    if (updatedExam != null && mounted) {
      await saveChange(
        () async {
          await DatabaseHelper.instance.updateExam(updatedExam);
        },
        successMessage: context.tr(
          'Examination updated',
          'Peperiksaan dikemas kini',
        ),
      );
    }
  }

  Future<void> deleteExam(Exam exam) async {
    await safeDelete(exam);
  }

  Future<void> safeDelete(Exam exam, {RevisionTopic? topic}) async {
    if (_isLoading || _isSaving) return;
    setState(() => _isSaving = true);
    final service = NotificationService.instance;
    final cancelled = <PendingNotificationRequest>[];
    bool deleted = false;
    try {
      final pending = await service.getPendingReminders();
      if (!mounted) return;
      final related = pending.where((reminder) {
        final meta = NotificationService.reminderMetadata(reminder.payload);
        // Never guess the identity of a legacy reminder from its title.
        if (meta['examId'] != exam.id) return false;
        return topic == null || meta['topicId'] == topic.id;
      }).toList();
      final legacyCount = pending
          .where(
            (r) =>
                NotificationService.reminderMetadata(r.payload)['examId'] ==
                null,
          )
          .length;
      final topicCount = _revisionTopics
          .where((t) => t.exam.id == exam.id)
          .length;
      final name = topic?.topicName ?? exam.subjectCode;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            topic == null
                ? dialogContext.tr('Delete Examination?', 'Padam Peperiksaan?')
                : dialogContext.tr(
                    'Delete Revision Topic?',
                    'Padam Topik Ulang Kaji?',
                  ),
          ),
          content: Text(
            [
              dialogContext.tr('Delete "$name"?', 'Padam "$name"?'),
              if (topic == null)
                dialogContext.tr(
                  '$topicCount revision topics will also be deleted.',
                  '$topicCount topik ulang kaji turut dipadam.',
                ),
              dialogContext.tr(
                '${related.length} linked reminders will be cancelled.',
                '${related.length} peringatan berkaitan akan dibatalkan.',
              ),
              if (legacyCount > 0)
                dialogContext.tr(
                  'Older reminders without IDs are kept. Review them manually in Reminders.',
                  'Peringatan lama tanpa ID dikekalkan. Semak secara manual dalam Peringatan.',
                ),
              dialogContext.tr(
                'This action cannot be undone.',
                'Tindakan ini tidak boleh dibatalkan.',
              ),
            ].join('\n\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogContext.tr('Cancel', 'Batal')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                dialogContext.tr('Delete', 'Padam'),
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      for (final reminder in related) {
        cancelled.add(reminder);
        await service.cancelNotification(reminder.id);
      }
      final count = topic == null
          ? await DatabaseHelper.instance.deleteExam(exam.id!)
          : await DatabaseHelper.instance.deleteRevision(topic.id!);
      if (count != 1) throw StateError('Record not found');
      deleted = true;
      await loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Deleted successfully', 'Berjaya dipadam')),
        ),
      );
    } catch (error) {
      bool recoveryFailed = false;
      if (!deleted) {
        for (final reminder in cancelled) {
          try {
            await service.restoreReminder(reminder);
          } catch (_) {
            recoveryFailed = true;
          }
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            recoveryFailed
                ? context.tr(
                    'Deletion failed. Check scheduled reminders.',
                    'Gagal memadam. Semak peringatan berjadual.',
                  )
                : context.tr(
                    'Unable to delete: $error',
                    'Gagal memadam: $error',
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget buildStatCard(IconData icon, String value, String label) {
    final colors = Theme.of(context).colorScheme;
    final cardColor = Theme.of(context).cardTheme.color ?? colors.surface;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildDashboard() {
    final colors = Theme.of(context).colorScheme;
    final cardColor = Theme.of(context).cardTheme.color ?? colors.surface;
    final upcomingExams = _exams.where((exam) => exam.daysLeft >= 0).toList();

    final Exam? nextExam = upcomingExams.isEmpty ? null : upcomingExams.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(
              'Hello, ${_profile?.firstName ?? 'Student'}!',
              'Hai, ${_profile?.firstName ?? 'Pelajar'}!',
            ),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              'Ready for your next examination?',
              'Bersedia untuk peperiksaan seterusnya?',
            ),
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),

          // Upcoming examination
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF244E68),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.calendar_month, color: Colors.white, size: 32),
                const SizedBox(height: 12),
                Text(
                  context.tr('Upcoming Examination', 'Peperiksaan Akan Datang'),
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  nextExam == null
                      ? context.tr(
                          'No upcoming exam',
                          'Tiada peperiksaan akan datang',
                        )
                      : nextExam.subjectCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (nextExam != null) ...[
                  Text(
                    nextExam.subjectName,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    nextExam.daysLeft == 0
                        ? context.tr('Today!', 'Hari ini!')
                        : context.tr(
                            '${nextExam.daysLeft} days left',
                            '${nextExam.daysLeft} hari lagi',
                          ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else
                  Text(
                    context.tr(
                      'Add your examination to get started.',
                      'Tambah peperiksaan anda untuk bermula.',
                    ),
                    style: TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: buildStatCard(
                  Icons.menu_book_rounded,
                  '${upcomingExams.length}',
                  context.tr('Upcoming Exams', 'Peperiksaan Akan Datang'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildStatCard(
                  Icons.checklist_rounded,
                  '$revisionProgress%',
                  context.tr('Revision Progress', 'Kemajuan Ulang Kaji'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('My Examinations', 'Peperiksaan Saya'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
                child: Text(context.tr('View All', 'Lihat Semua')),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (_exams.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 50,
                    color: Color(0xFF8AA8B9),
                  ),
                  SizedBox(height: 12),
                  Text(
                    context.tr(
                      'No examinations added',
                      'Tiada peperiksaan ditambah',
                    ),
                  ),
                ],
              ),
            )
          else
            ..._exams.map(
              (exam) => Card(
                color: cardColor,
                child: ListTile(
                  textColor: colors.onSurface,
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.menu_book,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    exam.subjectCode,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    exam.subjectName,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  trailing: Text(
                    exam.daysLeft < 0
                        ? context.tr('Completed', 'Selesai')
                        : exam.daysLeft == 0
                        ? context.tr('Today', 'Hari ini')
                        : context.tr(
                            '${exam.daysLeft} days',
                            '${exam.daysLeft} hari',
                          ),
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  onTap: () => editExam(exam),
                ),
              ),
            ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: addExam,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Add Examination', 'Tambah Peperiksaan')),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF244E68),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildDashboard(),
      ExamScreen(exams: _exams, onEdit: editExam, onDelete: deleteExam),
      RevisionScreen(
        exams: _exams,
        topics: _revisionTopics,
        onAdd: addRevisionTopic,
        onEdit: editRevisionTopic,
        onToggle: toggleRevisionTopic,
        onDelete: deleteRevisionTopic,
      ),
      ReminderScreen(exams: _exams, topics: _revisionTopics),

      ProfileScreen(
        profile: _profile,
        totalExams: _exams.length,
        revisionProgress: revisionProgress,
        onProfileUpdated: updateProfile,
      ),
    ];

    final titles = [
      'ExamReady',
      context.tr('Examination Schedule', 'Jadual Peperiksaan'),
      context.tr('Revision Checklist', 'Senarai Ulang Kaji'),
      context.tr('Study Reminders', 'Peringatan Belajar'),
      context.tr('My Profile', 'Profil Saya'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: _isSaving
                ? null
                : () {
                    setState(() {
                      _selectedIndex = 3;
                    });
                  },
          ),
        ],
      ),
      body: _isLoading || _isSaving
          ? const Center(child: CircularProgressIndicator())
          : _databaseError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.tr(
                        'Unable to load data. Please try again.',
                        'Gagal memuatkan data. Sila cuba lagi.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: loadData,
                      icon: const Icon(Icons.refresh),
                      label: Text(context.tr('Retry', 'Cuba Lagi')),
                    ),
                  ],
                ),
              ),
            )
          : pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: _isLoading || _isSaving || _databaseError != null
                  ? null
                  : addExam,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF244E68)
            : const Color(0xFFC9DDE0),
        backgroundColor: Theme.of(context).navigationBarTheme.backgroundColor,
        onDestinationSelected: (index) {
          if (_isSaving) return;
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: context.tr('Home', 'Utama'),
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: context.tr('Exams', 'Peperiksaan'),
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist),
            label: context.tr('Revision', 'Ulang Kaji'),
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: context.tr('Reminders', 'Peringatan'),
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: context.tr('Profile', 'Profil'),
          ),
        ],
      ),
    );
  }
}
