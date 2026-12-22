class Note {
  final String id;
  final String courseCode;
  final String title;
  final String content;
  final String updatedAt;
  final bool isPinned;

  const Note({
    required this.id,
    required this.courseCode,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.isPinned = false,
  });

  Note copyWith({
    String? id,
    String? courseCode,
    String? title,
    String? content,
    String? updatedAt,
    bool? isPinned,
  }) {
    return Note(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      title: title ?? this.title,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseCode': courseCode,
        'title': title,
        'content': content,
        'updatedAt': updatedAt,
        'isPinned': isPinned,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        courseCode: json['courseCode'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        updatedAt: json['updatedAt'] as String,
        isPinned: (json['isPinned'] as bool?) ?? false,
      );
}
