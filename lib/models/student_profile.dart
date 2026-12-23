class StudentProfile {
  final String name;
  final String email;
  final String institution;
  final String major;
  final String academicYear;
  final String studentId;
  final int dailyStudyGoalHours;
  final String? avatarPath;
  final String? avatarBase64;
  final String? avatarUrl;

  const StudentProfile({
    this.name = 'Student',
    this.email = '',
    this.institution = 'University Student',
    this.major = 'Computer Science',
    this.academicYear = 'Year 1',
    this.studentId = 'Not Set',
    this.dailyStudyGoalHours = 4,
    this.avatarPath,
    this.avatarBase64,
    this.avatarUrl,
  });

  StudentProfile copyWith({
    String? name,
    String? email,
    String? institution,
    String? major,
    String? academicYear,
    String? studentId,
    int? dailyStudyGoalHours,
    String? avatarPath,
    String? avatarBase64,
    String? avatarUrl,
    bool clearAvatar = false,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      institution: institution ?? this.institution,
      major: major ?? this.major,
      academicYear: academicYear ?? this.academicYear,
      studentId: studentId ?? this.studentId,
      dailyStudyGoalHours: dailyStudyGoalHours ?? this.dailyStudyGoalHours,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      avatarBase64: clearAvatar ? null : (avatarBase64 ?? this.avatarBase64),
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'institution': institution,
        'major': major,
        'academicYear': academicYear,
        'studentId': studentId,
        'dailyStudyGoalHours': dailyStudyGoalHours,
        'avatarPath': avatarPath,
        'avatarBase64': avatarBase64,
        'avatarUrl': avatarUrl,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        name: (json['name'] as String?) ?? 'Student',
        email: (json['email'] as String?) ?? '',
        institution:
            (json['institution'] as String?) ?? 'University Student',
        major: (json['major'] as String?) ?? 'Computer Science',
        academicYear: (json['academicYear'] as String?) ?? 'Year 1',
        studentId: (json['studentId'] as String?) ?? 'Not Set',
        dailyStudyGoalHours: (json['dailyStudyGoalHours'] as int?) ?? 4,
        avatarPath: json['avatarPath'] as String?,
        avatarBase64: json['avatarBase64'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
      );
}
