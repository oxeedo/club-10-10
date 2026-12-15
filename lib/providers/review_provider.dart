import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../models/review_model.dart';

class ReviewProvider with ChangeNotifier {
  final ReviewService _reviewService = ReviewService();

  List<ReviewModel> _reviews = [];
  ReviewStats? _stats;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  List<ReviewModel> get reviews => _reviews;
  ReviewStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;

  Future<void> fetchReviews({int page = 1, String rating = 'all', String? courseId, bool isLoadMore = false}) async {
    if (!isLoadMore) {
      _isLoading = true;
      _error = null;
      if (page == 1) _reviews = [];
    }
    
    try {
      final response = await _reviewService.getReviews(page: page, rating: rating, courseId: courseId);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final reviewsData = data['data']['reviews'];
        final List list = reviewsData['data'] ?? [];
        final newReviews = list.map((r) => ReviewModel.fromJson(r)).toList();
        if (isLoadMore) {
          _reviews.addAll(newReviews);
        } else {
          _reviews = newReviews;
        }
        
        _stats = ReviewStats.fromJson(data['data']['stats'] ?? {});
        _currentPage = reviewsData['current_page'] ?? 1;
        _lastPage = reviewsData['last_page'] ?? 1;
      } else {
        _error = data['message'] ?? 'Failed to load reviews';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> postReply(int reviewId, String reply) async {
    try {
      final response = await _reviewService.postReply(reviewId, reply);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return true;
      }
      _error = data['message'] ?? 'Failed to post reply';
      return false;
    } catch (e) {
      _error = 'An error occurred: $e';
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updateReply(int reviewId, int replyId, String reply) async {
    try {
      final response = await _reviewService.updateReply(reviewId, replyId, reply);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return true;
      }
      _error = data['message'] ?? 'Failed to update reply';
      return false;
    } catch (e) {
      _error = 'An error occurred: $e';
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> deleteReply(int reviewId, int replyId) async {
    try {
      final response = await _reviewService.deleteReply(reviewId, replyId);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return true;
      }
      _error = data['message'] ?? 'Failed to delete reply';
      return false;
    } catch (e) {
      _error = 'An error occurred: $e';
      return false;
    } finally {
      notifyListeners();
    }
  }
}
