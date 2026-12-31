import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard/today_dashboard_screen.dart';
import 'profile/profile_dashboard_screen.dart';
import '../providers/navigation_provider.dart';
import 'dashboard/work_dashboard_screen.dart';
import 'dashboard/offline_no_cached_work_screen.dart';
import 'notifications/notifications_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool? _isOnline;
  bool _isChecking = false;
  String? _connectivityError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().loadFieldAccessCapabilities();
      }
    });
    unawaited(_checkConnectivity());
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectivity,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Connectivity stream error: $error\n$stackTrace');
      },
    );
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    if (mounted) {
      setState(() {
        _isChecking = true;
        _connectivityError = null;
      });
    }
    try {
      final results = await _connectivity.checkConnectivity();
      if (!mounted) return;
      _updateConnectivity(results);
      setState(() => _isChecking = false);
    } on Object catch (error, stackTrace) {
      debugPrint('Could not check network connectivity: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _isOnline = false;
        _isChecking = false;
        _connectivityError = 'Could not check connection. Tap Try again.';
      });
    }
  }

  void _updateConnectivity(List<ConnectivityResult> results) {
    if (!mounted) return;
    setState(() {
      _isOnline = results.any((result) => result != ConnectivityResult.none);
      _connectivityError = null;
    });
  }

  void _onItemTapped(int index) {
    context.read<NavigationProvider>().setSelectedIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    if (_isOnline == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF8EE),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF8F292C)),
        ),
      );
    }

    if (!_isOnline!) {
      return OfflineNoCachedWorkScreen(
        onTryAgain: () => unawaited(_checkConnectivity()),
        isChecking: _isChecking,
        statusError: _connectivityError,
      );
    }

    final selectedIndex = context.watch<NavigationProvider>().selectedIndex;

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: const [
          TodayDashboardScreen(),
          WorkDashboardScreen(),
          NotificationsScreen(),
          ProfileDashboardScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 40,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildNavItem(0, 'Today'),
              _buildNavItem(1, 'Work'),
              _buildNavItem(2, 'Inbox'),
              _buildNavItem(3, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String label) {
    final selectedIndex = context.watch<NavigationProvider>().selectedIndex;
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF8F292C)
                  : const Color(0xFF76594D),
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
