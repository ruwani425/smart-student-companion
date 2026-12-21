class Assignment {
  final String id;
  final String title;
  final String courseCode;
  final String dueDate;
  final String priority;
  final String status;
  final String notes;
  final bool isCompleted;

  const Assignment({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.dueDate,
    required this.priority,
    required this.status,
    this.notes = '',
    this.isCompleted = false,
  });

  Assignment copyWith({
    String? id,
    String? title,
    String? courseCode,
    String? dueDate,
    String? priority,
    String? status,
    String? notes,
    bool? isCompleted,
  }) {
    return Assignment(
      id: id ?? this.id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseCode': courseCode,
        'dueDate': dueDate,
        'priority': priority,
        'status': status,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        id: json['id'] as String,
        title: json['title'] as String,
        courseCode: json['courseCode'] as String,
        dueDate: json['dueDate'] as String,
        priority: json['priority'] as String,
        status: json['status'] as String,
        notes: (json['notes'] as String?) ?? '',
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}
