import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<dynamic> _conversations = [];
  List<dynamic> _requests = [];
  List<dynamic> _messages = [];
  dynamic _activeConversation;
  bool _isLoading = false;
  bool _isLoadingMessages = false;
  String? _error;
  int _unreadCount = 0;
  int _requestCount = 0;

  List<dynamic> get conversations => _conversations;
  List<dynamic> get requests => _requests;
  List<dynamic> get messages => _messages;
  dynamic get activeConversation => _activeConversation;
  bool get isLoading => _isLoading;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get error => _error;
  int get unreadCount => _unreadCount;
  int get requestCount => _requestCount;

  Future<void> fetchConversations({bool refresh = false}) async {
    _isLoading = true;
    if (refresh) notifyListeners();

    try {
      final res = await _chatService.getConversations();
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        _conversations = response['data'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRequests() async {
    try {
      final res = await _chatService.getRequests();
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        _requests = response['data'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchMessages(int conversationId) async {
    _isLoadingMessages = true;
    _messages = [];
    _activeConversation = null;
    notifyListeners();

    try {
      final res = await _chatService.getMessages(conversationId);
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        _messages = response['messages'];
        _activeConversation = response['conversation'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(int conversationId, String text, {List<String>? filePaths}) async {
    try {
      final res = await _chatService.sendMessage(conversationId, text, filePaths: filePaths);
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        _messages.add(response['message']);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> pollNewMessages(int conversationId) async {
    if (_messages.isEmpty) return;
    
    final lastId = _messages.last['id'];
    try {
      final res = await _chatService.pollMessages(conversationId, lastId);
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        final List newMsgs = response['messages'];
        if (newMsgs.isNotEmpty) {
          _messages.addAll(newMsgs);
          notifyListeners();
        }
      }
    } catch (e) {
      // Silently fail for polling
    }
  }

  Future<void> updateUnreadCount() async {
    try {
      final res = await _chatService.getUnreadCount();
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        _unreadCount = response['unread_count'];
        _requestCount = response['request_count'];
        notifyListeners();
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<bool> acceptRequest(int id) async {
    try {
      final res = await _chatService.acceptRequest(id);
      if (res.statusCode == 200) {
        await fetchConversations(refresh: true);
        await fetchRequests();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<bool> declineRequest(int id) async {
    try {
      final res = await _chatService.declineRequest(id);
      if (res.statusCode == 200) {
        await fetchRequests();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<Map<String, dynamic>?> startConversation(int studentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _chatService.startConversation(studentId);
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }
}
