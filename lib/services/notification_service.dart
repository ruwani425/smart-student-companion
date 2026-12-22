import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_item.dart';
import 'local_storage_service.dart';

/// Coordinates real Android/Web local notifications and offline reminder storage
/// via `flutter_local_notifications`.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'smart_student_reminders';
  static const String _channelName = 'Study & Deadline Alerts';
  static const String _channelDescription =
      'Local reminders for upcoming lectures, assignments, exams, and study sessions.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool lectureAlertsEnabled = true;
  bool deadlineRemindersEnabled = true;

  /// Initializes timezone database and native notification plugin on startup.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      tz_data.initializeTimeZones();
    } catch (_) {}

    if (kIsWeb) return;

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(settings: initSettings);
    } catch (_) {}
  }

  /// Requests OS notification permission when triggered by a user action.
  Future<void> requestPermissionIfNeeded() async {
    await initialize();
    try {
      if (kIsWeb) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
    } catch (_) {}
  }

  NotificationDetails _details({bool priorityAlarm = false}) {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: priorityAlarm ? Importance.max : Importance.high,
      priority: priorityAlarm ? Priority.high : Priority.defaultPriority,
      enableVibration: true,
    );
    return NotificationDetails(android: androidDetails);
  }

  DateTime? _parseReminderDateTime(String dateStr, String timeStr) {
    try {
      final dateParts = dateStr.trim().split('/');
      if (dateParts.length != 3) return null;
      final month = int.parse(dateParts[0]);
      final day = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);

      final timeMatch = RegExp(
        r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$',
        caseSensitive: false,
      ).firstMatch(timeStr.trim());
      if (timeMatch == null) return null;
      var hour = int.parse(timeMatch.group(1)!);
      final minute = int.parse(timeMatch.group(2)!);
      final meridiem = timeMatch.group(3)?.toUpperCase();
      if (meridiem == 'PM' && hour != 12) hour += 12;
      if (meridiem == 'AM' && hour == 12) hour = 0;

      return DateTime(year, month, day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  DateTimeComponents? _repeatComponent(String repeatOption) {
    switch (repeatOption) {
      case 'Daily':
        return DateTimeComponents.time;
      case 'Weekly':
        return DateTimeComponents.dayOfWeekAndTime;
      default:
        return null;
    }
  }

  /// Saves a reminder locally and dispatches/schedules an OS local notification.
  Future<void> scheduleReminder({
    required String title,
    required String courseCode,
    required String date,
    required String time,
    String repeatOption = 'Once',
    bool priorityAlarm = false,
    bool earlyPreAlert = false,
    String notes = '',
  }) async {
    final item = ReminderItem(
      id: LocalStorageService.instance.nextId('rem'),
      title: title,
      courseCode: courseCode,
      date: date,
      time: time,
      repeatOption: repeatOption,
      priorityAlarm: priorityAlarm,
      earlyPreAlert: earlyPreAlert,
      notes: notes.isEmpty ? '$courseCode • $date at $time' : notes,
      category: priorityAlarm
          ? 'Priority Reminder • Just now'
          : 'Reminder • Just now',
    );
    await LocalStorageService.instance.addReminder(item);

    await requestPermissionIfNeeded();
    final notificationId = DateTime.now().millisecondsSinceEpoch % 100000;
    final details = _details(priorityAlarm: priorityAlarm);

    try {
      await _plugin.show(
        id: notificationId,
        title: title,
        body: '$courseCode • Scheduled for $date at $time',
        notificationDetails: details,
        payload: item.id,
      );

      final parsed = _parseReminderDateTime(date, time);
      if (!kIsWeb && parsed != null) {
        final target = earlyPreAlert
            ? parsed.subtract(const Duration(minutes: 15))
            : parsed;
        if (target.isAfter(DateTime.now())) {
          await _plugin.zonedSchedule(
            id: notificationId + 1,
            scheduledDate: tz.TZDateTime.from(target, tz.local),
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: title,
            body: item.notes,
            payload: item.id,
            matchDateTimeComponents: _repeatComponent(repeatOption),
          );
        }
      }
    } catch (_) {}
  }

  /// Cancels all scheduled OS notifications and marks local reminders read.
  Future<void> cancelAll() async {
    await LocalStorageService.instance.markAllRemindersRead();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
