import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/assignment.dart';
import '../models/exam.dart';
import '../models/lecture.dart';
import '../models/note.dart';
import '../models/reminder_item.dart';
import '../models/study_session.dart';

/// SQLite persistence layer using `sqflite` for offline-first Android storage.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'smart_student_companion.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _database = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE assignments (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        courseCode TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        priority TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT NOT NULL,
        isCompleted INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE lectures (
        id TEXT PRIMARY KEY,
        code TEXT NOT NULL,
        title TEXT NOT NULL,
        dayOfWeek TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        location TEXT NOT NULL,
        lecturer TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE exams (
        id TEXT PRIMARY KEY,
        courseCode TEXT NOT NULL,
        examType TEXT NOT NULL,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        startTime TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        location TEXT NOT NULL,
        preparationProgress REAL NOT NULL,
        notes TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE notes (
        id TEXT PRIMARY KEY,
        courseCode TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isPinned INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE study_sessions (
        id TEXT PRIMARY KEY,
        courseCode TEXT NOT NULL,
        topic TEXT NOT NULL,
        date TEXT NOT NULL,
        startTime TEXT NOT NULL,
        targetMinutes INTEGER NOT NULL,
        isCompleted INTEGER NOT NULL,
        notes TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE reminders (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        courseCode TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        repeatOption TEXT NOT NULL,
        priorityAlarm INTEGER NOT NULL,
        earlyPreAlert INTEGER NOT NULL,
        notes TEXT NOT NULL,
        category TEXT NOT NULL,
        isRead INTEGER NOT NULL
      )
    ''');
  }

  // --- Assignments ---

  Future<List<Assignment>> getAssignments() async {
    final db = await database;
    final rows = await db.query('assignments');
    return rows
        .map(
          (row) => Assignment(
            id: row['id'] as String,
            title: row['title'] as String,
            courseCode: row['courseCode'] as String,
            dueDate: row['dueDate'] as String,
            priority: row['priority'] as String,
            status: row['status'] as String,
            notes: (row['notes'] as String?) ?? '',
            isCompleted: (row['isCompleted'] as int? ?? 0) == 1,
          ),
        )
        .toList();
  }

  Future<void> upsertAssignment(Assignment item) async {
    final db = await database;
    await db.insert(
      'assignments',
      {
        'id': item.id,
        'title': item.title,
        'courseCode': item.courseCode,
        'dueDate': item.dueDate,
        'priority': item.priority,
        'status': item.status,
        'notes': item.notes,
        'isCompleted': item.isCompleted ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAssignment(String id) async {
    final db = await database;
    await db.delete('assignments', where: 'id = ?', whereArgs: [id]);
  }

  // --- Lectures ---

  Future<List<Lecture>> getLectures() async {
    final db = await database;
    final rows = await db.query('lectures');
    return rows.map(Lecture.fromJson).toList();
  }

  Future<void> upsertLecture(Lecture item) async {
    final db = await database;
    await db.insert(
      'lectures',
      item.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLecture(String id) async {
    final db = await database;
    await db.delete('lectures', where: 'id = ?', whereArgs: [id]);
  }

  // --- Exams ---

  Future<List<Exam>> getExams() async {
    final db = await database;
    final rows = await db.query('exams');
    return rows.map(Exam.fromJson).toList();
  }

  Future<void> upsertExam(Exam item) async {
    final db = await database;
    await db.insert(
      'exams',
      item.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteExam(String id) async {
    final db = await database;
    await db.delete('exams', where: 'id = ?', whereArgs: [id]);
  }

  // --- Notes ---

  Future<List<Note>> getNotes() async {
    final db = await database;
    final rows = await db.query('notes');
    return rows
        .map(
          (row) => Note(
            id: row['id'] as String,
            courseCode: row['courseCode'] as String,
            title: row['title'] as String,
            content: row['content'] as String,
            updatedAt: row['updatedAt'] as String,
            isPinned: (row['isPinned'] as int? ?? 0) == 1,
          ),
        )
        .toList();
  }

  Future<void> upsertNote(Note item) async {
    final db = await database;
    await db.insert(
      'notes',
      {
        'id': item.id,
        'courseCode': item.courseCode,
        'title': item.title,
        'content': item.content,
        'updatedAt': item.updatedAt,
        'isPinned': item.isPinned ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // --- Study Sessions ---

  Future<List<StudySession>> getStudySessions() async {
    final db = await database;
    final rows = await db.query('study_sessions');
    return rows
        .map(
          (row) => StudySession(
            id: row['id'] as String,
            courseCode: row['courseCode'] as String,
            topic: row['topic'] as String,
            date: row['date'] as String,
            startTime: row['startTime'] as String,
            targetMinutes: row['targetMinutes'] as int,
            isCompleted: (row['isCompleted'] as int? ?? 0) == 1,
            notes: (row['notes'] as String?) ?? '',
          ),
        )
        .toList();
  }

  Future<void> upsertStudySession(StudySession item) async {
    final db = await database;
    await db.insert(
      'study_sessions',
      {
        'id': item.id,
        'courseCode': item.courseCode,
        'topic': item.topic,
        'date': item.date,
        'startTime': item.startTime,
        'targetMinutes': item.targetMinutes,
        'isCompleted': item.isCompleted ? 1 : 0,
        'notes': item.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteStudySession(String id) async {
    final db = await database;
    await db.delete('study_sessions', where: 'id = ?', whereArgs: [id]);
  }

  // --- Reminders ---

  Future<List<ReminderItem>> getReminders() async {
    final db = await database;
    final rows = await db.query('reminders');
    return rows
        .map(
          (row) => ReminderItem(
            id: row['id'] as String,
            title: row['title'] as String,
            courseCode: row['courseCode'] as String,
            date: row['date'] as String,
            time: row['time'] as String,
            repeatOption: (row['repeatOption'] as String?) ?? 'Once',
            priorityAlarm: (row['priorityAlarm'] as int? ?? 1) == 1,
            earlyPreAlert: (row['earlyPreAlert'] as int? ?? 0) == 1,
            notes: (row['notes'] as String?) ?? '',
            category: (row['category'] as String?) ?? 'Reminder',
            isRead: (row['isRead'] as int? ?? 0) == 1,
          ),
        )
        .toList();
  }

  Future<void> upsertReminder(ReminderItem item) async {
    final db = await database;
    await db.insert(
      'reminders',
      {
        'id': item.id,
        'title': item.title,
        'courseCode': item.courseCode,
        'date': item.date,
        'time': item.time,
        'repeatOption': item.repeatOption,
        'priorityAlarm': item.priorityAlarm ? 1 : 0,
        'earlyPreAlert': item.earlyPreAlert ? 1 : 0,
        'notes': item.notes,
        'category': item.category,
        'isRead': item.isRead ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearAllTables() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('assignments');
      await txn.delete('lectures');
      await txn.delete('exams');
      await txn.delete('notes');
      await txn.delete('study_sessions');
      await txn.delete('reminders');
    });
  }
}
