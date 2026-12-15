import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage <= _lastPage;
  String? get error => _error;

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _notifications = [];
      _lastPage = 1;
    }
    if (_isLoading || _isLoadingMore) return;

    _currentPage == 1 ? _isLoading = true : _isLoadingMore = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getNotifications(page: _currentPage);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final paginated = data['data'];
        final List items = paginated['data'] ?? [];
        _notifications.addAll(items.map((n) => NotificationModel.fromJson(n)));
        _currentPage = (paginated['current_page'] ?? 1) + 1;
        _lastPage = paginated['last_page'] ?? 1;
        _unreadCount = _notifications.where((n) => !n.isRead).length;
      } else {
        _error = data['message'] ?? 'Failed to load notifications';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _service.markAsRead(id);
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        final n = _notifications[idx];
        _notifications[idx] = NotificationModel(
          id: n.id,
          type: n.type,
          readAt: DateTime.now().toIso8601String(),
          createdAt: n.createdAt,
          title: n.title,
          message: n.message,
          data: n.data,
        );
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await _service.markAllRead();
      _notifications = _notifications.map((n) {
        if (!n.isRead) {
          return NotificationModel(
            id: n.id,
            type: n.type,
            readAt: DateTime.now().toIso8601String(),
            createdAt: n.createdAt,
            title: n.title,
            message: n.message,
            data: n.data,
          );
        }
        return n;
      }).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _service.deleteNotification(id);
      _notifications.removeWhere((n) => n.id == id);
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();
    } catch (_) {}
  }
}
