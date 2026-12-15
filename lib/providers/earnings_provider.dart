import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/earnings_service.dart';
import '../models/earning_model.dart';

class EarningsProvider with ChangeNotifier {
  final EarningsService _service = EarningsService();

  // ── Earnings overview ────────────────────────────────────
  EarningStats? _stats;
  List<ChartData> _monthlyChart = [];
  List<TransactionModel> _transactions = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalTransactions = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  EarningStats? get stats => _stats;
  List<ChartData> get monthlyChart => _monthlyChart;
  List<TransactionModel> get transactions => _transactions;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get totalTransactions => _totalTransactions;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage < _lastPage;
  String? get error => _error;

  // ── Withdrawals ──────────────────────────────────────────
  EarningStats? _withdrawalSummary;
  List<WithdrawalModel> _withdrawals = [];
  int _wPage = 1;
  int _wLastPage = 1;
  bool _wLoading = false;
  bool _wLoadingMore = false;
  String? _wError;
  bool _submitting = false;

  EarningStats? get withdrawalSummary => _withdrawalSummary;
  List<WithdrawalModel> get withdrawals => _withdrawals;
  bool get withdrawalsLoading => _wLoading;
  bool get withdrawalsLoadingMore => _wLoadingMore;
  bool get withdrawalsHasMore => _wPage < _wLastPage;
  String? get withdrawalsError => _wError;
  bool get submitting => _submitting;

  // ────────────────────────────────────────────────────────
  // Fetch earnings (overview + transactions)
  // ────────────────────────────────────────────────────────
  Future<void> fetchEarnings({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _transactions = [];
      _lastPage = 1;
    }
    if (_isLoading || _isLoadingMore) return;

    if (_currentPage == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getEarnings(page: _currentPage);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final d = data['data'];
        _stats = EarningStats.fromJson(d['stats']);
        _monthlyChart = (d['monthly_chart'] as List? ?? [])
            .map((c) => ChartData.fromJson(c))
            .toList();
        final tx = d['transactions'];
        final List txList = tx['data'] ?? [];
        _transactions.addAll(txList.map((t) => TransactionModel.fromJson(t)));
        _currentPage = (tx['current_page'] ?? 1) + 1;
        _lastPage = tx['last_page'] ?? 1;
        _totalTransactions = tx['total'] ?? 0;
      } else {
        _error = data['message'] ?? 'Failed to load earnings';
      }
    } catch (e) {
      _error = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ────────────────────────────────────────────────────────
  // Fetch withdrawals list
  // ────────────────────────────────────────────────────────
  Future<void> fetchWithdrawals({bool refresh = false}) async {
    if (refresh) {
      _wPage = 1;
      _withdrawals = [];
      _wLastPage = 1;
    }
    if (_wLoading || _wLoadingMore) return;

    if (_wPage == 1) {
      _wLoading = true;
    } else {
      _wLoadingMore = true;
    }
    _wError = null;
    notifyListeners();

    try {
      final response = await _service.getWithdrawals(page: _wPage);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final d = data['data'];
        _withdrawalSummary = EarningStats(
          availableBalance: (d['available_balance'] as num?)?.toDouble() ?? 0.0,
          pendingBalance: (d['pending_balance'] as num?)?.toDouble() ?? 0.0,
          minimumWithdrawal: (d['minimum_withdrawal'] as num?)?.toDouble() ?? 0.0,
          currency: d['currency'] ?? 'USD',
          completedCount: (d['completed_count'] as num?)?.toInt() ?? 0,
          pendingCount: (d['pending_count'] as num?)?.toInt() ?? 0,
          totalEarnings: 0.0, // Not provided here
        );
        final wList = d['withdrawals'];
        final List wData = wList['data'] ?? [];
        _withdrawals.addAll(wData.map((w) => WithdrawalModel.fromJson(w)));
        _wPage = (wList['current_page'] ?? 1) + 1;
        _wLastPage = wList['last_page'] ?? 1;
      } else {
        _wError = data['message'] ?? 'Failed to load withdrawals';
      }
    } catch (e) {
      _wError = 'An error occurred: $e';
    } finally {
      _wLoading = false;
      _wLoadingMore = false;
      notifyListeners();
    }
  }

  // ────────────────────────────────────────────────────────
  // Submit withdrawal request
  // ────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> submitWithdrawal({
    required String method,
    required double amount,
    String? methodDetails,
    String? notes,
  }) async {
    _submitting = true;
    notifyListeners();

    try {
      final response = await _service.submitWithdrawal(
        method: method,
        amount: amount,
        methodDetails: methodDetails,
        notes: notes,
      );
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Refresh both after successful payout request
        await fetchEarnings(refresh: true);
        await fetchWithdrawals(refresh: true);
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to submit withdrawal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
