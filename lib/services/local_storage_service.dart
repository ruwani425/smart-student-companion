import 'dart:convert';

import '../models/assignment.dart';
import '../models/exam.dart';
import '../models/lecture.dart';
import '../models/note.dart';
import '../models/study_session.dart';

/// Offline-first local data store for assignments, lectures, exams, notes,
/// and study sessions. Currently holds structured seed data in memory and
/// supports JSON backup export/import; ready to back with `shared_preferences`
/// or `sqflite`.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  final List<Assignment> assignments = [
    const Assignment(
      id: 'a1',
      title: 'Calculus Problem Set 5',
      courseCode: 'MATH 204',
      dueDate: 'Dec 17, 11:59 PM',
      priority: 'High',
      status: 'Overdue',
    ),
    const Assignment(
      id: 'a2',
      title: 'Operating Systems Lab 3',
      courseCode: 'CS 301',
      dueDate: 'Dec 19, 11:59 PM',
      priority: 'High',
      status: 'In Progress',
    ),
    const Assignment(
      id: 'a3',
      title: 'Database Schema Essay',
      courseCode: 'CS 240',
      dueDate: 'Dec 21, 11:59 PM',
      priority: 'Medium',
      status: 'Pending',
    ),
    const Assignment(
      id: 'a4',
      title: 'Algorithm Proof Worksheet',
      courseCode: 'CS 202',
      dueDate: 'Dec 15, 11:59 PM',
      priority: 'Low',
      status: 'Completed',
      isCompleted: true,
    ),
  ];

  final List<Lecture> lectures = [
    const Lecture(
      id: 'l1',
      code: 'CS 202',
      title: 'Data Structures',
      dayOfWeek: 'Friday',
      startTime: '10:00',
      endTime: '11:30',
      location: 'Eng. Hall 304',
      lecturer: 'Prof. Sarah Jenkins',
    ),
    const Lecture(
      id: 'l2',
      code: 'MATH 204',
      title: 'Linear Algebra',
      dayOfWeek: 'Friday',
      startTime: '13:30',
      endTime: '15:00',
      location: 'Science 112',
      lecturer: 'Dr. Marcus Vance',
    ),
    const Lecture(
      id: 'l3',
      code: 'CS 301',
      title: 'Operating Systems Lab',
      dayOfWeek: 'Friday',
      startTime: '15:30',
      endTime: '17:00',
      location: 'Computing Lab 2',
      lecturer: 'TA Elena Rostova',
    ),
  ];

  final List<Exam> exams = [
    const Exam(
      id: 'e1',
      courseCode: 'CS 202',
      examType: 'Written Final',
      title: 'Algorithms & Complexity',
      date: 'Dec 22, 2026',
      startTime: '09:00 AM',
      durationMinutes: 150,
      location: 'Main Hall B',
      preparationProgress: 0.75,
    ),
    const Exam(
      id: 'e2',
      courseCode: 'MATH 204',
      examType: 'Midterm Retake',
      title: 'Linear Algebra',
      date: 'Dec 27, 2026',
      startTime: '01:00 PM',
      durationMinutes: 105,
      location: 'Science 112',
      preparationProgress: 0.90,
    ),
  ];

  final List<Note> notes = [
    const Note(
      id: 'n1',
      courseCode: 'CS 202',
      title: 'Graph Traversal Cheat Sheet',
      content:
          'BFS uses a queue for shortest unweighted paths; DFS uses recursion or a stack for cycle detection.',
      updatedAt: 'Updated Dec 17',
      isPinned: true,
    ),
    const Note(
      id: 'n2',
      courseCode: 'MATH 204',
      title: 'Matrix Diagonalization Steps',
      content:
          'Find characteristic polynomial det(A - λI) = 0, solve for eigenvalues, then compute basis eigenvectors.',
      updatedAt: 'Updated Dec 16',
    ),
    const Note(
      id: 'n3',
      courseCode: 'CS 301',
      title: 'Deadlock Prevention Conditions',
      content:
          'Mutual exclusion, hold and wait, no preemption, and circular wait must all hold simultaneously.',
      updatedAt: 'Updated Dec 14',
    ),
  ];

  final List<StudySession> studySessions = [
    const StudySession(
      id: 's1',
      courseCode: 'MATH 204',
      topic: 'Linear Algebra Review',
      date: 'Dec 18, 2026',
      startTime: '04:00 PM',
      targetMinutes: 45,
    ),
    const StudySession(
      id: 's2',
      courseCode: 'CS 202',
      topic: 'Algorithms Past Papers',
      date: 'Dec 18, 2026',
      startTime: '07:00 PM',
      targetMinutes: 60,
    ),
    const StudySession(
      id: 's3',
      courseCode: 'CS 301',
      topic: 'OS Scheduling Trace',
      date: 'Dec 18, 2026',
      startTime: '09:00 AM',
      targetMinutes: 90,
      isCompleted: true,
    ),
  ];

  /// Exports all current academic data as a formatted JSON archive string.
  String exportBackupJson() {
    final payload = {
      'version': '1.0.0',
      'assignments': assignments.map((a) => a.toJson()).toList(),
      'lectures': lectures.map((l) => l.toJson()).toList(),
      'exams': exams.map((e) => e.toJson()).toList(),
      'notes': notes.map((n) => n.toJson()).toList(),
      'studySessions': studySessions.map((s) => s.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Clears all in-memory semester records.
  void resetSemesterData() {
    assignments.clear();
    lectures.clear();
    exams.clear();
    notes.clear();
    studySessions.clear();
  }
}
