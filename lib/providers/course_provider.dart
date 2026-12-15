import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/course_service.dart';
import '../models/course_model.dart';

class CourseProvider with ChangeNotifier {
  final CourseService _courseService = CourseService();

  List<CourseModel> _courses = [];
  CourseModel? _courseDetails;
  bool _isLoading = false;
  bool _isLoadingDetails = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  List<CourseModel> get courses => _courses;
  CourseModel? get courseDetails => _courseDetails;
  bool get isLoading => _isLoading;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get error => _error;
  bool get hasMore => _hasMore;

  Future<void> fetchCourses({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _courses = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _courseService.getCourses(page: _currentPage);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final List newCoursesData = data['data']['data'] ?? [];
        _courses.addAll(newCoursesData.map((c) => CourseModel.fromJson(c)));
        _currentPage++;
        _hasMore = data['data']['next_page_url'] != null;
      } else {
        _error = data['message'] ?? 'Failed to load courses';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCourseDetails(int id) async {
    _isLoadingDetails = true;
    _courseDetails = null;
    _error = null;
    notifyListeners();

    try {
      final response = await _courseService.getCourseDetails(id);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        _courseDetails = CourseModel.fromJson(data['data']);
      } else {
        _error = data['message'] ?? 'Failed to load course details';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
}
