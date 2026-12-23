import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/theme_controller.dart';
import '../models/assignment.dart';
import '../models/exam.dart';
import '../models/lecture.dart';
import '../models/note.dart';
import '../models/reminder_item.dart';
import '../models/study_session.dart';
import '../models/student_profile.dart';
import 'database_helper.dart';
import 'notification_service.dart';

/// Offline-first persistence store backed by `sqflite` SQLite (on Android/mobile)
/// and `shared_preferences` for settings, profile, and cross-platform fallback.
class LocalStorageService extends ChangeNotifier {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _prefDarkMode = 'theme_dark_mode_v1';
  static const String _prefLectureAlerts = 'lecture_alerts_enabled_v1';
  static const String _prefDeadlineReminders = 'deadline_reminders_enabled_v1';
  static const String _prefProfile = 'student_profile_v1';
  static const String _prefDbSeeded = 'sqlite_db_seeded_v1';
  static const String _prefFallbackStore = 'fallback_academic_store_v1';

  final List<Assignment> assignments = <Assignment>[];
  final List<Lecture> lectures = <Lecture>[];
  final List<Exam> exams = <Exam>[];
  final List<Note> notes = <Note>[];
  final List<StudySession> studySessions = <StudySession>[];
  final List<ReminderItem> reminders = <ReminderItem>[];

  StudentProfile profile = const StudentProfile();
  bool lectureAlertsEnabled = true;
  bool deadlineRemindersEnabled = true;
  bool _initialized = false;

