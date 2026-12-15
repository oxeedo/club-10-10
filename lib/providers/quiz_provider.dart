import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/quiz_service.dart';
import '../models/quiz_model.dart';
import '../models/course_model.dart';

class QuizProvider with ChangeNotifier {
  final QuizService _service = QuizService();

  List<QuizModel> _quizzes = [];
  List<CourseModel> _courses = [];
  Map<String, dynamic> _summary = {};
  QuizModel? _currentQuiz;
  List<QuizAttemptModel> _attempts = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  String? _error;

  List<QuizModel> get quizzes => _quizzes;
  List<CourseModel> get courses => _courses;
  Map<String, dynamic> get summary => _summary;
  QuizModel? get currentQuiz => _currentQuiz;
  List<QuizAttemptModel> get attempts => _attempts;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;

  Future<void> fetchQuizzes({int? courseId, bool refresh = false}) async {
    _isLoading = true;
    _error = null;
    if (refresh) {
      _quizzes = [];
      notifyListeners();
    }

    try {
      final res = await _service.getQuizzes(courseId: courseId);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List<dynamic> quizList = data['quizzes']['data'] ?? [];
        _quizzes = quizList.map((q) => QuizModel.fromJson(q)).toList();
        
        _summary = Map<String, dynamic>.from(data['summary'] ?? {});
        
        final List<dynamic> courseList = data['courses'] ?? [];
        _courses = courseList.map((c) => CourseModel.fromJson(c)).toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchQuizDetail(int id, {String? status}) async {
    _isLoadingDetail = true;
    _error = null;
    _attempts = [];
    notifyListeners();

    try {
      final res = await _service.getQuiz(id, status: status);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _currentQuiz = QuizModel.fromJson(data['quiz']);
        
        final List<dynamic> attemptList = data['attempts']['data'] ?? [];
        _attempts = attemptList.map((a) => QuizAttemptModel.fromJson(a)).toList();
        
        _stats = Map<String, dynamic>.from(data['stats'] ?? {});
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }
}
