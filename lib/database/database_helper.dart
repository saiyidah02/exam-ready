import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/exam_model.dart';
import '../models/revision_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('examready.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE exams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subjectCode TEXT NOT NULL,
        subjectName TEXT NOT NULL,
        examDate TEXT NOT NULL,
        venue TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE revision_topics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        examId INTEGER NOT NULL,
        topicName TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (examId)
        REFERENCES exams (id)
        ON DELETE CASCADE
      )
    ''');
  }

  // INSERT EXAM
  Future<int> insertExam(Exam exam) async {
    final db = await database;

    return db.insert(
      'exams',
      exam.toMap(),
    );
  }

  // READ ALL EXAMS
  Future<List<Exam>> getExams() async {
    final db = await database;

    final result = await db.query(
      'exams',
      orderBy: 'examDate ASC',
    );

    return result.map(Exam.fromMap).toList();
  }

  // UPDATE EXAM
  Future<int> updateExam(Exam exam) async {
    final db = await database;

    return db.update(
      'exams',
      exam.toMap(),
      where: 'id = ?',
      whereArgs: [exam.id],
    );
  }

  // DELETE EXAM
  Future<int> deleteExam(int id) async {
    final db = await database;

    return db.delete(
      'exams',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // INSERT REVISION TOPIC
  Future<int> insertRevision(
    RevisionTopic topic,
  ) async {
    final db = await database;

    return db.insert(
      'revision_topics',
      topic.toMap(),
    );
  }

  // READ REVISION TOPICS
  Future<List<RevisionTopic>> getRevisionTopics(
    List<Exam> exams,
  ) async {
    final db = await database;

    final result = await db.query(
      'revision_topics',
      orderBy: 'id ASC',
    );

    final examsById = {
      for (final exam in exams) exam.id: exam,
    };

    final topics = <RevisionTopic>[];

    for (final map in result) {
      final exam = examsById[map['examId']];

      if (exam != null) {
        topics.add(
          RevisionTopic.fromMap(map, exam),
        );
      }
    }

    return topics;
  }

  // UPDATE REVISION TOPIC
  Future<int> updateRevision(
    RevisionTopic topic,
  ) async {
    final db = await database;

    return db.update(
      'revision_topics',
      topic.toMap(),
      where: 'id = ?',
      whereArgs: [topic.id],
    );
  }

  // DELETE REVISION TOPIC
  Future<int> deleteRevision(int id) async {
    final db = await database;

    return db.delete(
      'revision_topics',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}