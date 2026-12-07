import 'package:flutter/material.dart';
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
  final profile =
      await ProfileService.instance.getProfile();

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
  try {
    final exams =
        await DatabaseHelper.instance.getExams();

    final topics = await DatabaseHelper.instance
        .getRevisionTopics(exams);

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
  Future<void> Function() action,
) async {
  if (_isLoading || _isSaving) return;

  setState(() {
    _isSaving = true;
  });

  try {
    await action();
    await loadData();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Database error: $e')),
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

  return (
    completed / _revisionTopics.length * 100
  ).round();
}

Future<void> addRevisionTopic(
  RevisionTopic topic,
) async {
  await saveChange(() async {
    await DatabaseHelper.instance
        .insertRevision(topic);
  });
}

Future<void> toggleRevisionTopic(
  RevisionTopic topic,
) async {
  final updatedTopic = RevisionTopic(
    id: topic.id,
    exam: topic.exam,
    topicName: topic.topicName,
    isCompleted: !topic.isCompleted,
  );

  await saveChange(() async {
    await DatabaseHelper.instance
        .updateRevision(updatedTopic);
  });
}

Future<void> deleteRevisionTopic(
  RevisionTopic topic,
) async {
  await saveChange(() async {
    await DatabaseHelper.instance
        .deleteRevision(topic.id!);
  });
}

  Future<void> addExam() async {
  if (_isLoading || _isSaving) return;

  final exam = await Navigator.push<Exam>(
    context,
    MaterialPageRoute(
      builder: (context) => const AddExamScreen(),
    ),
  );

  if (exam != null && mounted) {
    await saveChange(() async {
      await DatabaseHelper.instance.insertExam(exam);
    });
  }
}

  void sortExams() {
    _exams.sort(
      (a, b) => a.examDate.compareTo(b.examDate),
    );
  }

 Future<void> editExam(Exam exam) async {
  if (_isLoading || _isSaving) return;

  final updatedExam = await Navigator.push<Exam>(
    context,
    MaterialPageRoute(
      builder: (context) => AddExamScreen(
        existingExam: exam,
      ),
    ),
  );

  if (updatedExam != null && mounted) {
    await saveChange(() async {
      await DatabaseHelper.instance
          .updateExam(updatedExam);
    });
  }
}

  Future<void> deleteExam(Exam exam) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Examination'),
        content: Text(
          'Are you sure you want to delete '
          '${exam.subjectCode}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

   if (confirmed == true && mounted) {
   await saveChange(() async {
    await DatabaseHelper.instance.deleteExam(exam.id!);
  });
}
  }

  Widget buildStatCard(
    IconData icon,
    String value,
    String label,
  ) {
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
          Icon(
            icon,
            color: colors.primary,
            size: 28,
          ),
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
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDashboard() {
    final colors = Theme.of(context).colorScheme;
    final cardColor = Theme.of(context).cardTheme.color ?? colors.surface;
    final upcomingExams = _exams
        .where((exam) => exam.daysLeft >= 0)
        .toList();

    final Exam? nextExam = upcomingExams.isEmpty
        ? null
        : upcomingExams.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${_profile?.firstName ?? 'Student'}!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ready for your next examination?',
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Upcoming Examination',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  nextExam == null
                      ? 'No upcoming exam'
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
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    nextExam.daysLeft == 0
                        ? 'Today!'
                        : '${nextExam.daysLeft} days left',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else
                  const Text(
                    'Add your examination to get started.',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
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
                  'Upcoming Exams',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildStatCard(
                Icons.checklist_rounded,
               '$revisionProgress%',
               'Revision Progress',
),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Examinations',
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
                child: const Text('View All'),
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
              child: const Column(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 50,
                    color: Color(0xFF8AA8B9),
                  ),
                  SizedBox(height: 12),
                  Text('No examinations added'),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    exam.subjectName,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  trailing: Text(
                    exam.daysLeft < 0
                        ? 'Completed'
                        : exam.daysLeft == 0
                            ? 'Today'
                            : '${exam.daysLeft} days',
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
              label: const Text('Add Examination'),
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
      ExamScreen(
        exams: _exams,
        onEdit: editExam,
        onDelete: deleteExam,
      ),
      RevisionScreen(
  exams: _exams,
  topics: _revisionTopics,
  onAdd: addRevisionTopic,
  onToggle: toggleRevisionTopic,
  onDelete: deleteRevisionTopic,
),
      ReminderScreen(
      exams: _exams,
      ),

      ProfileScreen(
    profile: _profile,
    totalExams: _exams.length,
    revisionProgress: revisionProgress,
    onProfileUpdated: updateProfile,
  ),
    ];

    final titles = [
      'ExamReady',
      'Examination Schedule',
      'Revision Checklist',
      'Study Reminders',
      'My Profile',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
            ),
            onPressed: () {
              setState(() {
                _selectedIndex = 3;
              });
            },
          ),
        ],
      ),
      body: _isLoading || _isSaving
    ? const Center(
        child: CircularProgressIndicator(),
      )
    : _databaseError != null
        ? Center(
            child: Text(
              'Unable to load database: $_databaseError',
            ),
          )
        : pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: addExam,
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
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Exams',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist),
            label: 'Revision',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Reminders',
          ),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
       ),
        ],
      ),
    );
  }
}