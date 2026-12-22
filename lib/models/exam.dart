class Exam {
  final String id;
  final String courseCode;
  final String examType;
  final String title;
  final String date;
  final String startTime;
  final int durationMinutes;
  final String location;
  final double preparationProgress;
  final String notes;

  const Exam({
    required this.id,
    required this.courseCode,
    required this.examType,
    required this.title,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.location,
    this.preparationProgress = 0.0,
    this.notes = '',
  });

  Exam copyWith({
    String? id,
    String? courseCode,
    String? examType,
    String? title,
    String? date,
    String? startTime,
    int? durationMinutes,
    String? location,
    double? preparationProgress,
    String? notes,
  }) {
    return Exam(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      examType: examType ?? this.examType,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      location: location ?? this.location,
      preparationProgress: preparationProgress ?? this.preparationProgress,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseCode': courseCode,
        'examType': examType,
        'title': title,
        'date': date,
        'startTime': startTime,
        'durationMinutes': durationMinutes,
        'location': location,
        'preparationProgress': preparationProgress,
        'notes': notes,
      };

  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        id: json['id'] as String,
        courseCode: json['courseCode'] as String,
        examType: json['examType'] as String,
        title: json['title'] as String,
        date: json['date'] as String,
        startTime: json['startTime'] as String,
        durationMinutes: json['durationMinutes'] as int,
        location: json['location'] as String,
        preparationProgress:
            (json['preparationProgress'] as num?)?.toDouble() ?? 0.0,
        notes: (json['notes'] as String?) ?? '',
      );
}
