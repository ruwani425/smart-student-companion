import '../models/reminder_item.dart';
import 'local_storage_service.dart';

/// Coordinates local reminder and lecture alert records in offline storage.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool lectureAlertsEnabled = true;
  bool deadlineRemindersEnabled = true;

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
  }

  Future<void> cancelAll() async {
    await LocalStorageService.instance.markAllRemindersRead();
  }
}
