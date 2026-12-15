class AssignmentModel {
  final int id;
  final String title;
  final String? description;
  final String? shortDescription;
  final int courseId;
  final String? courseTitle;
  final String dueDate;
  final int totalMarks;
  final int passMarks;
  final int submissionsCount;
  final int pendingSubmissionsCount;
  final int gradedSubmissionsCount;
  final int returnedSubmissionsCount;

  AssignmentModel({
    required this.id,
    required this.title,
    this.description,
    this.shortDescription,
    required this.courseId,
    this.courseTitle,
    required this.dueDate,
    required this.totalMarks,
    required this.passMarks,
    required this.submissionsCount,
    this.pendingSubmissionsCount = 0,
    this.gradedSubmissionsCount = 0,
    this.returnedSubmissionsCount = 0,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    return AssignmentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] ?? 'Untitled Assignment',
      description: json['description'],
      shortDescription: json['short_description'],
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      courseTitle: json['course_title'] ?? (json['course'] != null ? json['course']['title'] : null),
      dueDate: json['due_date'] ?? '',
      totalMarks: (json['total_marks'] as num?)?.toInt() ?? 0,
      passMarks: (json['pass_marks'] as num?)?.toInt() ?? 0,
      submissionsCount: (json['submissions_count'] as num?)?.toInt() ?? 0,
      pendingSubmissionsCount: (json['pending_submissions_count'] as num?)?.toInt() ?? (json['pending_count'] as num?)?.toInt() ?? 0,
      gradedSubmissionsCount: (json['graded_submissions_count'] as num?)?.toInt() ?? 0,
      returnedSubmissionsCount: (json['returned_submissions_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class SubmissionModel {
  final int id;
  final int assignmentId;
  final int studentId;
  final String studentName;
  final String? studentEmail;
  final String? studentPhoto;
  final String status;
  final int? grade;
  final String? studentNotes;
  final String? submissionText;
  final String? instructorNotes;
  final String createdAt;
  final String? submittedAt;
  final List<SubmissionFileModel> files;

  SubmissionModel({
    required this.id,
    required this.assignmentId,
    required this.studentId,
    required this.studentName,
    this.studentEmail,
    this.studentPhoto,
    required this.status,
    this.grade,
    this.studentNotes,
    this.submissionText,
    this.instructorNotes,
    required this.createdAt,
    this.submittedAt,
    required this.files,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? json['student'];
    return SubmissionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      assignmentId: (json['assignment_id'] as num?)?.toInt() ?? 0,
      studentId: (json['student_id'] as num?)?.toInt() ?? (user != null ? (user['id'] as num?)?.toInt() ?? 0 : 0),
      studentName: user != null ? user['name'] ?? 'Unknown Student' : 'Unknown Student',
      studentEmail: user != null ? user['email'] : null,
      studentPhoto: user != null ? user['profile_photo'] : null,
      status: json['status'] ?? 'pending',
      grade: (json['grade'] as num?)?.toInt(),
      studentNotes: json['student_notes'],
      submissionText: json['submission_text'],
      instructorNotes: json['instructor_notes'],
      createdAt: json['created_at'] ?? '',
      submittedAt: json['submitted_at'],
      files: (json['files'] as List? ?? []).map((f) {
        if (f is String) {
          return SubmissionFileModel(originalFilename: f.split('/').last, fileUrl: f);
        }
        return SubmissionFileModel.fromJson(f);
      }).toList(),
    );
  }
}

class SubmissionFileModel {
  final String originalFilename;
  final String? fileSize;
  final String fileUrl;

  SubmissionFileModel({
    required this.originalFilename,
    this.fileSize,
    required this.fileUrl,
  });

  factory SubmissionFileModel.fromJson(Map<String, dynamic> json) {
    return SubmissionFileModel(
      originalFilename: json['original_filename'] ?? 'File',
      fileSize: json['file_size']?.toString(),
      fileUrl: json['file_url'] ?? '',
    );
  }
}
