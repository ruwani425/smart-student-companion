class StudySession {
  final String id;
  final String courseCode;
  final String topic;
  final String date;
  final String startTime;
  final int targetMinutes;
  final bool isCompleted;
  final String notes;

  const StudySession({
    required this.id,
    required this.courseCode,
    required this.topic,
    required this.date,
    required this.startTime,
    required this.targetMinutes,
    this.isCompleted = false,
    this.notes = '',
  });

  StudySession copyWith({
    String? id,
    String? courseCode,
    String? topic,
    String? date,
    String? startTime,
    int? targetMinutes,
    bool? isCompleted,
    String? notes,
  }) {
    return StudySession(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      topic: topic ?? this.topic,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseCode': courseCode,
        'topic': topic,
        'date': date,
        'startTime': startTime,
        'targetMinutes': targetMinutes,
        'isCompleted': isCompleted,
        'notes': notes,
      };

  factory StudySession.fromJson(Map<String, dynamic> json) => StudySession(
        id: json['id'] as String,
        courseCode: json['courseCode'] as String,
        topic: json['topic'] as String,
        date: json['date'] as String,
        startTime: json['startTime'] as String,
        targetMinutes: json['targetMinutes'] as int,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
        notes: (json['notes'] as String?) ?? '',
      );
}
