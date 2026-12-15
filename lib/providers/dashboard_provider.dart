import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/dashboard_service.dart';
import '../models/dashboard_model.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  DashboardData? _dashboardData;
  bool _isLoading = false;
  String? _error;

  DashboardData? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dashboardService.getDashboardData();
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        _dashboardData = DashboardData.fromJson(data['data']);
      } else {
        _error = data['message'] ?? 'Failed to load dashboard data';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _dashboardData = null;
    notifyListeners();
  }
}
