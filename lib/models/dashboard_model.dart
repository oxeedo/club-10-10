import 'course_model.dart';

class DashboardData {
  final DashboardStats stats;
  final List<DashboardActivity> recentActivities;
  final List<CourseModel> popularCourses;
  final List<EnrollmentTrend> enrollmentTrends;

  DashboardData({
    required this.stats,
    required this.recentActivities,
    required this.popularCourses,
    required this.enrollmentTrends,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      stats: DashboardStats.fromJson(json['stats'] ?? {}),
      recentActivities: (json['activities'] as List? ?? json['recent_activities'] as List? ?? [])
          .map((a) => DashboardActivity.fromJson(a))
          .toList(),
      popularCourses: (json['recent_courses'] as List? ?? json['popular_courses'] as List? ?? [])
          .map((c) => CourseModel.fromJson(c))
          .toList(),
      enrollmentTrends: (json['enrollment_trends'] as List? ?? [])
          .map((t) => EnrollmentTrend.fromJson(t))
          .toList(),
    );
  }
}

class DashboardStats {
  final int totalCourses;
  final int totalStudents;
  final double averageRating;
  final double totalEarnings;
  final double availableBalance;
  final int totalEnrollments;

  DashboardStats({
    required this.totalCourses,
    required this.totalStudents,
    required this.averageRating,
    required this.totalEarnings,
    required this.availableBalance,
    required this.totalEnrollments,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalCourses: int.tryParse(json['total_courses']?.toString() ?? '') ?? 0,
      totalStudents: int.tryParse(json['total_students']?.toString() ?? '') ?? 0,
      averageRating: double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      totalEarnings: double.tryParse(json['total_earnings']?.toString() ?? '') ?? 0.0,
      availableBalance: double.tryParse(json['available_balance']?.toString() ?? '') ?? 0.0,
      totalEnrollments: int.tryParse(json['total_enrollments']?.toString() ?? '') ?? 0,
    );
  }
}

class DashboardActivity {
  final String title;
  final String description;
  final String type;
  final String createdAt;

  DashboardActivity({
    required this.title,
    required this.description,
    required this.type,
    required this.createdAt,
  });

  factory DashboardActivity.fromJson(Map<String, dynamic> json) {
    return DashboardActivity(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class EnrollmentTrend {
  final String label;
  final int count;
  final bool isToday;

  EnrollmentTrend({
    required this.label,
    required this.count,
    required this.isToday,
  });

  factory EnrollmentTrend.fromJson(Map<String, dynamic> json) {
    return EnrollmentTrend(
      label: json['label']?.toString() ?? '',
      count: int.tryParse(json['count']?.toString() ?? '') ?? 0,
      isToday: json['is_today'] == 1 || json['is_today'] == true,
    );
  }
}