  bool get _canUseSqflite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Loads persisted settings, student profile, and academic records on startup.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } on MissingPluginException {
      return;
    } catch (_) {
      return;
    }

    final isDark = prefs.getBool(_prefDarkMode) ?? false;
    ThemeController.instance.setDarkMode(isDark, persist: false);

    lectureAlertsEnabled = prefs.getBool(_prefLectureAlerts) ?? true;
    deadlineRemindersEnabled = prefs.getBool(_prefDeadlineReminders) ?? true;
    NotificationService.instance.lectureAlertsEnabled = lectureAlertsEnabled;
    NotificationService.instance.deadlineRemindersEnabled =
        deadlineRemindersEnabled;

    final profileRaw = prefs.getString(_prefProfile);
    if (profileRaw != null && profileRaw.isNotEmpty) {
      try {
        profile = StudentProfile.fromJson(
          jsonDecode(profileRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    if (_canUseSqflite) {
      await _loadOrSeedSqlite(prefs);
    } else {
      await _loadOrSeedFallbackPrefs(prefs);
    }

    notifyListeners();
  }

  Future<void> _loadOrSeedSqlite(SharedPreferences prefs) async {
    try {
      final db = DatabaseHelper.instance;
      final alreadySeeded = prefs.getBool(_prefDbSeeded) ?? false;

      if (!alreadySeeded) {
        for (final item in assignments) {
          await db.upsertAssignment(item);
        }
        for (final item in lectures) {
          await db.upsertLecture(item);
        }
        for (final item in exams) {
          await db.upsertExam(item);
        }
        for (final item in notes) {
          await db.upsertNote(item);
        }
        for (final item in studySessions) {
          await db.upsertStudySession(item);
        }
        for (final item in reminders) {
          await db.upsertReminder(item);
        }
        await prefs.setBool(_prefDbSeeded, true);
        return;
      }

      assignments
        ..clear()
        ..addAll(await db.getAssignments());
      lectures
        ..clear()
        ..addAll(await db.getLectures());
      exams
        ..clear()
        ..addAll(await db.getExams());
      notes
        ..clear()
        ..addAll(await db.getNotes());
      studySessions
        ..clear()
        ..addAll(await db.getStudySessions());
      reminders
        ..clear()
        ..addAll(await db.getReminders());
    } catch (_) {
      await _loadOrSeedFallbackPrefs(prefs);
    }
  }

  Future<void> _loadOrSeedFallbackPrefs(SharedPreferences prefs) async {
    final raw = prefs.getString(_prefFallbackStore);
    if (raw == null || raw.isEmpty) {
      await _saveFallbackPrefs(prefs);
      return;
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      assignments
        ..clear()
        ..addAll(
          ((map['assignments'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(Assignment.fromJson),
        );
      lectures
        ..clear()
        ..addAll(
          ((map['lectures'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(Lecture.fromJson),
        );
      exams
        ..clear()
        ..addAll(
          ((map['exams'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(Exam.fromJson),
        );
      notes
        ..clear()
        ..addAll(
          ((map['notes'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(Note.fromJson),
        );
      studySessions
        ..clear()
        ..addAll(
          ((map['studySessions'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(StudySession.fromJson),
        );
      reminders
        ..clear()
        ..addAll(
          ((map['reminders'] as List?) ?? const [])
              .cast<Map<String, dynamic>>()
              .map(ReminderItem.fromJson),
        );
    } catch (_) {}
  }

  Future<void> _saveFallbackPrefs([SharedPreferences? existingPrefs]) async {
    try {
      final prefs = existingPrefs ?? await SharedPreferences.getInstance();
      final payload = {
        'assignments': assignments.map((a) => a.toJson()).toList(),
        'lectures': lectures.map((l) => l.toJson()).toList(),
        'exams': exams.map((e) => e.toJson()).toList(),
        'notes': notes.map((n) => n.toJson()).toList(),
        'studySessions': studySessions.map((s) => s.toJson()).toList(),
        'reminders': reminders.map((r) => r.toJson()).toList(),
      };
      await prefs.setString(_prefFallbackStore, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> _persistRecordChange(Future<void> Function() sqliteOp) async {
    if (_canUseSqflite) {
      try {
        await sqliteOp();
      } catch (_) {}
    }
    await _saveFallbackPrefs();
  }

  // --- Computed Metrics ---

  int get subjectCount {
    final codes = <String>{
      ...lectures.map((l) => l.code),
      ...assignments.map((a) => a.courseCode.split(' ').take(2).join(' ')),
      ...exams.map((e) => e.courseCode),
    };
    return codes.length;
  }

  int get pendingAssignmentsCount =>
      assignments.where((a) => !a.isCompleted).length;

  int get overdueAssignmentsCount =>
      assignments.where((a) => !a.isCompleted && a.status == 'Overdue').length;

  int get completedAssignmentsCount =>
      assignments.where((a) => a.isCompleted).length;

  int get unreadRemindersCount => reminders.where((r) => !r.isRead).length;

  double get totalStudiedHoursThisWeek {
    final completedMinutes = studySessions
        .where((s) => s.isCompleted)
        .fold<int>(0, (sum, s) => sum + s.targetMinutes);
    return completedMinutes / 60.0;
  }

  String nextId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  // --- Assignment CRUD ---

  Future<void> addAssignment(Assignment item) async {
    assignments.insert(0, item);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertAssignment(item));
  }

  Future<void> updateAssignment(Assignment item) async {
    final index = assignments.indexWhere((a) => a.id == item.id);
    if (index == -1) return;
    assignments[index] = item;
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertAssignment(item));
  }

  Future<void> toggleAssignmentCompletion(String id) async {
    final index = assignments.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = assignments[index];
    final nextDone = !current.isCompleted;
    final updated = current.copyWith(
      isCompleted: nextDone,
      status: nextDone ? 'Completed' : 'In Progress',
    );
    assignments[index] = updated;
    notifyListeners();
    await _persistRecordChange(
      () => DatabaseHelper.instance.upsertAssignment(updated),
    );
  }

  Future<void> deleteAssignment(String id) async {
    assignments.removeWhere((a) => a.id == id);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.deleteAssignment(id));
  }

  // --- Lecture CRUD ---

  Future<void> addLecture(Lecture item) async {
    lectures.add(item);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertLecture(item));
  }

  Future<void> updateLecture(Lecture item) async {
    final index = lectures.indexWhere((l) => l.id == item.id);
    if (index == -1) return;
    lectures[index] = item;
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertLecture(item));
  }

  Future<void> deleteLecture(String id) async {
    lectures.removeWhere((l) => l.id == id);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.deleteLecture(id));
  }

  // --- Exam CRUD ---

  Future<void> addExam(Exam item) async {
    exams.insert(0, item);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertExam(item));
  }

  Future<void> updateExam(Exam item) async {
    final index = exams.indexWhere((e) => e.id == item.id);
    if (index == -1) return;
    exams[index] = item;
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertExam(item));
  }

  Future<void> deleteExam(String id) async {
    exams.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.deleteExam(id));
  }

  // --- Note CRUD ---

  Future<void> addNote(Note item) async {
    notes.insert(0, item);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertNote(item));
  }

  Future<void> updateNote(Note item) async {
    final index = notes.indexWhere((n) => n.id == item.id);
    if (index == -1) return;
    notes[index] = item;
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertNote(item));
  }

  Future<void> toggleNotePin(String id) async {
    final index = notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final updated = notes[index].copyWith(isPinned: !notes[index].isPinned);
    notes[index] = updated;
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertNote(updated));
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n.id == id);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.deleteNote(id));
  }

  // --- Study Session CRUD ---

  Future<void> addStudySession(StudySession item) async {
    studySessions.insert(0, item);
    notifyListeners();
    await _persistRecordChange(
      () => DatabaseHelper.instance.upsertStudySession(item),
    );
  }

  Future<void> completeStudySession(String id) async {
    final index = studySessions.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final updated = studySessions[index].copyWith(isCompleted: true);
    studySessions[index] = updated;
    notifyListeners();
    await _persistRecordChange(
      () => DatabaseHelper.instance.upsertStudySession(updated),
    );
  }

  // --- Reminders & Notifications CRUD ---

  Future<void> addReminder(ReminderItem item) async {
    reminders.insert(0, item);
    notifyListeners();
    await _persistRecordChange(() => DatabaseHelper.instance.upsertReminder(item));
  }

  Future<void> markReminderRead(String id) async {
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1 || reminders[index].isRead) return;
    final updated = reminders[index].copyWith(isRead: true);
    reminders[index] = updated;
    notifyListeners();
    await _persistRecordChange(
      () => DatabaseHelper.instance.upsertReminder(updated),
    );
  }

  Future<void> markAllRemindersRead() async {
    for (var i = 0; i < reminders.length; i++) {
      if (!reminders[i].isRead) {
        final updated = reminders[i].copyWith(isRead: true);
        reminders[i] = updated;
        if (_canUseSqflite) {
          try {
            await DatabaseHelper.instance.upsertReminder(updated);
          } catch (_) {}
        }
      }
    }
    notifyListeners();
    await _saveFallbackPrefs();
  }

  // --- Profile & Settings Persistence ---

  Future<void> updateProfile(StudentProfile nextProfile) async {
    profile = nextProfile;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefProfile, jsonEncode(nextProfile.toJson()));
    } catch (_) {}
  }

  Future<void> persistDarkMode(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefDarkMode, enabled);
    } catch (_) {}
  }

  Future<void> setLectureAlerts(bool enabled) async {
    lectureAlertsEnabled = enabled;
    NotificationService.instance.lectureAlertsEnabled = enabled;
    notifyListeners();
    if (enabled) {
      await NotificationService.instance.requestPermissionIfNeeded();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefLectureAlerts, enabled);
    } catch (_) {}
  }

  Future<void> setDeadlineReminders(bool enabled) async {
    deadlineRemindersEnabled = enabled;
    NotificationService.instance.deadlineRemindersEnabled = enabled;
    notifyListeners();
    if (enabled) {
      await NotificationService.instance.requestPermissionIfNeeded();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefDeadlineReminders, enabled);
    } catch (_) {}
  }

  /// Exports all stored records, profile, and preferences as formatted JSON.
  String exportBackupJson() {
    final payload = {
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile.toJson(),
      'settings': {
        'darkMode': ThemeController.instance.isDark,
        'lectureAlertsEnabled': lectureAlertsEnabled,
        'deadlineRemindersEnabled': deadlineRemindersEnabled,
      },
      'assignments': assignments.map((a) => a.toJson()).toList(),
      'lectures': lectures.map((l) => l.toJson()).toList(),
      'exams': exams.map((e) => e.toJson()).toList(),
      'notes': notes.map((n) => n.toJson()).toList(),
      'studySessions': studySessions.map((s) => s.toJson()).toList(),
      'reminders': reminders.map((r) => r.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Clears all user records from memory, SQLite tables, and fallback prefs.
  Future<void> resetSemesterData() async {
    assignments.clear();
    lectures.clear();
    exams.clear();
    notes.clear();
    studySessions.clear();
    reminders.clear();
    notifyListeners();

    if (_canUseSqflite) {
      try {
        await DatabaseHelper.instance.clearAllTables();
      } catch (_) {}
    }
    await _saveFallbackPrefs();
  }

  /// Restores default sample records in memory (helpful for demo or tests).
  void restoreDefaultsInMemory() {
    assignments
      ..clear()
      ..addAll(_defaultAssignments());
    lectures
      ..clear()
      ..addAll(_defaultLectures());
    exams
      ..clear()
      ..addAll(_defaultExams());
    notes
      ..clear()
      ..addAll(_defaultNotes());
    studySessions
      ..clear()
      ..addAll(_defaultStudySessions());
    reminders
      ..clear()
      ..addAll(_defaultReminders());
    profile = const StudentProfile();
    lectureAlertsEnabled = true;
    deadlineRemindersEnabled = true;
    _initialized = false;
    notifyListeners();
  }

  /// Clears all in-memory records and resets profile/settings for isolated tests.
  void clearInMemoryForTest() {
    assignments.clear();
    lectures.clear();
    exams.clear();
    notes.clear();
    studySessions.clear();
    reminders.clear();
    profile = const StudentProfile();
    lectureAlertsEnabled = true;
    deadlineRemindersEnabled = true;
    _initialized = false;
    notifyListeners();
  }

  static List<Assignment> _defaultAssignments() => const [
        Assignment(
          id: 'a1',
          title: 'Calculus Problem Set 5',
          courseCode: 'MATH 204',
          dueDate: 'Dec 17, 11:59 PM',
          priority: 'High',
          status: 'Overdue',
          notes:
              'Complete integration by parts and partial fraction decomposition problems.',
        ),
        Assignment(
          id: 'a2',
          title: 'Operating Systems Lab 3',
          courseCode: 'CS 301',
          dueDate: 'Dec 19, 11:59 PM',
          priority: 'High',
          status: 'In Progress',
          notes:
              'Implement a multi-level feedback queue scheduler in C and compare turnaround times against Round Robin using the provided trace files.',
        ),
        Assignment(
          id: 'a3',
          title: 'Database Schema Essay',
          courseCode: 'CS 240',
          dueDate: 'Dec 21, 11:59 PM',
          priority: 'Medium',
          status: 'Pending',
          notes:
              'Normalize the library inventory schema up to BCNF and justify index choices.',
        ),
        Assignment(
          id: 'a4',
          title: 'Algorithm Proof Worksheet',
          courseCode: 'CS 202',
          dueDate: 'Dec 15, 11:59 PM',
          priority: 'Medium',
          status: 'Completed',
          notes: 'Submitted Dec 15 • Verified amortized potential function.',
          isCompleted: true,
        ),
      ];

  static List<Lecture> _defaultLectures() => const [
        Lecture(
          id: 'l1',
          code: 'CS 202',
          title: 'Data Structures',
          dayOfWeek: 'Friday',
          startTime: '10:00',
          endTime: '11:30',
          location: 'Eng. Hall 304',
          lecturer: 'Prof. Sarah Jenkins',
          description:
              'Weekly lecture covering AVL trees, red-black tree rotations, and amortized complexity analysis.',
        ),
        Lecture(
          id: 'l2',
          code: 'MATH 204',
          title: 'Linear Algebra',
          dayOfWeek: 'Friday',
          startTime: '13:30',
          endTime: '15:00',
          location: 'Science 112',
          lecturer: 'Dr. Marcus Vance',
          description:
              'Eigenvalues, characteristic polynomials, and symmetric matrix diagonalization.',
        ),
        Lecture(
          id: 'l3',
          code: 'CS 301',
          title: 'Operating Systems Lab',
          dayOfWeek: 'Friday',
          startTime: '15:30',
          endTime: '17:00',
          location: 'Computing Lab 2',
          lecturer: 'TA Elena Rostova',
          description:
              'Hands-on process scheduling trace simulation and CPU utilization benchmarks.',
        ),
      ];

  static List<Exam> _defaultExams() => const [
        Exam(
          id: 'e1',
          courseCode: 'CS 202',
          examType: 'Written Final',
          title: 'Algorithms & Complexity',
          date: 'Dec 22, 2026',
          startTime: '09:00 AM',
          durationMinutes: 150,
          location: 'Main Hall B',
          preparationProgress: 0.75,
          notes:
              'Closed-book final covering dynamic programming, greedy algorithms, graph shortest paths, and NP-completeness.',
        ),
        Exam(
          id: 'e2',
          courseCode: 'MATH 204',
          examType: 'Midterm Retake',
          title: 'Linear Algebra',
          date: 'Dec 27, 2026',
          startTime: '01:00 PM',
          durationMinutes: 105,
          location: 'Science 112',
          preparationProgress: 0.90,
          notes:
              'Midterm retake covering eigenvalues, eigenvectors, diagonalization, and inner products.',
        ),
      ];

  static List<Note> _defaultNotes() => const [
        Note(
          id: 'n1',
          courseCode: 'CS 202',
          title: 'Graph Traversal Cheat Sheet',
          content:
              'BFS uses a queue for shortest unweighted paths; DFS uses recursion or a stack for cycle detection.',
          updatedAt: 'Updated Dec 17',
          isPinned: true,
        ),
        Note(
          id: 'n2',
          courseCode: 'MATH 204',
          title: 'Matrix Diagonalization Steps',
          content:
              'Find characteristic polynomial det(A - λI) = 0, solve for eigenvalues, then compute basis eigenvectors.',
          updatedAt: 'Updated Dec 16',
        ),
        Note(
          id: 'n3',
          courseCode: 'CS 301',
          title: 'Deadlock Prevention Conditions',
          content:
              'Mutual exclusion, hold and wait, no preemption, and circular wait must all hold simultaneously.',
          updatedAt: 'Updated Dec 14',
        ),
      ];

  static List<StudySession> _defaultStudySessions() => const [
        StudySession(
          id: 's1',
          courseCode: 'MATH 204',
          topic: 'Linear Algebra Review',
          date: 'Dec 18, 2026',
          startTime: '04:00 PM',
          targetMinutes: 45,
        ),
        StudySession(
          id: 's2',
          courseCode: 'CS 202',
          topic: 'Algorithms Past Papers',
          date: 'Dec 18, 2026',
          startTime: '07:00 PM',
          targetMinutes: 60,
        ),
        StudySession(
          id: 's3',
          courseCode: 'CS 301',
          topic: 'OS Scheduling Trace',
          date: 'Dec 18, 2026',
          startTime: '09:00 AM',
          targetMinutes: 90,
          isCompleted: true,
        ),
      ];

  static List<ReminderItem> _defaultReminders() => const [
        ReminderItem(
          id: 'r1',
          title: 'Data Structures starts at 10:00 AM',
          courseCode: 'CS 202',
          date: 'Dec 18, 2026',
          time: '10:00 AM',
          notes: 'Eng. Hall, Room 304',
          category: 'Lecture • 15m ago',
          isRead: false,
        ),
        ReminderItem(
          id: 'r2',
          title: 'Operating Systems Lab 3 due tomorrow',
          courseCode: 'CS 301',
          date: 'Dec 19, 2026',
          time: '11:59 PM',
          notes: 'CS 301 • 11:59 PM local deadline',
          category: 'Assignment • 1h ago',
          isRead: false,
        ),
        ReminderItem(
          id: 'r3',
          title: 'Algorithms Final in 4 days',
          courseCode: 'CS 202',
          date: 'Dec 22, 2026',
          time: '09:00 AM',
          notes: 'Dec 22 • Main Hall B',
          category: 'Exam • Yesterday',
          isRead: true,
        ),
      ];
}
