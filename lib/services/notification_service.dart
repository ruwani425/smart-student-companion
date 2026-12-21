/// Coordinates local reminder and lecture alert scheduling.
/// Currently operates as a lightweight offline stub; can be connected to
/// `flutter_local_notifications` for native Android alarm delivery.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool lectureAlertsEnabled = true;
  bool deadlineRemindersEnabled = true;

  Future<void> scheduleReminder({
    required String title,
    required String date,
    required String time,
    bool priorityAlarm = false,
  }) async {
    // Platform notification plugin hook (flutter_local_notifications).
  }

  Future<void> cancelAll() async {
    // Cancel all scheduled local notifications.
  }
}
