import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/bundle_service.dart';
import '../models/course_model.dart';

class BundleProvider with ChangeNotifier {
  final BundleService _bundleService = BundleService();

  List<BundleModel> _bundles = [];
  bool _isLoading = false;
  bool _isLoadingDetails = false;
  BundleModel? _bundleDetails;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  List<BundleModel> get bundles => _bundles;
  bool get isLoading => _isLoading;
  bool get isLoadingDetails => _isLoadingDetails;
  BundleModel? get bundleDetails => _bundleDetails;
  String? get error => _error;
  bool get hasMore => _hasMore;

  Future<void> fetchBundles({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _bundles = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    _error = null;
    if (refresh) notifyListeners();

    try {
      final res = await _bundleService.getBundles(page: _currentPage);
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        if (response['success']) {
          final List newBundlesData = response['data']['data'] ?? [];
          _bundles.addAll(newBundlesData.map((b) => BundleModel.fromJson(b)));
          _currentPage++;
          _hasMore = response['data']['next_page_url'] != null;
        } else {
          _error = response['message'] ?? 'Failed to load bundles';
        }
      } else {
        _error = 'Error: ${res.statusCode}';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBundleDetails(int id) async {
    _isLoadingDetails = true;
    _bundleDetails = null;
    _error = null;
    notifyListeners();

    try {
      final res = await _bundleService.getBundleDetails(id);
      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);
        if (response['success']) {
          _bundleDetails = BundleModel.fromJson(response['data']);
        } else {
          _error = response['message'] ?? 'Failed to load bundle details';
        }
      } else {
        _error = 'Error: ${res.statusCode}';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }
}
