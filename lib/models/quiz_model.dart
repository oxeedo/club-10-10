import '../config/config.dart';

class QuizModel {
  final int id;
  final String title;
  final String? shortDescription;
  final String? courseTitle;
  final int? attemptsCount;
  final int? passedAttemptsCount;
  final double? passRate;
  final int? passingScore;
  final int? timeLimit;
  final Map<String, dynamic>? topic;

  QuizModel({
    required this.id,
    required this.title,
    this.shortDescription,
    this.courseTitle,
    this.attemptsCount,
    this.passedAttemptsCount,
    this.passRate,
    this.passingScore,
    this.timeLimit,
    this.topic,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'],
      title: json['title'] ?? '',
      shortDescription: json['short_description'],
      courseTitle: json['course_title'],
      attemptsCount: json['attempts_count'],
      passedAttemptsCount: json['passed_attempts_count'],
      passRate: json['pass_rate'] != null ? double.tryParse(json['pass_rate'].toString()) : null,
      passingScore: json['passing_score'],
      timeLimit: json['time_limit'],
      topic: json['topic'],
    );
  }
}

class QuizAttemptModel {
  final int id;
  final int quizId;
  final double score;
  final bool passed;
  final String? timeTakenFormatted;
  final String? completedAtFormatted;
  final QuizStudentModel? user;

  QuizAttemptModel({
    required this.id,
    required this.quizId,
    required this.score,
    required this.passed,
    this.timeTakenFormatted,
    this.completedAtFormatted,
    this.user,
  });

  factory QuizAttemptModel.fromJson(Map<String, dynamic> json) {
    return QuizAttemptModel(
      id: json['id'],
      quizId: json['quiz_id'],
      score: double.tryParse(json['score'].toString()) ?? 0,
      passed: json['passed'] == true,
      timeTakenFormatted: json['time_taken_formatted'],
      completedAtFormatted: json['completed_at_formatted'],
      user: json['user'] != null ? QuizStudentModel.fromJson(json['user']) : null,
    );
  }
}

class QuizStudentModel {
  final int id;
  final String name;
  final String? profilePhoto;

  QuizStudentModel({
    required this.id,
    required this.name,
    this.profilePhoto,
  });

  factory QuizStudentModel.fromJson(Map<String, dynamic> json) {
    return QuizStudentModel(
      id: json['id'],
      name: json['name'] ?? '',
      profilePhoto: json['profile_photo'],
    );
  }

  String get profilePhotoUrl => AppConfig.getImageUrl(profilePhoto);
}
