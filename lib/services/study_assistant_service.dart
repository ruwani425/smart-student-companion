import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/ai_config.dart';
import 'local_storage_service.dart';
import 'study_ml_service.dart';

/// Suggested in-app destination attached to an assistant reply.
enum AssistantRouteTarget {
  assignments,
  timetable,
  exams,
  notes,
  studyPlanner,
  analytics,
}

/// Single chat message in the Hybrid Study Assistant conversation.
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String sourceLabel;
  final AssistantRouteTarget? actionTarget;
  final String? actionLabel;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.sourceLabel = 'On-Device Assistant',
    this.actionTarget,
    this.actionLabel,
  });
}

/// Hybrid Study Assistant supporting 100% offline schedule + on-device ML
/// reasoning and optional Gemini AI responses via a safe backend proxy or
/// user-provided API key stored locally on device.
class StudyAssistantService extends ChangeNotifier {
  StudyAssistantService._();

  static final StudyAssistantService instance = StudyAssistantService._();

  static const String _prefProxyUrl = 'ai_proxy_url_v1';
  static const String _prefApiKey = 'ai_gemini_key_v1';

  final List<ChatMessage> messages = <ChatMessage>[];
  String _savedProxyUrl = '';
  String _savedApiKey = '';
  bool _initialized = false;

  String get activeProxyUrl =>
      _savedProxyUrl.trim().isNotEmpty ? _savedProxyUrl.trim() : AiConfig.geminiProxyUrl.trim();

  String get activeApiKey =>
      _savedApiKey.trim().isNotEmpty ? _savedApiKey.trim() : AiConfig.geminiApiKey.trim();

  bool get isCloudAiConfigured =>
      activeProxyUrl.isNotEmpty || activeApiKey.isNotEmpty;

  String get modeLabel => 'AI Study Coach';

