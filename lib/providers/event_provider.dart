import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/goep_api_service.dart';

class EventProvider with ChangeNotifier {
  static const _cacheKey = 'cached_meetings';
  final EventService _eventService = EventService();

  List<EventModel> _events = [];
  EventModel? _currentEvent;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isFromCache = false;
  String? _error;

  List<EventModel> get events => _events;
  EventModel? get currentEvent => _currentEvent;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isFromCache => _isFromCache;
  String? get error => _error;

  Future<void> fetchEvents({bool refresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _eventService.getEvents();
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      final items = apiItems(decodeApiObject(response));
      _events = items.map(EventModel.fromJson).toList();
      _isFromCache = false;
      await _saveCache(items);
    } on Object catch (error, stackTrace) {
      _error = error.toString().replaceFirst('Bad state: ', '');
      debugPrint('Could not load meetings: $error\n$stackTrace');
      await _loadCache();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(items));
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached == null || cached.isEmpty) return;
    final decoded = jsonDecode(cached);
    if (decoded is! List) return;
    _events = decoded
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();
    _isFromCache = true;
  }

  Future<void> fetchEventDetails(int id) async {
    _isLoadingDetail = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _eventService.getEventDetails(id.toString());
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      final payload = apiPayload(decodeApiObject(response));
      final meeting = payload['meeting'] ?? payload;
      if (meeting is! Map<String, dynamic>) {
        throw const FormatException('Meeting response was invalid.');
      }
      _currentEvent = EventModel.fromJson(meeting);
    } on Object catch (error, stackTrace) {
      _error = error.toString().replaceFirst('Bad state: ', '');
      debugPrint('Could not load meeting details: $error\n$stackTrace');
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }
}
