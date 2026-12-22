class ReminderItem {
  final String id;
  final String title;
  final String courseCode;
  final String date;
  final String time;
  final String repeatOption;
  final bool priorityAlarm;
  final bool earlyPreAlert;
  final String notes;
  final String category;
  final bool isRead;

  const ReminderItem({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.date,
    required this.time,
    this.repeatOption = 'Once',
    this.priorityAlarm = true,
    this.earlyPreAlert = false,
    this.notes = '',
    this.category = 'Reminder',
    this.isRead = false,
  });

  ReminderItem copyWith({
    String? id,
    String? title,
    String? courseCode,
    String? date,
    String? time,
    String? repeatOption,
    bool? priorityAlarm,
    bool? earlyPreAlert,
    String? notes,
    String? category,
    bool? isRead,
  }) {
    return ReminderItem(
      id: id ?? this.id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      date: date ?? this.date,
      time: time ?? this.time,
      repeatOption: repeatOption ?? this.repeatOption,
      priorityAlarm: priorityAlarm ?? this.priorityAlarm,
      earlyPreAlert: earlyPreAlert ?? this.earlyPreAlert,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseCode': courseCode,
        'date': date,
        'time': time,
        'repeatOption': repeatOption,
        'priorityAlarm': priorityAlarm,
        'earlyPreAlert': earlyPreAlert,
        'notes': notes,
        'category': category,
        'isRead': isRead,
      };

  factory ReminderItem.fromJson(Map<String, dynamic> json) => ReminderItem(
        id: json['id'] as String,
        title: json['title'] as String,
        courseCode: json['courseCode'] as String,
        date: json['date'] as String,
        time: json['time'] as String,
        repeatOption: (json['repeatOption'] as String?) ?? 'Once',
        priorityAlarm: (json['priorityAlarm'] as bool?) ?? true,
        earlyPreAlert: (json['earlyPreAlert'] as bool?) ?? false,
        notes: (json['notes'] as String?) ?? '',
        category: (json['category'] as String?) ?? 'Reminder',
        isRead: (json['isRead'] as bool?) ?? false,
      );
}
