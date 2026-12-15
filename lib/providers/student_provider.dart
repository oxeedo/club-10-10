import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:edmys/services/student_service.dart';
import '../models/student_model.dart';
import '../models/course_model.dart';

class StudentProvider extends ChangeNotifier {
  final StudentService _studentService = StudentService();

  List<StudentModel> _students = [];
  Map<String, dynamic> _pagination = {};
  List<CourseModel> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<StudentModel> get students => _students;
  Map<String, dynamic> get pagination => _pagination;
  List<CourseModel> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filters
  String _selectedCourseId = 'all';
  String _selectedSort = 'newest';
  String _searchQuery = '';

  String get selectedCourseId => _selectedCourseId;
  String get selectedSort => _selectedSort;
  String get searchQuery => _searchQuery;

  void setFilters({String? courseId, String? sort, String? search}) {
    if (courseId != null) _selectedCourseId = courseId;
    if (sort != null) _selectedSort = sort;
    if (search != null) _searchQuery = search;
    fetchStudents(page: 1);
  }

  Future<void> fetchStudents({int page = 1}) async {
    _isLoading = true;
    _error = null;
    if (page == 1) _students = [];
    notifyListeners();

    try {
      final response = await _studentService.getStudents(
        page: page,
        courseId: _selectedCourseId,
        search: _searchQuery,
        sort: _selectedSort,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final List studentsData = data['students'] ?? [];
        if (page == 1) {
          _students = studentsData.map((s) => StudentModel.fromJson(s)).toList();
        } else {
          _students.addAll(studentsData.map((s) => StudentModel.fromJson(s)));
        }
        _pagination = data['pagination'] ?? {};
        final List coursesData = data['courses'] ?? [];
        _courses = coursesData.map((c) => CourseModel.fromJson(c)).toList();
      } else {
        _error = data['message'] ?? 'Failed to load students (${response.statusCode})';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Student Details
  StudentModel? _selectedStudent;
  StudentStatsModel? _studentStats;
  List<EnrollmentModel> _enrolledCourses = [];
  bool _isLoadingDetails = false;

  StudentModel? get selectedStudent => _selectedStudent;
  StudentStatsModel? get studentStats => _studentStats;
  List<EnrollmentModel> get enrolledCourses => _enrolledCourses;
  bool get isLoadingDetails => _isLoadingDetails;

  Future<void> fetchStudentDetails(int id) async {
    _isLoadingDetails = true;
    _selectedStudent = null;
    _studentStats = null;
    _enrolledCourses = [];
    _error = null;
    notifyListeners();

    try {
      final response = await _studentService.getStudentDetails(id);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        _selectedStudent = StudentModel.fromJson(data['student']);
        _studentStats = StudentStatsModel.fromJson(data['stats'] ?? {});
        final List enrolledCoursesData = data['enrolled_courses'] ?? [];
        _enrolledCourses = enrolledCoursesData.map((c) => EnrollmentModel.fromJson(c)).toList();
      } else {
        _error = data['message'] ?? 'Failed to load student details (${response.statusCode})';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
}
