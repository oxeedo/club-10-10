import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_model.dart';
import '../services/goep_api_service.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  static const _cacheKey = 'cached_inbox';
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  bool _isFromCache = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => false;
  bool get hasMore => false;
  bool get isFromCache => _isFromCache;
  String? get error => _error;

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getNotifications();
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }

      final data = apiPayload(decodeApiObject(response));
      final items = apiItems({
        'data': data['items'] ?? data['messages'] ?? data,
      });
      _notifications = items.map(NotificationModel.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _unreadCount = _notifications.where((item) => !item.isRead).length;
      _isFromCache = false;
      await _saveCache();
    } on Object catch (error, stackTrace) {
      _error = error.toString().replaceFirst('Bad state: ', '');
      debugPrint('Could not load inbox: $error\n$stackTrace');
      await _loadCache();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode(_notifications.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached == null || cached.isEmpty) return;
    final decoded = jsonDecode(cached);
    if (decoded is! List) return;
    final items = decoded.whereType<Map<String, dynamic>>();
    _notifications = items.map(NotificationModel.fromJson).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _unreadCount = _notifications.where((item) => !item.isRead).length;
    _isFromCache = true;
  }

  Future<NotificationModel> fetchMessage(String id) async {
    final response = await _service.getMessage(id);
    if (response.statusCode != 200) {
      throw StateError(apiErrorMessage(response));
    }
    final data = apiPayload(decodeApiObject(response));
    final message = data['message'] is Map<String, dynamic>
        ? data['message'] as Map<String, dynamic>
        : data;
    return NotificationModel.fromJson(message);
  }

  Future<void> markAsRead(String id) async {
    final response = await _service.markAsRead(id);
    if (response.statusCode != 200) {
      throw StateError(apiErrorMessage(response));
    }

    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead) return;

    final item = _notifications[index];
    _notifications[index] = NotificationModel(
      id: item.id,
      type: item.type,
      readAt: DateTime.now().toIso8601String(),
      createdAt: item.createdAt,
      title: item.title,
      message: item.message,
      data: item.data,
    );
    _unreadCount = _notifications
        .where((notification) => !notification.isRead)
        .length;
    await _saveCache();
    notifyListeners();
  }
}
