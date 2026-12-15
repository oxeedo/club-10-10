import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/event_service.dart';
import '../models/event_model.dart';

class EventProvider with ChangeNotifier {
  final EventService _eventService = EventService();

  List<EventModel> _events = [];
  bool _isLoading = false;
  EventModel? _currentEvent;
  bool _isLoadingDetail = false;
  String? _error;

  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;
  EventModel? get currentEvent => _currentEvent;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;

  Future<void> fetchEvents({bool refresh = false}) async {
    if (refresh) {
      _events = [];
    }
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _eventService.getEvents();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data']['data'] ?? [];
          _events = list.map((e) => EventModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching events: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEventDetails(int id, {String? status, String? search}) async {
    _isLoadingDetail = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _eventService.getEventDetails(id, status: status, search: search);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _currentEvent = EventModel.fromJson(data['data']);
        }
      } else {
        _error = 'Failed to load details';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching event details: $e');
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<bool> updateBookingStatus(int bookingId, String status) async {
    try {
      final response = await _eventService.updateBookingStatus(bookingId, status);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          if (_currentEvent != null && _currentEvent!.bookings.isNotEmpty) {
            final index = _currentEvent!.bookings.indexWhere((b) => b.id == bookingId);
            if (index != -1) {
              final updatedBookings = List<EventBookingModel>.from(_currentEvent!.bookings);
              final b = updatedBookings[index];
              updatedBookings[index] = EventBookingModel(
                id: b.id,
                reference: b.reference,
                attendee: b.attendee,
                attendeeEmail: b.attendeeEmail,
                seats: b.seats,
                status: status,
                createdAt: b.createdAt,
                event: b.event,
              );
              
              _currentEvent = EventModel(
                id: _currentEvent!.id,
                title: _currentEvent!.title,
                description: _currentEvent!.description,
                startDate: _currentEvent!.startDate,
                startTime: _currentEvent!.startTime,
                endDate: _currentEvent!.endDate,
                endTime: _currentEvent!.endTime,
                location: _currentEvent!.location,
                bookingsCount: _currentEvent!.bookingsCount,
                bookings: updatedBookings,
              );
              notifyListeners();
            }
          }
          return true;
        }
      }
    } catch (e) {
      debugPrint('Error updating booking status: $e');
    }
    return false;
  }

  Future<bool> sendEmail({
    required int eventId,
    required String subject,
    required String message,
    String? status,
  }) async {
    try {
      final response = await _eventService.sendEmail(
        eventId: eventId,
        subject: subject,
        message: message,
        status: status,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
    } catch (e) {
      debugPrint('Error sending email: $e');
    }
    return false;
  }

  Future<String?> exportBookings(int eventId) async {
    try {
      final response = await _eventService.exportBookings(eventId);
      if (response.statusCode == 200) {
        return response.body; // Return CSV content
      }
    } catch (e) {
      debugPrint('Error exporting bookings: $e');
    }
    return null;
  }

  Future<EventBookingModel?> verifyTicket(String reference) async {
    try {
      final response = await _eventService.verifyTicket(reference);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return EventBookingModel.fromJson(data['data']);
      } else {
        throw data['message'] ?? 'Verification failed';
      }
    } catch (e) {
      debugPrint('Error verifying ticket: $e');
      rethrow;
    }
  }
}