  /// Loads saved AI endpoint/key preferences and seeds the welcome message.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedProxyUrl = prefs.getString(_prefProxyUrl) ?? '';
      _savedApiKey = prefs.getString(_prefApiKey) ?? '';
    } catch (_) {}

    if (messages.isEmpty) {
      messages.add(_buildWelcomeMessage());
    }
    notifyListeners();
  }

  /// Ensures welcome greeting exists even before async init completes.
  void ensureWelcomeMessage() {
    if (messages.isEmpty) {
      messages.add(_buildWelcomeMessage());
    }
  }

  ChatMessage _buildWelcomeMessage() {
    final name = LocalStorageService.instance.profile.name.trim();
    final greetingName = name.isEmpty || name == 'Student'
        ? 'there'
        : name.split(' ').first;
    return ChatMessage(
      id: 'welcome',
      text:
          'Hi $greetingName! I am your Study Assistant.\n\n'
          'Ask me about any topic, or tap a shortcut below to check your deadlines, classes, exams, notes, and study readiness.',
      isUser: false,
      timestamp: DateTime.now(),
      sourceLabel: 'Study Assistant',
    );
  }

  /// Saves optional proxy URL and/or personal Gemini API key locally on device.
  Future<void> updateCloudConfig({
    required String proxyUrl,
    required String apiKey,
  }) async {
    _savedProxyUrl = proxyUrl.trim();
    _savedApiKey = apiKey.trim();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_savedProxyUrl.isEmpty) {
        await prefs.remove(_prefProxyUrl);
      } else {
        await prefs.setString(_prefProxyUrl, _savedProxyUrl);
      }
      if (_savedApiKey.isEmpty) {
        await prefs.remove(_prefApiKey);
      } else {
        await prefs.setString(_prefApiKey, _savedApiKey);
      }
    } catch (_) {}
  }

  /// Clears conversation messages and restores the initial greeting.
  void clearChat() {
    messages
      ..clear()
      ..add(_buildWelcomeMessage());
    notifyListeners();
  }

  /// Resets in-memory state for isolated tests.
  void resetForTest() {
    messages.clear();
    _savedProxyUrl = '';
    _savedApiKey = '';
    _initialized = false;
    notifyListeners();
  }

  /// Sends a user prompt, calling Gemini Cloud AI when configured and falling
  /// back seamlessly to the Offline Smart Study Assistant if offline/error.
  Future<ChatMessage> sendMessage(
    String rawPrompt, {
    http.Client? httpClient,
  }) async {
    ensureWelcomeMessage();
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty) {
      return _buildWelcomeMessage();
    }

    messages.add(
      ChatMessage(
        id: 'u_${DateTime.now().microsecondsSinceEpoch}',
        text: prompt,
        isUser: true,
        timestamp: DateTime.now(),
        sourceLabel: 'You',
      ),
    );
    notifyListeners();

    ChatMessage reply;
    if (_isDirectLocalQuery(prompt)) {
      reply = _replyOffline(prompt);
    } else if (isCloudAiConfigured) {
      final cloudReply = await _tryCloudGemini(prompt, httpClient: httpClient);
      reply = cloudReply ?? _buildOfflineAiNotice(prompt);
    } else {
      reply = _buildOfflineAiNotice(prompt);
    }

    messages.add(reply);
    notifyListeners();
    return reply;
  }

  bool _isDirectLocalQuery(String rawPrompt) {
    final q = rawPrompt.trim().toLowerCase();
    return _matchesAny(q, [
      'my deadlines',
      'my classes',
      'my notes',
      'exam readiness',
      'study plan',
      'assignment',
      'deadline',
      'homework',
      'lecture',
      'timetable',
      'reminder',
      'note',
    ]) &&
        !_matchesAny(q, ['explain', 'what is', 'how does', 'why', 'quiz', 'summarize']);
  }

  String _cleanMarkdown(String raw) {
    var cleaned = raw.replaceAll('**', '').replaceAll('__', '');
    cleaned = cleaned.replaceAllMapped(
      RegExp(r'(^|\s)\*([^\*\n]+)\*(\s|$|[.,!?])'),
      (m) => '${m[1]}${m[2]}${m[3]}',
    );
    cleaned = cleaned.replaceAll(RegExp(r'`([^`]+)`'), r'$1');
    cleaned = cleaned.replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '');
    return cleaned.trim();
  }

  Future<ChatMessage?> _tryCloudGemini(
    String prompt, {
    http.Client? httpClient,
  }) async {
    final client = httpClient ?? http.Client();
    final shouldClose = httpClient == null;
    try {
      final contextSummary = _buildStudentContextSummary();

      if (activeProxyUrl.isNotEmpty) {
        final uri = Uri.parse(activeProxyUrl);
        final res = await client
            .post(
              uri,
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'message': prompt,
                'context': contextSummary,
              }),
            )
            .timeout(const Duration(seconds: 15));
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final decoded = jsonDecode(res.body);
          final answer = _extractProxyReply(decoded);
          if (answer != null && answer.trim().isNotEmpty) {
            return ChatMessage(
              id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
              text: _cleanMarkdown(answer),
              isUser: false,
              timestamp: DateTime.now(),
              sourceLabel: 'Gemini AI',
            );
          }
        }
        return null;
      }

      if (activeApiKey.isNotEmpty) {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/${AiConfig.geminiModel}:generateContent?key=$activeApiKey',
        );
        final res = await client
            .post(
              uri,
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({
                'systemInstruction': {
                  'parts': [
                    {
                      'text':
                          'You are a concise, encouraging university Study Assistant inside the Smart Student Companion mobile app. '
                          'Reply in plain text without markdown asterisks (** or *). '
                          'Use the student context below when relevant, and never treat "Study Readiness" as a course name.\n\n'
                          '$contextSummary',
                    },
                  ],
                },
                'contents': [
                  {
                    'role': 'user',
                    'parts': [
                      {'text': prompt},
                    ],
                  },
                ],
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (res.statusCode >= 200 && res.statusCode < 300) {
          final decoded = jsonDecode(res.body) as Map<String, dynamic>;
          final candidates = decoded['candidates'] as List<dynamic>?;
          if (candidates != null && candidates.isNotEmpty) {
            final content =
                (candidates.first as Map<String, dynamic>)['content']
                    as Map<String, dynamic>?;
            final parts = content?['parts'] as List<dynamic>?;
            final text = parts != null && parts.isNotEmpty
                ? (parts.first as Map<String, dynamic>)['text'] as String?
                : null;
            if (text != null && text.trim().isNotEmpty) {
              return ChatMessage(
                id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
                text: _cleanMarkdown(text),
                isUser: false,
                timestamp: DateTime.now(),
                sourceLabel: 'Gemini AI',
              );
            }
          }
        }
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      if (shouldClose) {
        client.close();
      }
    }
  }

  String? _extractProxyReply(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      for (final key in ['reply', 'text', 'answer', 'response']) {
        final v = decoded[key];
        if (v is String && v.trim().isNotEmpty) return v;
      }
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = (candidates.first as Map<String, dynamic>)['content']
            as Map<String, dynamic>?;
        final parts = content?['parts'] as List<dynamic>?;
        if (parts != null && parts.isNotEmpty) {
          return (parts.first as Map<String, dynamic>)['text'] as String?;
        }
      }
    }
    return null;
  }

  String _buildStudentContextSummary() {
    final storage = LocalStorageService.instance;
    final ml = StudyMlService.instance.predictFromStorage(storage);
    final pending = storage.assignments.where((a) => !a.isCompleted).toList();
    final upcomingExams = storage.exams.take(3).map(
          (e) => '${e.courseCode} ${e.title} on ${e.date} at ${e.startTime} (prep ${(e.preparationProgress * 100).round()}%)',
        );
    final pendingLines = pending.take(4).map(
          (a) => '${a.courseCode}: ${a.title} [${a.priority}, due ${a.dueDate}]',
        );
    final lectureLines = storage.lectures.take(4).map(
          (l) => '${l.code} ${l.title} (${l.dayOfWeek} ${l.timeRange})',
        );

    final majorText = storage.profile.major.trim().isEmpty
        ? ''
        : ' (${storage.profile.major.trim()})';
    return 'Student: ${storage.profile.name}$majorText\n'
        'Estimated Exam Readiness: ${ml.readinessPercent}% (${ml.riskLabel}), Expected Score: ${ml.predictedExamScore}/100\n'
        'Weekly Studied Hours: ${storage.totalStudiedHoursThisWeek.toStringAsFixed(1)}h\n'
        'Pending Assignments (${pending.length}): ${pendingLines.isEmpty ? "None" : pendingLines.join("; ")}\n'
        'Upcoming Exams (${storage.exams.length}): ${upcomingExams.isEmpty ? "None" : upcomingExams.join("; ")}\n'
        'Lectures (${storage.lectures.length}): ${lectureLines.isEmpty ? "None" : lectureLines.join("; ")}\n'
        'Saved Notes: ${storage.notes.length}';
  }

  ChatMessage _buildOfflineAiNotice(String prompt) {
    final storage = LocalStorageService.instance;
    final ml = StudyMlService.instance.predictFromStorage(storage);
    return ChatMessage(
      id: 'offline_${DateTime.now().microsecondsSinceEpoch}',
      text:
          'You appear to be offline right now. Turn on mobile data or Wi-Fi to get full AI explanations for "${prompt.length > 42 ? '${prompt.substring(0, 42)}...' : prompt}".\n\n'
          'Your current offline summary:\n'
          '• Pending assignments: ${storage.pendingAssignmentsCount}\n'
          '• Upcoming exams: ${storage.exams.length}\n'
          '• Exam readiness: ${ml.readinessPercent}% (${ml.recommendationText})',
      isUser: false,
      timestamp: DateTime.now(),
      sourceLabel: 'Offline Mode',
    );
  }

  /// Pure on-device smart assistant powered by local SQLite data + StudyMlService.
  ChatMessage generateOfflineReplyForTest(String prompt) =>
      _replyOffline(prompt);

  ChatMessage _replyOffline(String prompt, {String fallbackNote = ''}) {
    final q = prompt.toLowerCase();
    final storage = LocalStorageService.instance;
    final ml = StudyMlService.instance.predictFromStorage(storage);
    final id = 'bot_${DateTime.now().microsecondsSinceEpoch}';

    if (_matchesAny(q, ['assignment', 'task', 'deadline', 'due', 'homework'])) {
      final pending = storage.assignments.where((a) => !a.isCompleted).toList();
      if (pending.isEmpty) {
        return ChatMessage(
          id: id,
          text:
              '${fallbackNote}You have 0 pending assignments right now! Great job staying ahead.',
          isUser: false,
          timestamp: DateTime.now(),
          sourceLabel: 'Study Assistant',
          actionTarget: AssistantRouteTarget.assignments,
          actionLabel: 'Open Assignments',
        );
      }
      final lines = pending
          .take(4)
          .map((a) => '• ${a.title} (${a.courseCode}) — ${a.dueDate} [${a.priority}]')
          .join('\n');
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}You have ${pending.length} pending assignment${pending.length == 1 ? '' : 's'}:\n$lines\n\nTip: Tackle High-priority or Overdue items first in a 45-min Focus block.',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.assignments,
        actionLabel: 'View Assignments',
      );
    }

    if (_matchesAny(q, ['ml', 'predict', 'ready', 'readiness', 'score', 'analytics', 'progress'])) {
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}Exam Readiness Forecast:\n'
            '• Current Readiness: ${ml.readinessPercent}% (${ml.riskLabel})\n'
            '• Expected Exam Score: ${ml.predictedExamScore}/100\n'
            '• Weekly Focus Logged: ${storage.totalStudiedHoursThisWeek.toStringAsFixed(1)} hrs\n'
            '• Suggested Next Step: ${ml.recommendationText}',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.analytics,
        actionLabel: 'Open Analytics',
      );
    }

    if (_matchesAny(q, ['exam', 'quiz', 'midterm', 'final', 'test'])) {
      if (storage.exams.isEmpty) {
        return ChatMessage(
          id: id,
          text:
              '${fallbackNote}No exams are scheduled yet. Your current exam readiness is ${ml.readinessPercent}% (expected score ${ml.predictedExamScore}/100).',
          isUser: false,
          timestamp: DateTime.now(),
          sourceLabel: 'Study Assistant',
          actionTarget: AssistantRouteTarget.exams,
          actionLabel: 'Open Exams',
        );
      }
      final lines = storage.exams
          .take(3)
          .map(
            (e) =>
                '• ${e.courseCode}: ${e.title} (${e.date} at ${e.startTime}) — ${(e.preparationProgress * 100).round()}% prepared',
          )
          .join('\n');
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}Upcoming Exams:\n$lines\n\nReadiness Forecast: ${ml.readinessPercent}% (${ml.riskLabel}) — ${ml.recommendationText}',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.exams,
        actionLabel: 'Open Exams',
      );
    }

    if (_matchesAny(q, ['lecture', 'timetable', 'class', 'schedule', 'today'])) {
      if (storage.lectures.isEmpty) {
        return ChatMessage(
          id: id,
          text:
              '${fallbackNote}Your weekly timetable is currently empty. Add your classes so I can remind you before lectures start!',
          isUser: false,
          timestamp: DateTime.now(),
          sourceLabel: 'Study Assistant',
          actionTarget: AssistantRouteTarget.timetable,
          actionLabel: 'Open Timetable',
        );
      }
      final lines = storage.lectures
          .take(4)
          .map((l) => '• ${l.dayOfWeek}: ${l.code} ${l.title} (${l.timeRange})')
          .join('\n');
      return ChatMessage(
        id: id,
        text: '${fallbackNote}Your scheduled lectures:\n$lines',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.timetable,
        actionLabel: 'View Timetable',
      );
    }

    if (_matchesAny(q, ['note', 'notes', 'summary', 'scan', 'ocr'])) {
      if (storage.notes.isEmpty) {
        return ChatMessage(
          id: id,
          text:
              '${fallbackNote}You have 0 saved notes yet. Try creating a note or scanning textbook/whiteboard text with the camera!',
          isUser: false,
          timestamp: DateTime.now(),
          sourceLabel: 'Study Assistant',
          actionTarget: AssistantRouteTarget.notes,
          actionLabel: 'Open Notes',
        );
      }
      final lines = storage.notes
          .take(3)
          .map((n) => '• [${n.courseCode}] ${n.title}')
          .join('\n');
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}You have ${storage.notes.length} saved study note${storage.notes.length == 1 ? '' : 's'}:\n$lines',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.notes,
        actionLabel: 'Browse Notes',
      );
    }

    if (_matchesAny(q, ['study', 'plan', 'focus', 'pomodoro', 'session', 'tips'])) {
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}Recommended Study Plan:\n'
            '1. Run a ${ml.recommendedMinutes}-min Focus Mode block on ${ml.prioritySubject}.\n'
            '2. Use active recall: write 3 key concepts from memory after each block.\n'
            '3. Take a 5–10 min break before your next session.\n\n'
            'Current readiness: ${ml.readinessPercent}% (expected score ${ml.predictedExamScore}/100).',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
        actionTarget: AssistantRouteTarget.studyPlanner,
        actionLabel: 'Open Study Planner',
      );
    }

    if (_matchesAny(q, ['hi', 'hello', 'hey', 'help', 'start'])) {
      return ChatMessage(
        id: id,
        text:
            '${fallbackNote}Here is what I can help with:\n'
            '• Check pending deadlines & upcoming exams\n'
            '• View your lectures, notes & exam readiness\n'
            '• Build a focused study plan\n'
            '• Answer subject questions with AI when online',
        isUser: false,
        timestamp: DateTime.now(),
        sourceLabel: 'Study Assistant',
      );
    }

    return ChatMessage(
      id: id,
      text:
          '${fallbackNote}Summary for "${prompt.length > 42 ? '${prompt.substring(0, 42)}...' : prompt}":\n'
          '• Pending assignments: ${storage.pendingAssignmentsCount}\n'
          '• Scheduled exams: ${storage.exams.length}\n'
          '• Exam readiness: ${ml.readinessPercent}% (${ml.recommendationText})',
      isUser: false,
      timestamp: DateTime.now(),
      sourceLabel: 'Study Assistant',
    );
  }

  static bool _matchesAny(String haystack, List<String> keywords) {
    for (final k in keywords) {
      if (haystack.contains(k)) return true;
    }
    return false;
  }
}
