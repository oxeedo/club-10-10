class StudentModel {
  final int id;
  final String name;
  final String email;
  final String? profilePhoto;
  final String? avatar; // Aliasing for convenience in some screens
  final String? enrolledAt;
  final int coursesCount;
  final double progress;

  StudentModel({
    required this.id,
    required this.name,
    required this.email,
    this.profilePhoto,
    this.avatar,
    this.enrolledAt,
    required this.coursesCount,
    required this.progress,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Unknown Student',
      email: json['email']?.toString() ?? '',
      profilePhoto: json['profile_photo']?.toString() ?? json['avatar']?.toString(),
      avatar: json['avatar']?.toString() ?? json['profile_photo']?.toString(),
      enrolledAt: json['enrolled_at']?.toString(),
      coursesCount: int.tryParse(json['courses_count']?.toString() ?? '') ?? 0,
      progress: double.tryParse(json['progress']?.toString() ?? '') ?? 0.0,
    );
  }
}

class StudentStatsModel {
  final int totalCourses;
  final int completedCourses;
  final double avgProgress;
  final double avgScore;

  StudentStatsModel({
    this.totalCourses = 0,
    this.completedCourses = 0,
    this.avgProgress = 0.0,
    this.avgScore = 0.0,
  });

  factory StudentStatsModel.fromJson(Map<String, dynamic> json) {
    return StudentStatsModel(
      totalCourses: (json['total_courses'] as num?)?.toInt() ?? 0,
      completedCourses: (json['completed_courses'] as num?)?.toInt() ?? 0,
      avgProgress: (json['avg_progress'] as num?)?.toDouble() ?? 0.0,
      avgScore: (json['avg_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class EnrollmentModel {
  final int courseId;
  final String title;
  final String? thumbnail;
  final String? enrollmentDate;
  final double progress;
  final int completedLessons;
  final int lessonsCount;

  EnrollmentModel({
    required this.courseId,
    required this.title,
    this.thumbnail,
    this.enrollmentDate,
    required this.progress,
    required this.completedLessons,
    required this.lessonsCount,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      courseId: (json['id'] as num?)?.toInt() ?? (json['course_id'] as num?)?.toInt() ?? 0,
      title: json['title'] ?? 'Untitled Course',
      thumbnail: json['thumbnail'] ?? json['featured_image'],
      enrollmentDate: json['enrollment_date'],
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      completedLessons: (json['completed_lessons'] as num?)?.toInt() ?? 0,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentDetails {
  final StudentModel student;
  final StudentStatsModel stats;
  final List<EnrollmentModel> enrolledCourses;

  StudentDetails({
    required this.student,
    required this.stats,
    required this.enrolledCourses,
  });

  factory StudentDetails.fromJson(Map<String, dynamic> json) {
    return StudentDetails(
      student: StudentModel.fromJson(json['student'] ?? {}),
      stats: StudentStatsModel.fromJson(json['stats'] ?? {}),
      enrolledCourses: (json['enrolled_courses'] as List? ?? []).map((e) => EnrollmentModel.fromJson(e)).toList(),
    );
  }
}
