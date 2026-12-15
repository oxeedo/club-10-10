import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/assignment_service.dart';
import '../models/assignment_model.dart';
import '../models/course_model.dart';

class AssignmentProvider with ChangeNotifier {
  final AssignmentService _service = AssignmentService();

  List<AssignmentModel> _assignments = [];
  List<CourseModel> _courses = [];
  Map<String, dynamic> _summary = {};
  AssignmentModel? _currentAssignment;
  List<SubmissionModel> _submissions = [];
  SubmissionModel? _currentSubmission;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  String? _error;

  List<AssignmentModel> get assignments => _assignments;
  List<CourseModel> get courses => _courses;
  Map<String, dynamic> get summary => _summary;
  AssignmentModel? get currentAssignment => _currentAssignment;
  List<SubmissionModel> get submissions => _submissions;
  SubmissionModel? get currentSubmission => _currentSubmission;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;

  Future<void> fetchAssignments({int? courseId, bool refresh = false}) async {
    _isLoading = true;
    if (refresh) {
      _assignments = [];
      notifyListeners();
    }

    try {
      final res = await _service.getAssignments(courseId: courseId);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List assignmentsData = data['assignments']['data'] ?? [];
        _assignments = assignmentsData.map((a) => AssignmentModel.fromJson(a)).toList();
        _summary = Map<String, dynamic>.from(data['summary'] ?? {});
        final List coursesData = data['courses'] ?? [];
        _courses = coursesData.map((c) => CourseModel.fromJson(c)).toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAssignmentDetail(int id, {String? status}) async {
    _isLoadingDetail = true;
    _submissions = [];
    notifyListeners();

    try {
      final res = await _service.getAssignment(id, status: status);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _currentAssignment = AssignmentModel.fromJson(data['assignment']);
        final List submissionsData = data['submissions']['data'] ?? [];
        _submissions = submissionsData.map((s) => SubmissionModel.fromJson(s)).toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> fetchSubmissionDetail(int id) async {
    _isLoadingDetail = true;
    _currentSubmission = null;
    notifyListeners();

    try {
      final res = await _service.getSubmission(id);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _currentSubmission = SubmissionModel.fromJson(data['submission']);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<bool> gradeSubmission(int id, {
    required String status,
    int? grade,
    String? instructorNotes,
  }) async {
    try {
      final res = await _service.gradeSubmission(
        id,
        status: status,
        grade: grade,
        instructorNotes: instructorNotes,
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _currentSubmission = SubmissionModel.fromJson(data['submission']);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }
}
