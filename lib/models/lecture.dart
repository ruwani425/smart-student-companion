class Lecture {
  final String id;
  final String code;
  final String title;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String location;
  final String lecturer;
  final String description;

  const Lecture({
    required this.id,
    required this.code,
    required this.title,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.lecturer,
    this.description = '',
  });

  String get timeRange => '$startTime – $endTime';

  Lecture copyWith({
    String? id,
    String? code,
    String? title,
    String? dayOfWeek,
    String? startTime,
    String? endTime,
    String? location,
    String? lecturer,
    String? description,
  }) {
    return Lecture(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      lecturer: lecturer ?? this.lecturer,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'location': location,
        'lecturer': lecturer,
        'description': description,
      };

  factory Lecture.fromJson(Map<String, dynamic> json) => Lecture(
        id: json['id'] as String,
        code: json['code'] as String,
        title: json['title'] as String,
        dayOfWeek: json['dayOfWeek'] as String,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        location: json['location'] as String,
        lecturer: json['lecturer'] as String,
        description: (json['description'] as String?) ?? '',
      );
}
